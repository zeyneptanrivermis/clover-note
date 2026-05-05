import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable, BehaviorSubject } from 'rxjs';
import { tap } from 'rxjs/operators';
import { AuthService } from '../../features/auth/auth.service';

export interface NotificationDto {
  id: string;
  message: string;
  title?: string;
  type?: string;
  actorId?: string;
  actorName?: string;
  actorAvatarUrl?: string;
  referenceId?: string;
  referenceType?: string;
  isRead: boolean;
  createdAt: string;
}

export interface NotificationResponse {
  succeeded: boolean;
  message: string;
  data: {
    items: NotificationDto[];
    totalCount: number;
    page: number;
    pageSize: number;
  };
}

export interface UnreadCountResponse {
  succeeded: boolean;
  data: number;
}

@Injectable({
  providedIn: 'root'
})
export class NotificationService {
  private unreadCountSubject = new BehaviorSubject<number>(0);
  public unreadCount$ = this.unreadCountSubject.asObservable();

  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api/Notification`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  getNotifications(page = 1, pageSize = 20): Observable<NotificationResponse> {
    return this.http.get<NotificationResponse>(
      `${this.baseUrl}?page=${page}&pageSize=${pageSize}`,
      { headers: this.getHeaders() }
    );
  }

  markAsRead(id: string): Observable<any> {
    return this.http.put(`${this.baseUrl}/${id}/read`, {}, { headers: this.getHeaders() }).pipe(
      tap(() => {
        const current = this.unreadCountSubject.value;
        if (current > 0) this.unreadCountSubject.next(current - 1);
      })
    );
  }

  markAllAsRead(): Observable<any> {
    return this.http.put(`${this.baseUrl}/read-all`, {}, { headers: this.getHeaders() }).pipe(
      tap(() => this.unreadCountSubject.next(0))
    );
  }

  getUnreadCount(): Observable<UnreadCountResponse> {
    return this.http.get<UnreadCountResponse>(`${this.baseUrl}/unread-count`, {
      headers: this.getHeaders()
    }).pipe(
      tap(res => {
        if (res.succeeded) this.unreadCountSubject.next(res.data);
      })
    );
  }
}
