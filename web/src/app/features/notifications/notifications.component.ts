import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { finalize } from 'rxjs/operators';
import { NotificationService, NotificationDto } from '../../core/services/notification.service';

@Component({
  selector: 'app-notifications',
  templateUrl: './notifications.component.html',
  standalone: false
})
export class NotificationsComponent implements OnInit {
  notifications: NotificationDto[] = [];
  isLoading = false;
  isMarkingAll = false;
  page = 1;
  hasMore = false;
  loadingMore = false;

  constructor(private notificationService: NotificationService, private router: Router) {}

  ngOnInit(): void {
    this.load();
  }

  load(): void {
    this.isLoading = true;
    this.page = 1;
    this.notificationService.getNotifications(1, 30).pipe(
      finalize(() => { this.isLoading = false; })
    ).subscribe({
      next: (res) => {
        this.notifications = res?.data?.items ?? [];
        this.hasMore = this.notifications.length >= 30;
      }
    });
  }

  loadMore(): void {
    if (this.loadingMore || !this.hasMore) return;
    this.loadingMore = true;
    this.page++;
    this.notificationService.getNotifications(this.page, 30).pipe(
      finalize(() => { this.loadingMore = false; })
    ).subscribe({
      next: (res) => {
        const items = res?.data?.items ?? [];
        this.notifications = [...this.notifications, ...items];
        this.hasMore = items.length >= 30;
      }
    });
  }

  navigate(n: NotificationDto): void {
    if (!n.isRead) {
      this.notificationService.markAsRead(n.id).subscribe({ next: () => { n.isRead = true; } });
    }
    const id = n.referenceId;
    if (!id) return;
    switch (n.referenceType) {
      case 'Post':         this.router.navigate(['/feed/post', id]); break;
      case 'Note':         this.router.navigate(['/notes', id]); break;
      case 'Community':    this.router.navigate(['/community', id]); break;
      case 'User':         this.router.navigate(['/profile', id]); break;
      case 'Conversation': this.router.navigate(['/messages'], { queryParams: { conversationId: id } }); break;
      case 'RepositoryInvitation': this.router.navigate(['/repository/invitations']); break;
    }
  }

  markRead(n: NotificationDto): void {
    if (n.isRead) return;
    this.notificationService.markAsRead(n.id).subscribe({
      next: () => { n.isRead = true; }
    });
  }

  markAllRead(): void {
    if (this.isMarkingAll) return;
    this.isMarkingAll = true;
    this.notificationService.markAllAsRead().subscribe({
      next: () => {
        this.notifications.forEach(n => n.isRead = true);
        this.isMarkingAll = false;
      },
      error: () => { this.isMarkingAll = false; }
    });
  }

  get unreadCount(): number {
    return this.notifications.filter(n => !n.isRead).length;
  }

  formatDate(dateStr: string): string {
    const d = new Date(dateStr);
    const diff = Math.floor((Date.now() - d.getTime()) / 1000);
    if (diff < 60) return 'just now';
    if (diff < 3600) return `${Math.floor(diff / 60)}m ago`;
    if (diff < 86400) return `${Math.floor(diff / 3600)}h ago`;
    if (diff < 604800) return `${Math.floor(diff / 86400)}d ago`;
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
  }

  getTypeIcon(type?: string): string {
    switch (type?.toLowerCase()) {
      case 'like': return 'heart';
      case 'comment': return 'chat';
      case 'follow': return 'person';
      case 'message': return 'message';
      case 'mention': return 'at';
      default: return 'bell';
    }
  }
}
