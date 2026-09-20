import { Component, Input } from '@angular/core';
import { ConversationDto } from '../../../../core/services/messaging.service';

@Component({
  selector: 'app-chat-header',
  standalone: false,
  templateUrl: './chat-header.component.html',
  styleUrl: './chat-header.component.css'
})
export class ChatHeaderComponent {
  @Input() conversation: ConversationDto | null = null;
  @Input() currentUserId: string | null = null;

  get conversationName(): string {
    if (!this.conversation) return '';
    if (this.conversation.name) return this.conversation.name;
    const other = this.conversation.participants.find(p => p.userId !== this.currentUserId);
    return other?.name ?? 'Chat';
  }

  get conversationAvatar(): string {
    if (!this.conversation) return '';
    if (this.conversation.avatarUrl) return this.conversation.avatarUrl;
    const other = this.conversation.participants.find(p => p.userId !== this.currentUserId);
    if (other?.avatarUrl) return other.avatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(this.conversationName)}&background=19C37D&color=fff&size=48`;
  }

  get isGroup(): boolean {
    return this.conversation?.type === 1;
  }

  get memberCount(): number {
    return this.conversation?.participants?.length || 0;
  }
}
