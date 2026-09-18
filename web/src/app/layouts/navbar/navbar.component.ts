import { Component, OnInit, OnDestroy, HostListener, HostBinding, NgZone, ChangeDetectorRef } from '@angular/core';
import { Router } from '@angular/router';
import { AuthService } from '../../features/auth/auth.service';
import { ProfileService, UserProfile } from '../../core/services/profile.service';
import { NotificationService, NotificationDto } from '../../core/services/notification.service';
import { FollowService } from '../../core/services/follow.service';
import { RepositoryService } from '../../features/repository/repository.service';
import { CommunityService } from '../../features/community/community.service';
import { LanguageService, SupportedLang } from '../../core/services/language.service';
import { ThemeService } from '../../core/services/theme.service';
import { MessagingService } from '../../core/services/messaging.service';

@Component({
  selector: 'app-navbar',
  standalone: false,
  templateUrl: './navbar.component.html',
  styleUrl: './navbar.component.css'
})
export class NavbarComponent implements OnInit, OnDestroy {
  searchQuery: string = '';
  currentDate: Date = new Date();
  showNotifications: boolean = false;
  showProfileMenu: boolean = false;
  hasAvatarError: boolean = false;
  notifications: NotificationDto[] = [];
  unreadCount: number = 0;
  unreadMessageCount: number = 0;
  isLoadingNotifications: boolean = false;
  isDarkMode$: any;

  // Dynamic Scroll Hide/Show state
  @HostBinding('class.nav-hidden') isNavHidden: boolean = false;
  private lastScrollTop: number = 0;
  private scrollThreshold: number = 8;
  private scrollCleanup?: () => void;
  private profileMenuTimer?: any;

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
    private followService: FollowService,
    private repositoryService: RepositoryService,
    private communityService: CommunityService,
    public langService: LanguageService,
    private themeService: ThemeService,
    private messagingService: MessagingService,
    private router: Router,
    private ngZone: NgZone,
    private cdr: ChangeDetectorRef
  ) {
    this.isDarkMode$ = this.themeService.isDarkMode$;
  }

  ngOnInit(): void {
    this.setupScrollListener();
    if (this.authService.isLoggedIn()) {
      this.isLoading = true;
      this.subscribeToProfile();
      this.loadProfile();
      this.notificationService.getUnreadCount().subscribe();
      this.notificationService.unreadCount$.subscribe(count => {
        this.unreadCount = count;
      });
      this.messagingService.unreadCount$.subscribe(c => {
        this.unreadMessageCount = c;
      });
      this.messagingService.getConversations().subscribe();
    }
  }

  toggleTheme(): void {
    this.themeService.toggleTheme();
  }

  isCompleteProfilePage(): boolean {
    return this.router.url.includes('/profile/complete');
  }

  goToSaved(): void {
    this.showProfileMenu = false;
    this.router.navigate(['/my-space'], { queryParams: { tab: 'saved' } });
  }

  goToNewNote(): void {
    this.router.navigate(['/my-space'], { queryParams: { tab: 'notes', action: 'upload' } });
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

  get firstName(): string {
    const p = this.profileData;
    if (p?.firstName) return p.firstName.trim();
    if (this.profile.name && this.profile.name !== 'User') {
      return this.profile.name.split(' ')[0].trim();
    }
    return '';
  }

  get friendlyGreeting(): string {
    const name = this.firstName;
    const isTr = this.langService.currentLang === 'tr';
    if (name) {
      return isTr ? `Selam, ${name}` : `Hey, ${name}`;
    }
    return isTr ? 'Profil' : 'Profile';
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

  acceptFollowRequest(notification: NotificationDto, event: Event): void {
    event.stopPropagation();
    if (!notification.actorId) return;
    this.followService.acceptFollowRequest(notification.actorId).subscribe({
      next: () => {
        notification.type = 'follow_accepted';
        this.notificationService.markAsRead(notification.id).subscribe();
        notification.isRead = true;
      }
    });
  }

  rejectFollowRequest(notification: NotificationDto, event: Event): void {
    event.stopPropagation();
    if (!notification.actorId) return;
    this.followService.rejectFollowRequest(notification.actorId).subscribe({
      next: () => {
        this.notifications = this.notifications.filter(n => n.id !== notification.id);
        if (this.unreadCount > 0) this.unreadCount--;
      }
    });
  }

  acceptInvite(notification: NotificationDto, event: Event): void {
    event.stopPropagation();
    if (!notification.referenceId) return;
    this.repositoryService.acceptInvitation(notification.referenceId).subscribe({
      next: () => {
        notification.isRead = true;
        this.notificationService.markAsRead(notification.id).subscribe();
        if (this.unreadCount > 0) this.unreadCount--;
        if (notification.actorId) {
          this.router.navigate(['/repository', notification.actorId]);
        }
      }
    });
  }

  acceptCommunityInvite(notification: NotificationDto, event: Event): void {
    event.stopPropagation();
    if (!notification.referenceId) return;
    this.communityService.getMyInvitations().subscribe({
      next: (res: any) => {
        const invitations: any[] = Array.isArray(res) ? res : (res?.data ?? []);
        const invite = invitations.find((i: any) => i.communityId === notification.referenceId);
        if (!invite) return;
        this.communityService.acceptInvitation(invite.id).subscribe({
          next: () => {
            notification.isRead = true;
            this.notificationService.markAsRead(notification.id).subscribe();
            if (this.unreadCount > 0) this.unreadCount--;
            this.router.navigate(['/community', notification.referenceId]);
          }
        });
      }
    });
  }

  rejectCommunityInvite(notification: NotificationDto, event: Event): void {
    event.stopPropagation();
    if (!notification.referenceId) return;
    this.communityService.getMyInvitations().subscribe({
      next: (res: any) => {
        const invitations: any[] = Array.isArray(res) ? res : (res?.data ?? []);
        const invite = invitations.find((i: any) => i.communityId === notification.referenceId);
        if (!invite) return;
        this.communityService.declineInvitation(invite.id).subscribe({
          next: () => {
            this.notifications = this.notifications.filter(n => n.id !== notification.id);
            if (this.unreadCount > 0) this.unreadCount--;
          }
        });
      }
    });
  }

  rejectInvite(notification: NotificationDto, event: Event): void {
    event.stopPropagation();
    if (!notification.referenceId) return;
    this.repositoryService.rejectInvitation(notification.referenceId).subscribe({
      next: () => {
        this.notifications = this.notifications.filter(n => n.id !== notification.id);
        if (this.unreadCount > 0) this.unreadCount--;
      }
    });
  }

  toggleNotifications(): void {
    this.showNotifications = !this.showNotifications;
    this.showProfileMenu = false;
    if (this.showNotifications) {
      this.isLoadingNotifications = true;
      this.notificationService.getNotifications().subscribe({
        next: (res: any) => {
          if (res.succeeded) {
            this.notifications = res.data?.items ?? res.data ?? [];
          }
          this.isLoadingNotifications = false;
        },
        error: () => { this.isLoadingNotifications = false; }
      });
    }
  }

  getNotificationIcon(type: string | undefined): string {
    switch (type) {
      case 'follow': case 'follow_request': return 'person';
      case 'follow_accepted': return 'check';
      case 'like': return 'heart';
      case 'invite': return 'invite';
      case 'note_shared': return 'note';
      default: return 'bell';
    }
  }

  getNotificationAccentClass(type: string | undefined): string {
    switch (type) {
      case 'follow': case 'follow_request': return 'bg-blue-50 text-blue-500';
      case 'follow_accepted': return 'bg-green-50 text-green-500';
      case 'like': return 'bg-red-50 text-red-500';
      case 'invite': return 'bg-purple-50 text-purple-500';
      default: return 'bg-slate-50 text-slate-400';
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

  navigateFromDropdown(notification: NotificationDto): void {
    this.showNotifications = false;
    if (!notification.isRead) {
      notification.isRead = true;
      this.notificationService.markAsRead(notification.id).subscribe();
    }
    const id = notification.referenceId;
    if (!id) return;
    switch (notification.referenceType) {
      case 'Post':         this.router.navigate(['/feed/post', id]); break;
      case 'Note':         this.router.navigate(['/notes', id]); break;
      case 'Community':    this.router.navigate(['/community', id]); break;
      case 'User':         this.router.navigate(['/profile', id]); break;
      case 'Conversation': this.router.navigate(['/messages'], { queryParams: { conversationId: id } }); break;
      case 'RepositoryInvitation': this.router.navigate(['/repository/invitations']); break;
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

  private setupScrollListener(): void {
    const handleScroll = (event: Event) => {
      const target = event.target as HTMLElement | Document;
      let scrollTop = 0;

      if (target instanceof HTMLElement && target.scrollHeight > target.clientHeight) {
        scrollTop = target.scrollTop;
      } else {
        const mainEl = document.querySelector('main');
        if (mainEl && mainEl.scrollHeight > mainEl.clientHeight) {
          scrollTop = mainEl.scrollTop;
        } else {
          scrollTop = window.scrollY || document.documentElement.scrollTop || 0;
        }
      }

      const delta = scrollTop - this.lastScrollTop;
      let nextHidden = this.isNavHidden;

      // Always show when near the very top (first 30px)
      if (scrollTop < 30) {
        nextHidden = false;
      } else if (delta > 4 && scrollTop > 40) {
        // Scrolling DOWN -> hide upwards with animation
        nextHidden = true;
      } else if (delta < -4) {
        // Scrolling UP -> immediately restore
        nextHidden = false;
      }

      if (nextHidden !== this.isNavHidden) {
        this.ngZone.run(() => {
          this.isNavHidden = nextHidden;
          if (nextHidden) {
            this.showNotifications = false;
            this.showProfileMenu = false;
          }
          this.cdr.detectChanges();
        });
      }

      this.lastScrollTop = Math.max(0, scrollTop);
    };

    window.addEventListener('scroll', handleScroll, { passive: true, capture: true });

    let mainElCleanup: (() => void) | undefined;
    const mainEl = document.querySelector('main');
    if (mainEl) {
      mainEl.addEventListener('scroll', handleScroll, { passive: true });
      mainElCleanup = () => mainEl.removeEventListener('scroll', handleScroll);
    }

    this.scrollCleanup = () => {
      window.removeEventListener('scroll', handleScroll, true);
      if (mainElCleanup) {
        mainElCleanup();
      }
    };
  }

  onProfileMouseEnter(): void {
    if (this.profileMenuTimer) {
      clearTimeout(this.profileMenuTimer);
      this.profileMenuTimer = undefined;
    }
    this.showProfileMenu = true;
    this.showNotifications = false;
  }

  onProfileMouseLeave(): void {
    this.profileMenuTimer = setTimeout(() => {
      this.showProfileMenu = false;
    }, 180);
  }

  ngOnDestroy(): void {
    if (this.profileMenuTimer) {
      clearTimeout(this.profileMenuTimer);
    }
    if (this.scrollCleanup) {
      this.scrollCleanup();
    }
  }
}
