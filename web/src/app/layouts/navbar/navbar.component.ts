import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { AuthService } from '../../features/auth/auth.service';
import { ProfileService, UserProfile } from '../../core/services/profile.service';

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
  notifications: Array<{ id: number, message: string, time: string, read: boolean }> = [];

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
    private router: Router
  ) {}

  ngOnInit(): void {
    this.initializeNotifications();
    if (this.authService.isLoggedIn()) {
      this.isLoading = true;
      this.subscribeToProfile();
      this.loadProfile();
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

  initializeNotifications(): void {
    this.notifications = [];
  }

  onSearch($event: Event): void {
    const event = $event as KeyboardEvent;
    if (event.key === 'Enter') {
      console.log('Search for:', this.searchQuery);
    }
  }

  toggleNotifications(): void {
    this.showNotifications = !this.showNotifications;
    this.showProfileMenu = false;
  }

  toggleProfileMenu(): void {
    this.showProfileMenu = !this.showProfileMenu;
    this.showNotifications = false;
  }

  markNotificationAsRead(id: number): void {
    const notification = this.notifications.find(n => n.id === id);
    if (notification) {
      notification.read = true;
    }
  }

  clearNotifications(): void {
    this.notifications = [];
    this.showNotifications = false;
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
