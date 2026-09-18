import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { ProfileService, UserProfile } from '../../core/services/profile.service';
import { AuthService } from '../../features/auth/auth.service';
import { NotificationService } from '../../core/services/notification.service';
import { MessagingService } from '../../core/services/messaging.service';
import { FollowService } from '../../core/services/follow.service';
import { CommunityService } from '../../features/community/community.service';
import { ThemeService } from '../../core/services/theme.service';
import { RepositoryService } from '../../features/repository/repository.service';
import { LanguageService } from '../../core/services/language.service';

@Component({
  selector: 'app-sidebar',
  standalone: false,
  templateUrl: './sidebar.component.html',
  styleUrl: './sidebar.component.css'
})
export class SidebarComponent implements OnInit {
  profile: UserProfile | null = null;
  unreadCount = 0;
  unreadMessageCount = 0;
  pendingCount = 0;
  communityInviteCount = 0;
  repoInviteCount = 0;
  isDarkMode$: any;

  constructor(
    private profileService: ProfileService,
    private authService: AuthService,
    private notificationService: NotificationService,
    private messagingService: MessagingService,
    private followService: FollowService,
    private communityService: CommunityService,
    private themeService: ThemeService,
    private repositoryService: RepositoryService,
    public langService: LanguageService,
    private router: Router
  ) {
    this.isDarkMode$ = this.themeService.isDarkMode$;
  }

  ngOnInit(): void {
    if (this.authService.isLoggedIn()) {
      this.profileService.userProfile$.subscribe(p => { this.profile = p; });
      this.notificationService.unreadCount$.subscribe(c => { this.unreadCount = c; });
      this.notificationService.getUnreadCount().subscribe();
      this.messagingService.unreadCount$.subscribe(c => { this.unreadMessageCount = c; });
      this.messagingService.getConversations().subscribe();
      this.followService.getPendingRequests().subscribe({
        next: (res) => { this.pendingCount = res.data?.length ?? 0; }
      });
      this.communityService.getMyInvitations().subscribe({
        next: (res: any) => {
          const data = Array.isArray(res) ? res : (res?.data ?? []);
          this.communityInviteCount = data.filter((i: any) => i.status === 0).length;
        },
        error: () => {}
      });
      this.repositoryService.getMyInvitations().subscribe({
        next: (res: any) => {
          const data = Array.isArray(res) ? res : (res?.data ?? []);
          this.repoInviteCount = Array.isArray(data) ? data.length : 0;
        },
        error: () => {}
      });
    }
  }

  get displayName(): string {
    if (!this.profile) return '';
    return `${this.profile.firstName || ''} ${this.profile.lastName || ''}`.trim() || 'User';
  }

  get username(): string {
    return this.profile?.userName ? '@' + this.profile.userName : '';
  }

  get avatarUrl(): string {
    if (this.profile?.avatarUrl && !this.profile.avatarUrl.includes('clovernote.blob.core.windows.net')) {
      return this.profile.avatarUrl;
    }
    const name = this.displayName || 'U';
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=10B981&color=fff&size=40`;
  }

  goToProfile(): void {
    this.router.navigate(['/profile']);
  }

  toggleTheme(): void {
    this.themeService.toggleTheme();
  }
}
