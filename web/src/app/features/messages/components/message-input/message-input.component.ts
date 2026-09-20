import { Component, Input, Output, EventEmitter } from '@angular/core';
import { MessageDto } from '../../../../core/services/messaging.service';

@Component({
  selector: 'app-message-input',
  standalone: false,
  templateUrl: './message-input.component.html',
  styleUrl: './message-input.component.css'
})
export class MessageInputComponent {
  @Input() replyToMessage: MessageDto | null = null;
  @Input() sending = false;

  @Output() sendMessage = new EventEmitter<string>();
  @Output() cancelReply = new EventEmitter<void>();

  draftText = '';

  onKeyDown(event: KeyboardEvent): void {
    if (event.key === 'Enter' && !event.shiftKey) {
      event.preventDefault();
      this.onSend();
    }
  }

  onSend(): void {
    const text = this.draftText.trim();
    if (!text || this.sending) return;
    this.draftText = '';
    this.sendMessage.emit(text);
  }

  onCancelReply(): void {
    this.cancelReply.emit();
  }

  insertEmoji(emoji: string): void {
    this.draftText = (this.draftText ? this.draftText + ' ' : '') + emoji;
  }
}
