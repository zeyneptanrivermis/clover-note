import { Component, EventEmitter, Input, Output } from '@angular/core';
import { ConversationDto, MessageRequestDto } from '../../../../core/services/messaging.service';

export type Panel = 'conversations' | 'requests';

@Component({
  selector: 'app-conversation-list',
  standalone: false,
  templateUrl: './conversation-list.component.html',
  styleUrl: './conversation-list.component.css'
})
export class ConversationListComponent {
  @Input() conversations: ConversationDto[] = [];
  @Input() messageRequests: MessageRequestDto[] = [];
  @Input() activeConversation: ConversationDto | null = null;
  @Input() currentUserId: string | null = null;
  @Input() conversationsLoading = false;
  @Input() requestsLoading = false;
  @Input() activePanel: Panel = 'conversations';

  @Output() conversationSelected = new EventEmitter<ConversationDto>();
  @Output() panelSelected = new EventEmitter<Panel>();
  @Output() requestAccepted = new EventEmitter<MessageRequestDto>();
  @Output() requestRejected = new EventEmitter<MessageRequestDto>();

  searchQuery = '';

  get filteredConversations(): ConversationDto[] {
    if (!this.searchQuery.trim()) {
      return this.conversations;
    }
    const q = this.searchQuery.toLowerCase().trim();
    return this.conversations.filter(c => {
      const name = this.getConversationName(c).toLowerCase();
      const lastMsg = c.lastMessage?.content?.toLowerCase() || '';
      return name.includes(q) || lastMsg.includes(q);
    });
  }

  get totalUnreadCount(): number {
    return this.conversations.reduce((sum, c) => sum + (c.unreadCount || 0), 0);
  }

  get pendingRequestsCount(): number {
    return this.messageRequests.filter(r => r.status === 0).length;
  }

  onSelectConversation(conv: ConversationDto): void {
    this.conversationSelected.emit(conv);
  }

  onSelectPanel(panel: Panel): void {
    this.panelSelected.emit(panel);
  }

  onAcceptRequest(req: MessageRequestDto): void {
    this.requestAccepted.emit(req);
  }

  onRejectRequest(req: MessageRequestDto): void {
    this.requestRejected.emit(req);
  }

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
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=19C37D&color=fff&size=48`;
  }

  formatTime(dateStr: string): string {
    if (!dateStr) return '';
    const d = new Date(dateStr);
    const now = new Date();
    const isToday = d.toDateString() === now.toDateString();
    if (isToday) {
      return d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    }
    const yesterday = new Date(now);
    yesterday.setDate(yesterday.getDate() - 1);
    if (d.toDateString() === yesterday.toDateString()) {
      return 'Yesterday';
    }
    return d.toLocaleDateString([], { month: 'short', day: 'numeric' });
  }
}
