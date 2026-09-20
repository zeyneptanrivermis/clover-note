import {
  Component,
  Input,
  Output,
  EventEmitter,
  ViewChild,
  ElementRef,
  AfterViewChecked,
  OnChanges,
  SimpleChanges
} from '@angular/core';
import { ConversationDto, MessageDto } from '../../../../core/services/messaging.service';

@Component({
  selector: 'app-message-thread',
  standalone: false,
  templateUrl: './message-thread.component.html',
  styleUrl: './message-thread.component.css'
})
export class MessageThreadComponent implements AfterViewChecked, OnChanges {
  @ViewChild('scrollContainer') private scrollContainer!: ElementRef<HTMLElement>;

  @Input() activeConversation: ConversationDto | null = null;
  @Input() messages: MessageDto[] = [];
  @Input() messagesLoading = false;
  @Input() messagesHasMore = false;
  @Input() loadingMore = false;
  @Input() currentUserId: string | null = null;
  @Input() editingMessageId: string | null = null;
  @Input() editDraftText = '';

  @Output() loadMore = new EventEmitter<void>();
  @Output() reply = new EventEmitter<MessageDto>();
  @Output() startEdit = new EventEmitter<MessageDto>();
  @Output() cancelEdit = new EventEmitter<void>();
  @Output() submitEdit = new EventEmitter<string>();
  @Output() delete = new EventEmitter<MessageDto>();

  private shouldScrollToBottom = false;

  ngOnChanges(changes: SimpleChanges): void {
    if (changes['messages'] && !this.loadingMore) {
      this.shouldScrollToBottom = true;
    }
  }

  ngAfterViewChecked(): void {
    if (this.shouldScrollToBottom) {
      this.scrollToBottom();
      this.shouldScrollToBottom = false;
    }
  }

  onLoadMore(): void {
    this.loadMore.emit();
  }

  onReply(msg: MessageDto): void {
    this.reply.emit(msg);
  }

  onStartEdit(msg: MessageDto): void {
    this.startEdit.emit(msg);
  }

  onCancelEdit(): void {
    this.cancelEdit.emit();
  }

  onSubmitEdit(): void {
    if (this.editDraftText.trim()) {
      this.submitEdit.emit(this.editDraftText.trim());
    }
  }

  onDelete(msg: MessageDto): void {
    this.delete.emit(msg);
  }

  isOwnMessage(msg: MessageDto): boolean {
    return msg.senderId === this.currentUserId;
  }

  getAvatar(msg: MessageDto): string {
    if (msg.senderAvatarUrl) return msg.senderAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(msg.senderName)}&background=${this.isOwnMessage(msg) ? '19C37D' : '3B82F6'}&color=fff&size=36`;
  }

  formatDateDivider(dateStr: string): string {
    const d = new Date(dateStr);
    const now = new Date();
    const isToday = d.toDateString() === now.toDateString();
    const timeStr = d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });

    if (isToday) {
      return `TODAY AT ${timeStr.toUpperCase()}`;
    }

    const yesterday = new Date(now);
    yesterday.setDate(yesterday.getDate() - 1);
    if (d.toDateString() === yesterday.toDateString()) {
      return `YESTERDAY AT ${timeStr.toUpperCase()}`;
    }

    const dateFormatted = d.toLocaleDateString([], { month: 'short', day: 'numeric' });
    return `${dateFormatted.toUpperCase()} AT ${timeStr.toUpperCase()}`;
  }

  shouldShowDateDivider(index: number): boolean {
    if (index === 0) return true;
    const curr = new Date(this.messages[index].sentAt).toDateString();
    const prev = new Date(this.messages[index - 1].sentAt).toDateString();
    return curr !== prev;
  }

  formatMessageTime(dateStr: string): string {
    if (!dateStr) return '';
    const d = new Date(dateStr);
    return d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  }

  private scrollToBottom(): void {
    try {
      const el = this.scrollContainer?.nativeElement;
      if (el) el.scrollTop = el.scrollHeight;
    } catch {}
  }
}
