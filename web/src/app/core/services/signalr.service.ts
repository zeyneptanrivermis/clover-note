import { Injectable, OnDestroy } from '@angular/core';
import * as signalR from '@microsoft/signalr';
import { Subject } from 'rxjs';
import { AuthService } from '../../features/auth/auth.service';
import { MessageDto } from './messaging.service';

@Injectable({ providedIn: 'root' })
export class SignalRService implements OnDestroy {
  private hub: signalR.HubConnection | null = null;

  private messageReceived$ = new Subject<MessageDto>();
  public onMessageReceived = this.messageReceived$.asObservable();

  private get hubUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/hubs/notification`;
  }

  constructor(private authService: AuthService) {}

  connect(): void {
    if (this.hub && this.hub.state !== signalR.HubConnectionState.Disconnected) return;

    this.hub = new signalR.HubConnectionBuilder()
      .withUrl(this.hubUrl, {
        accessTokenFactory: () => this.authService.getToken() ?? '',
      })
      .withAutomaticReconnect()
      .configureLogging(signalR.LogLevel.Warning)
      .build();

    this.hub.on('ReceiveMessage', (message: MessageDto) => {
      this.messageReceived$.next(message);
    });

    this.hub.start().catch(err => console.warn('[SignalR] connect failed:', err));
  }

  disconnect(): void {
    if (this.hub) {
      this.hub.stop();
      this.hub = null;
    }
  }

  ngOnDestroy(): void {
    this.disconnect();
  }
}
