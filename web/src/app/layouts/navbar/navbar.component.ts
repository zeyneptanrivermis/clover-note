import { Component, OnInit, HostListener } from '@angular/core';
import { Router } from '@angular/router';
import { AuthService } from '../../features/auth/auth.service';
import { ProfileService, UserProfile } from '../../core/services/profile.service';
import { NotificationService, NotificationDto } from '../../core/services/notification.service';

@Component({
  selector: 'app-navbar',
  standalone: false,
  templateUrl: './navbar.component.html',
  styleUrl: './navbar.component.css'
})
export class NavbarComponent implements OnInit {
  searchQuery: string = '';
  currentDate: Date = new Date();
  showNotifications: boolean = false;
  showProfileMenu: boolean = false;
  hasAvatarError: boolean = false;
  notifications: NotificationDto[] = [];
  unreadCount: number = 0;
  isLoadingNotifications: boolean = false;

  profileData: UserProfile | null = null;
  isLoading: boolean = false;

  profile: { name: string, email: string, avatar: string } = {
    name: '',
    email: '',
    avatar: 'https://ui-avatars.com/api/?name=User&background=10B981&color=fff&size=40'
  };

  constructor(
    public authService: AuthService,
    private profileService: ProfileService,
    private notificationService: NotificationService,
    private router: Router
  ) {}

  ngOnInit(): void {
    if (this.authService.isLoggedIn()) {
      this.isLoading = true;
      this.subscribeToProfile();
      this.loadProfile();
      this.notificationService.getUnreadCount().subscribe();
      this.notificationService.unreadCount$.subscribe(count => {
        this.unreadCount = count;
      });
    }
  }

  @HostListener('document:click', ['$event'])
  onDocumentClick(event: MouseEvent): void {
    const target = event.target as HTMLElement;
    if (!target.closest('[data-panel="notifications"]') && !target.closest('[data-panel="profile"]')) {
      this.showNotifications = false;
      this.showProfileMenu = false;
    }
  }

  subscribeToProfile(): void {
    this.profileService.userProfile$.subscribe(p => {
      if (p) {
        this.profileData = p;
        const isFakeUrl = p.avatarUrl?.includes('clovernote.blob.core.windows.net');
        this.profile = {
          name: `${p.firstName} ${p.lastName}`.trim() || 'User',
          email: '',
          avatar: (p.avatarUrl && !isFakeUrl) ? p.avatarUrl : `https://ui-avatars.com/api/?name=${encodeURIComponent((p.firstName?.trim() || 'U') + ' ' + (p.lastName?.trim() || ''))}&background=10B981&color=fff&size=40`
        };
        this.isLoading = false;
      }
    });
  }

  get initials(): string {
    const p = this.profileData;
    if (!p) return 'U';
    return ((p.firstName?.[0] || '') + (p.lastName?.[0] || '')).toUpperCase() || 'U';
  }

  loadProfile(): void {
    this.profileService.getMyProfile().subscribe({
      next: (res) => {
        if (res.succeeded && res.data) {
          const p = res.data;
          const isFakeUrl = p.avatarUrl?.includes('clovernote.blob.core.windows.net');
          this.profile = {
            name: `${p.firstName} ${p.lastName}`.trim() || 'User',
            email: '',
            avatar: (p.avatarUrl && !isFakeUrl) ? p.avatarUrl :
              `https://ui-avatars.com/api/?name=${encodeURIComponent((p.firstName?.trim() || 'U') + ' ' + (p.lastName?.trim() || ''))}&background=10B981&color=fff&size=40`
          };
        }
        this.isLoading = false;
      },
      error: () => { this.isLoading = false; }
    });
  }

  onSearch($event: Event): void {
    const event = $event as KeyboardEvent;
    if (event.key === 'Enter' && this.searchQuery.trim()) {
      this.router.navigate(['/discovery'], { queryParams: { q: this.searchQuery } });
    }
  }

  toggleNotifications(): void {
    this.showNotifications = !this.showNotifications;
    this.showProfileMenu = false;
    if (this.showNotifications && this.notifications.length === 0) {
      this.isLoadingNotifications = true;
      this.notificationService.getNotifications().subscribe({
        next: (res: any) => {
          if (res.succeeded) this.notifications = res.data.items || [];
          this.isLoadingNotifications = false;
        },
        error: () => { this.isLoadingNotifications = false; }
      });
    }
  }

  toggleProfileMenu(): void {
    this.showProfileMenu = !this.showProfileMenu;
    this.showNotifications = false;
  }

  markNotificationAsRead(id: string): void {
    const notification = this.notifications.find(n => n.id === id);
    if (notification && !notification.isRead) {
      notification.isRead = true;
      this.notificationService.markAsRead(id).subscribe();
    }
  }

  markAllAsRead(): void {
    this.notificationService.markAllAsRead().subscribe({
      next: () => { this.notifications.forEach(n => n.isRead = true); }
    });
  }

  timeAgo(dateStr: string): string {
    const date = new Date(dateStr);
    const now = new Date();
    const diff = Math.floor((now.getTime() - date.getTime()) / 1000);
    if (diff < 60) return 'just now';
    if (diff < 3600) return `${Math.floor(diff / 60)}m ago`;
    if (diff < 86400) return `${Math.floor(diff / 3600)}h ago`;
    return `${Math.floor(diff / 86400)}d ago`;
  }

  goToProfile(): void {
    this.showProfileMenu = false;
    this.router.navigate(['/profile']);
  }

  goToSettings(): void {
    this.showProfileMenu = false;
    this.router.navigate(['/settings']);
  }

  logout(): void {
    this.authService.clearToken();
    localStorage.removeItem('refreshToken');
    this.showProfileMenu = false;
    this.router.navigate(['/auth/login']);
  }

  goToLogin(): void {
    this.router.navigate(['/auth/login']);
  }

  goToRegister(): void {
    this.router.navigate(['/auth/register']);
  }

  onAvatarError(): void {
    this.hasAvatarError = true;
  }
}
