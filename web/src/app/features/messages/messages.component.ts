import { Component, OnInit, OnDestroy, ViewChild, ElementRef, AfterViewChecked, ViewEncapsulation } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { Subscription } from 'rxjs';
import {
  MessagingService,
  ConversationDto,
  MessageDto,
  MessageRequestDto,
  SendMessageDto,
} from '../../core/services/messaging.service';
import { SignalRService } from '../../core/services/signalr.service';
import { AuthService } from '../auth/auth.service';
import { ToastService } from '../../core/services/toast.service';

type Panel = 'conversations' | 'requests';

@Component({
  selector: 'app-messages',
  standalone: false,
  templateUrl: './messages.component.html',
  styleUrl: './messages.component.css',
  encapsulation: ViewEncapsulation.None,
})
export class MessagesComponent implements OnInit, OnDestroy, AfterViewChecked {
  @ViewChild('messageListRef') private messageListRef!: ElementRef<HTMLElement>;

  // Sidebar state
  activePanel: Panel = 'conversations';
  conversations: ConversationDto[] = [];
  messageRequests: MessageRequestDto[] = [];
  conversationsLoading = false;
  requestsLoading = false;

  // Active conversation
  activeConversation: ConversationDto | null = null;
  messages: MessageDto[] = [];
  messagesLoading = false;
  messagesPage = 1;
  messagesHasMore = false;
  loadingMore = false;

  // Compose
  draftText = '';
  sendingMessage = false;

  // Edit
  editingMessageId: string | null = null;
  editDraftText = '';

  // Reply
  replyToMessage: MessageDto | null = null;

  currentUserId: string | null = null;
  private shouldScrollToBottom = false;
  private signalRSub?: Subscription;

  constructor(
    private messagingService: MessagingService,
    private signalRService: SignalRService,
    private authService: AuthService,
    private toastService: ToastService,
    private route: ActivatedRoute,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.currentUserId = this.authService.getUserId();
    this.loadConversations();
    this.signalRService.connect();
    this.signalRSub = this.signalRService.onMessageReceived.subscribe(msg => this.onSignalRMessage(msg));

    this.route.paramMap.subscribe(params => {
      const id = params.get('conversationId');
      if (id) this.openConversationById(id);
    });
  }

  ngAfterViewChecked(): void {
    if (this.shouldScrollToBottom) {
      this.scrollToBottom();
      this.shouldScrollToBottom = false;
    }
  }

  ngOnDestroy(): void {
    this.signalRSub?.unsubscribe();
  }

  // ── Conversations ──────────────────────────────────────────────────────────

  loadConversations(): void {
    this.conversationsLoading = true;
    this.messagingService.getConversations().subscribe({
      next: (list) => {
        this.conversations = list.sort((a, b) => {
          const ta = a.lastMessageAt ? new Date(a.lastMessageAt).getTime() : new Date(a.createdAt).getTime();
          const tb = b.lastMessageAt ? new Date(b.lastMessageAt).getTime() : new Date(b.createdAt).getTime();
          return tb - ta;
        });
        this.conversationsLoading = false;
      },
      error: () => { this.conversationsLoading = false; }
    });
  }

  loadRequests(): void {
    this.requestsLoading = true;
    this.messagingService.getMessageRequests().subscribe({
      next: (list) => {
        this.messageRequests = list;
        this.requestsLoading = false;
      },
      error: () => { this.requestsLoading = false; }
    });
  }

  selectPanel(panel: Panel): void {
    this.activePanel = panel;
    if (panel === 'requests' && this.messageRequests.length === 0) this.loadRequests();
  }

  openConversation(conv: ConversationDto): void {
    this.activeConversation = conv;
    this.replyToMessage = null;
    this.editingMessageId = null;
    this.messages = [];
    this.messagesPage = 1;
    this.router.navigate(['/messages', conv.id], { replaceUrl: true });
    this.loadMessages();
  }

  openConversationById(id: string): void {
    const existing = this.conversations.find(c => c.id === id);
    if (existing) {
      this.openConversation(existing);
    } else {
      this.messagingService.getConversation(id).subscribe({
        next: (conv) => this.openConversation(conv),
      });
    }
  }

  // ── Messages ───────────────────────────────────────────────────────────────

  loadMessages(loadMore = false): void {
    if (!this.activeConversation) return;
    const id = this.activeConversation.id;

    if (loadMore) {
      if (this.loadingMore || !this.messagesHasMore) return;
      this.messagesPage++;
      this.loadingMore = true;
    } else {
      this.messagesLoading = true;
      this.messagesPage = 1;
    }

    this.messagingService.getMessages(id, this.messagesPage).subscribe({
      next: (incoming) => {
        this.messages = loadMore ? [...incoming.reverse(), ...this.messages] : incoming.reverse();
        // If a full page came back, there's likely an older page to fetch.
        this.messagesHasMore = incoming.length >= 30;
        this.messagesLoading = false;
        this.loadingMore = false;
        if (!loadMore) {
          this.shouldScrollToBottom = true;
          this.messagingService.markAsRead(id).subscribe();
          const conv = this.conversations.find(c => c.id === id);
          if (conv) conv.unreadCount = 0;
        }
      },
      error: () => {
        this.messagesLoading = false;
        this.loadingMore = false;
      }
    });
  }

  sendMessage(): void {
    if (!this.activeConversation || !this.draftText.trim() || this.sendingMessage) return;
    const dto: SendMessageDto = {
      content: this.draftText.trim(),
      type: 0,
      replyToMessageId: this.replyToMessage?.id,
    };
    this.sendingMessage = true;
    const text = this.draftText;
    this.draftText = '';
    this.replyToMessage = null;

    this.messagingService.sendMessage(this.activeConversation.id, dto).subscribe({
      next: (msg) => {
        this.messages.push(msg);
        this.shouldScrollToBottom = true;
        this.sendingMessage = false;
        const conv = this.conversations.find(c => c.id === this.activeConversation?.id);
        if (conv) {
          conv.lastMessageAt = msg.sentAt;
          conv.lastMessage = { id: msg.id, content: msg.content, type: msg.type, senderName: msg.senderName, sentAt: msg.sentAt };
        }
      },
      error: () => {
        this.draftText = text;
        this.sendingMessage = false;
      }
    });
  }

  onKeyDown(event: KeyboardEvent): void {
    if (event.key === 'Enter' && !event.shiftKey) {
      event.preventDefault();
      this.sendMessage();
    }
  }

  startEdit(msg: MessageDto): void {
    this.editingMessageId = msg.id;
    this.editDraftText = msg.content ?? '';
  }

  cancelEdit(): void {
    this.editingMessageId = null;
    this.editDraftText = '';
  }

  submitEdit(): void {
    if (!this.activeConversation || !this.editingMessageId || !this.editDraftText.trim()) return;
    this.messagingService.editMessage(this.activeConversation.id, this.editingMessageId, { content: this.editDraftText.trim() }).subscribe({
      next: (updated) => {
        const idx = this.messages.findIndex(m => m.id === updated.id);
        if (idx !== -1) this.messages[idx] = updated;
        this.cancelEdit();
      }
    });
  }

  deleteMessage(msg: MessageDto): void {
    if (!this.activeConversation) return;
    this.messagingService.deleteMessage(this.activeConversation.id, msg.id).subscribe({
      next: () => {
        const idx = this.messages.findIndex(m => m.id === msg.id);
        if (idx !== -1) this.messages[idx] = { ...msg, isDeleted: true, content: undefined };
      }
    });
  }

  setReplyTo(msg: MessageDto): void {
    this.replyToMessage = msg;
  }

  cancelReply(): void {
    this.replyToMessage = null;
  }

  // ── Message Requests ───────────────────────────────────────────────────────

  acceptRequest(req: MessageRequestDto): void {
    this.messagingService.acceptMessageRequest(req.id).subscribe({
      next: () => {
        this.messageRequests = this.messageRequests.filter(r => r.id !== req.id);
        this.activePanel = 'conversations';
        // Reload conversations to pick up the newly accepted one, then open it.
        this.messagingService.getConversation(req.conversationId).subscribe({
          next: (conv) => {
            const existing = this.conversations.findIndex(c => c.id === conv.id);
            if (existing === -1) this.conversations.unshift(conv);
            else this.conversations[existing] = conv;
            this.openConversation(conv);
          }
        });
      }
    });
  }

  rejectRequest(req: MessageRequestDto): void {
    this.messagingService.rejectMessageRequest(req.id).subscribe({
      next: () => {
        this.messageRequests = this.messageRequests.filter(r => r.id !== req.id);
      }
    });
  }

  // ── SignalR ────────────────────────────────────────────────────────────────

  private onSignalRMessage(msg: MessageDto): void {
    const conv = this.conversations.find(c => c.id === msg.conversationId);
    if (conv) {
      conv.lastMessageAt = msg.sentAt;
      conv.lastMessage = { id: msg.id, content: msg.content, type: msg.type, senderName: msg.senderName, sentAt: msg.sentAt };
      if (msg.conversationId !== this.activeConversation?.id) {
        conv.unreadCount = (conv.unreadCount || 0) + 1;
        this.messagingService.updateUnreadCount(1);
      }
    }

    if (msg.conversationId === this.activeConversation?.id) {
      const duplicate = this.messages.some(m => m.id === msg.id);
      if (!duplicate) {
        this.messages.push(msg);
        this.shouldScrollToBottom = true;
        this.messagingService.markAsRead(msg.conversationId).subscribe();
      }
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  getConversationName(conv: ConversationDto): string {
    if (conv.name) return conv.name;
    const other = conv.participants.find(p => p.userId !== this.currentUserId);
    return other?.name ?? 'Unknown';
  }

  getConversationAvatar(conv: ConversationDto): string {
    if (conv.avatarUrl) return conv.avatarUrl;
    const other = conv.participants.find(p => p.userId !== this.currentUserId);
    if (other?.avatarUrl) return other.avatarUrl;
    const name = this.getConversationName(conv);
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=10B981&color=fff&size=40`;
  }

  isOwnMessage(msg: MessageDto): boolean {
    return msg.senderId === this.currentUserId;
  }

  formatTime(dateStr: string): string {
    const d = new Date(dateStr);
    const diff = Math.floor((Date.now() - d.getTime()) / 1000);
    if (diff < 60) return 'just now';
    if (diff < 3600) return `${Math.floor(diff / 60)}m ago`;
    if (diff < 86400) return d.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' });
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
  }

  formatMessageDate(dateStr: string): string {
    const d = new Date(dateStr);
    const today = new Date();
    const yesterday = new Date(today);
    yesterday.setDate(yesterday.getDate() - 1);
    if (d.toDateString() === today.toDateString()) return 'Today';
    if (d.toDateString() === yesterday.toDateString()) return 'Yesterday';
    return d.toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric' });
  }

  shouldShowDateDivider(index: number): boolean {
    if (index === 0) return true;
    const curr = new Date(this.messages[index].sentAt).toDateString();
    const prev = new Date(this.messages[index - 1].sentAt).toDateString();
    return curr !== prev;
  }

  get pendingRequestsCount(): number {
    return this.messageRequests.filter(r => r.status === 0).length;
  }

  get totalUnreadCount(): number {
    return this.conversations.reduce((sum, c) => sum + (c.unreadCount || 0), 0);
  }

  encodeURIComponent = encodeURIComponent;

  private scrollToBottom(): void {
    try {
      const el = this.messageListRef?.nativeElement;
      if (el) el.scrollTop = el.scrollHeight;
    } catch {}
  }
}
