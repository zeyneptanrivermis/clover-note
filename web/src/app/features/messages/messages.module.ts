import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterModule } from '@angular/router';

import { MessagesRoutingModule } from './messages-routing.module';
import { MessagesComponent } from './messages.component';
import { ConversationListComponent } from './components/conversation-list/conversation-list.component';
import { ChatHeaderComponent } from './components/chat-header/chat-header.component';
import { MessageThreadComponent } from './components/message-thread/message-thread.component';
import { MessageInputComponent } from './components/message-input/message-input.component';

@NgModule({
  declarations: [
    MessagesComponent,
    ConversationListComponent,
    ChatHeaderComponent,
    MessageThreadComponent,
    MessageInputComponent,
  ],
  imports: [CommonModule, FormsModule, RouterModule, MessagesRoutingModule],
})
export class MessagesModule {}
