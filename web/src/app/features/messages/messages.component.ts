import { Component, OnInit, OnDestroy, ViewEncapsulation } from '@angular/core';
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
import { Panel } from './components/conversation-list/conversation-list.component';

@Component({
  selector: 'app-messages',
  standalone: false,
  templateUrl: './messages.component.html',
  styleUrl: './messages.component.css',
  encapsulation: ViewEncapsulation.None,
})
export class MessagesComponent implements OnInit, OnDestroy {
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
  sendingMessage = false;

  // Edit
  editingMessageId: string | null = null;
  editDraftText = '';

  // Reply
  replyToMessage: MessageDto | null = null;

  currentUserId: string | null = null;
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

  onSelectPanel(panel: Panel): void {
    this.activePanel = panel;
    if (panel === 'requests' && this.messageRequests.length === 0) {
      this.loadRequests();
    }
  }

  onSelectConversation(conv: ConversationDto): void {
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
      this.onSelectConversation(existing);
    } else {
      this.messagingService.getConversation(id).subscribe({
        next: (conv) => this.onSelectConversation(conv),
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
        this.messagesHasMore = incoming.length >= 30;
        this.messagesLoading = false;
        this.loadingMore = false;
        if (!loadMore) {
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

  onSendMessage(content: string): void {
    if (!this.activeConversation || !content.trim() || this.sendingMessage) return;

    const dto: SendMessageDto = {
      content: content.trim(),
      type: 0,
      replyToMessageId: this.replyToMessage?.id,
    };
    this.sendingMessage = true;
    this.replyToMessage = null;

    this.messagingService.sendMessage(this.activeConversation.id, dto).subscribe({
      next: (msg) => {
        this.messages.push(msg);
        this.sendingMessage = false;
        const conv = this.conversations.find(c => c.id === this.activeConversation?.id);
        if (conv) {
          conv.lastMessageAt = msg.sentAt;
          conv.lastMessage = {
            id: msg.id,
            content: msg.content,
            type: msg.type,
            senderName: msg.senderName,
            sentAt: msg.sentAt,
          };
        }
      },
      error: () => {
        this.sendingMessage = false;
        this.toastService.show('Failed to send message', 'error');
      }
    });
  }

  onStartEdit(msg: MessageDto): void {
    this.editingMessageId = msg.id;
    this.editDraftText = msg.content ?? '';
  }

  onCancelEdit(): void {
    this.editingMessageId = null;
    this.editDraftText = '';
  }

  onSubmitEdit(content: string): void {
    if (!this.activeConversation || !this.editingMessageId || !content.trim()) return;

    this.messagingService.editMessage(this.activeConversation.id, this.editingMessageId, { content: content.trim() }).subscribe({
      next: (updated) => {
        const idx = this.messages.findIndex(m => m.id === updated.id);
        if (idx !== -1) this.messages[idx] = updated;
        this.onCancelEdit();
      }
    });
  }

  onDeleteMessage(msg: MessageDto): void {
    if (!this.activeConversation) return;

    this.messagingService.deleteMessage(this.activeConversation.id, msg.id).subscribe({
      next: () => {
        const idx = this.messages.findIndex(m => m.id === msg.id);
        if (idx !== -1) this.messages[idx] = { ...msg, isDeleted: true, content: undefined };
      }
    });
  }

  onReply(msg: MessageDto): void {
    this.replyToMessage = msg;
  }

  onCancelReply(): void {
    this.replyToMessage = null;
  }

  // ── Message Requests ───────────────────────────────────────────────────────

  onAcceptRequest(req: MessageRequestDto): void {
    this.messagingService.acceptMessageRequest(req.id).subscribe({
      next: () => {
        this.messageRequests = this.messageRequests.filter(r => r.id !== req.id);
        this.activePanel = 'conversations';
        this.messagingService.getConversation(req.conversationId).subscribe({
          next: (conv) => {
            const existing = this.conversations.findIndex(c => c.id === conv.id);
            if (existing === -1) this.conversations.unshift(conv);
            else this.conversations[existing] = conv;
            this.onSelectConversation(conv);
          }
        });
      }
    });
  }

  onRejectRequest(req: MessageRequestDto): void {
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
      conv.lastMessage = {
        id: msg.id,
        content: msg.content,
        type: msg.type,
        senderName: msg.senderName,
        sentAt: msg.sentAt,
      };
      if (msg.conversationId !== this.activeConversation?.id) {
        conv.unreadCount = (conv.unreadCount || 0) + 1;
        this.messagingService.updateUnreadCount(1);
      }
    }

    if (msg.conversationId === this.activeConversation?.id) {
      const duplicate = this.messages.some(m => m.id === msg.id);
      if (!duplicate) {
        this.messages.push(msg);
        this.messagingService.markAsRead(msg.conversationId).subscribe();
      }
    }
  }
}
