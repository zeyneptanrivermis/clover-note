import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders, HttpParams } from '@angular/common/http';
import { BehaviorSubject, Observable } from 'rxjs';
import { tap } from 'rxjs/operators';
import { AuthService } from '../../features/auth/auth.service';

export type ConversationType = 0 | 1; // 0 = Direct, 1 = Group
export type MessageType = 0 | 1 | 2;  // 0 = Text, 1 = Note, 2 = System
export type MessageRequestStatus = 0 | 1 | 2; // 0 = Pending, 1 = Accepted, 2 = Rejected
export type GroupMemberRole = 0 | 1; // 0 = Member, 1 = Admin

export interface ParticipantDto {
  userId: string;
  name: string;
  avatarUrl?: string;
  role: GroupMemberRole;
  isActive: boolean;
}

export interface MessagePreviewDto {
  id: string;
  content?: string;
  type: MessageType;
  senderName: string;
  sentAt: string;
}

export interface ConversationDto {
  id: string;
  type: ConversationType;
  name?: string;
  avatarUrl?: string;
  isSubscriptionRequired: boolean;
  createdAt: string;
  lastMessageAt?: string;
  lastMessage?: MessagePreviewDto;
  unreadCount: number;
  participants: ParticipantDto[];
  requestStatus?: MessageRequestStatus;
}

export interface ReplyPreviewDto {
  messageId: string;
  senderName: string;
  content?: string;
  type: MessageType;
}

export interface MessageDto {
  id: string;
  conversationId: string;
  senderId: string;
  senderName: string;
  senderAvatarUrl?: string;
  content?: string;
  type: MessageType;
  sharedReferenceId?: string;
  replyTo?: ReplyPreviewDto;
  sentAt: string;
  editedAt?: string;
  isDeleted: boolean;
  isRead: boolean;
}

export interface MessageRequestDto {
  id: string;
  conversationId: string;
  senderId: string;
  senderName: string;
  senderAvatarUrl?: string;
  status: MessageRequestStatus;
  sentAt: string;
  respondedAt?: string;
  previewContent?: string;
}

export interface SendMessageDto {
  content?: string;
  type?: MessageType;
  sharedReferenceId?: string;
  replyToMessageId?: string;
}

export interface EditMessageDto {
  content: string;
}

export interface CreateGroupDto {
  name: string;
  participantIds: string[];
  avatarUrl?: string;
}

export interface PagedMessages {
  items: MessageDto[];
  totalCount: number;
  page: number;
  pageSize: number;
}

@Injectable({ providedIn: 'root' })
export class MessagingService {
  private unreadCountSubject = new BehaviorSubject<number>(0);
  public unreadCount$ = this.unreadCountSubject.asObservable();

  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  // ── Conversations ──────────────────────────────────────────────────────────

  getConversations(): Observable<ConversationDto[]> {
    return this.http.get<ConversationDto[]>(`${this.baseUrl}/conversations`, { headers: this.getHeaders() }).pipe(
      tap(conversations => {
        const total = conversations.reduce((sum, c) => sum + (c.unreadCount || 0), 0);
        this.unreadCountSubject.next(total);
      })
    );
  }

  getConversation(conversationId: string): Observable<ConversationDto> {
    return this.http.get<ConversationDto>(`${this.baseUrl}/conversations/${conversationId}`, { headers: this.getHeaders() });
  }

  getOrCreateDirect(targetUserId: string): Observable<ConversationDto> {
    return this.http.post<ConversationDto>(`${this.baseUrl}/conversations/direct/${targetUserId}`, {}, { headers: this.getHeaders() });
  }

  createGroup(dto: CreateGroupDto): Observable<ConversationDto> {
    return this.http.post<ConversationDto>(`${this.baseUrl}/conversations/groups`, dto, { headers: this.getHeaders() });
  }

  addMember(conversationId: string, userId: string): Observable<any> {
    return this.http.post(`${this.baseUrl}/conversations/${conversationId}/members/${userId}`, {}, { headers: this.getHeaders() });
  }

  removeMember(conversationId: string, userId: string): Observable<any> {
    return this.http.delete(`${this.baseUrl}/conversations/${conversationId}/members/${userId}`, { headers: this.getHeaders() });
  }

  leaveConversation(conversationId: string): Observable<any> {
    return this.http.delete(`${this.baseUrl}/conversations/${conversationId}/leave`, { headers: this.getHeaders() });
  }

  // ── Messages ───────────────────────────────────────────────────────────────

  getMessages(conversationId: string, page = 1, pageSize = 30): Observable<PagedMessages> {
    const params = new HttpParams().set('page', page.toString()).set('pageSize', pageSize.toString());
    return this.http.get<PagedMessages>(`${this.baseUrl}/conversations/${conversationId}/messages`, { headers: this.getHeaders(), params });
  }

  sendMessage(conversationId: string, dto: SendMessageDto): Observable<MessageDto> {
    return this.http.post<MessageDto>(`${this.baseUrl}/conversations/${conversationId}/messages`, dto, { headers: this.getHeaders() });
  }

  editMessage(conversationId: string, messageId: string, dto: EditMessageDto): Observable<MessageDto> {
    return this.http.put<MessageDto>(`${this.baseUrl}/conversations/${conversationId}/messages/${messageId}`, dto, { headers: this.getHeaders() });
  }

  deleteMessage(conversationId: string, messageId: string): Observable<any> {
    return this.http.delete(`${this.baseUrl}/conversations/${conversationId}/messages/${messageId}`, { headers: this.getHeaders() });
  }

  markAsRead(conversationId: string): Observable<any> {
    return this.http.put(`${this.baseUrl}/conversations/${conversationId}/read`, {}, { headers: this.getHeaders() }).pipe(
      tap(() => {
        const current = this.unreadCountSubject.value;
        if (current > 0) this.unreadCountSubject.next(Math.max(0, current - 1));
      })
    );
  }

  // ── Message Requests ───────────────────────────────────────────────────────

  getMessageRequests(): Observable<MessageRequestDto[]> {
    return this.http.get<MessageRequestDto[]>(`${this.baseUrl}/message-requests`, { headers: this.getHeaders() });
  }

  acceptMessageRequest(requestId: string): Observable<ConversationDto> {
    return this.http.put<ConversationDto>(`${this.baseUrl}/message-requests/${requestId}/accept`, {}, { headers: this.getHeaders() });
  }

  rejectMessageRequest(requestId: string): Observable<any> {
    return this.http.put(`${this.baseUrl}/message-requests/${requestId}/reject`, {}, { headers: this.getHeaders() });
  }

  updateUnreadCount(delta: number): void {
    this.unreadCountSubject.next(Math.max(0, this.unreadCountSubject.value + delta));
  }
}
