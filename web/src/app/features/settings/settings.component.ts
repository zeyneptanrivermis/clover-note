import { Component, OnInit } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { ProfileService, UserProfile } from '../../core/services/profile.service';
import { AuthService } from '../auth/auth.service';
import { ThemeService } from '../../core/services/theme.service';
import { LanguageService, SupportedLang } from '../../core/services/language.service';

export type SettingsTab = 'notifications' | 'appearance' | 'privacy' | 'account';

export interface NotificationSettings {
  commentsPush: boolean;
  commentsEmail: boolean;
  commentsSms: boolean;
  tagsPush: boolean;
  tagsEmail: boolean;
  tagsSms: boolean;
  remindersPush: boolean;
  remindersEmail: boolean;
  remindersSms: boolean;
  activityPush: boolean;
  activityEmail: boolean;
  activitySms: boolean;
}

const DEFAULT_NOTIFICATION_SETTINGS: NotificationSettings = {
  commentsPush: true,
  commentsEmail: true,
  commentsSms: false,
  tagsPush: true,
  tagsEmail: false,
  tagsSms: false,
  remindersPush: false,
  remindersEmail: false,
  remindersSms: false,
  activityPush: false,
  activityEmail: false,
  activitySms: false,
};

@Component({
  selector: 'app-settings',
  standalone: false,
  templateUrl: './settings.component.html',
  styleUrl: './settings.component.css'
})
export class SettingsComponent implements OnInit {
  activeTab: SettingsTab = 'notifications';

  notifications: NotificationSettings = { ...DEFAULT_NOTIFICATION_SETTINGS };
  savedNotice = false;
  private savedNoticeTimer: any;

  showDeleteModal = false;
  isDeleting = false;
  deleteError = '';

  profile: UserProfile | null = null;
  isPrivate = false;
  isUpdatingPrivacy = false;
  privacyMessage = '';

  isLoggingOut = false;

  constructor(
    private profileService: ProfileService,
    private authService: AuthService,
    public themeService: ThemeService,
    public langService: LanguageService,
    private router: Router,
    private route: ActivatedRoute
  ) {}

  ngOnInit(): void {
    // Check tab query parameter
    this.route.queryParams.subscribe((params) => {
      const tab = params['tab'];
      if (tab && ['notifications', 'appearance', 'privacy', 'account'].includes(tab)) {
        this.activeTab = tab as SettingsTab;
      }
    });

    // Load persisted notification preferences
    try {
      const raw = localStorage.getItem('clover_notification_settings');
      if (raw) {
        this.notifications = { ...DEFAULT_NOTIFICATION_SETTINGS, ...JSON.parse(raw) };
      }
    } catch {
      this.notifications = { ...DEFAULT_NOTIFICATION_SETTINGS };
    }

    // Load profile
    this.profileService.getMyProfile().subscribe({
      next: (res) => {
        if (res.succeeded && res.data) {
          this.profile = res.data;
          this.isPrivate = res.data.isPrivate ?? false;
        }
      },
      error: () => {}
    });
  }

  setActiveTab(tab: SettingsTab): void {
    this.activeTab = tab;
  }

  toggleNotif(key: keyof NotificationSettings): void {
    this.notifications[key] = !this.notifications[key];
    try {
      localStorage.setItem('clover_notification_settings', JSON.stringify(this.notifications));
    } catch {
      // Ignore localStorage errors
    }
    this.triggerSavedNotice();
  }

  private triggerSavedNotice(): void {
    this.savedNotice = true;
    if (this.savedNoticeTimer) {
      clearTimeout(this.savedNoticeTimer);
    }
    this.savedNoticeTimer = setTimeout(() => {
      this.savedNotice = false;
    }, 2000);
  }

  setTheme(isDark: boolean): void {
    this.themeService.setDarkMode(isDark);
  }

  setLanguage(lang: SupportedLang): void {
    this.langService.setLanguage(lang);
  }

  togglePrivacy(): void {
    if (this.isUpdatingPrivacy) return;
    const next = !this.isPrivate;
    this.isUpdatingPrivacy = true;
    this.privacyMessage = '';

    this.profileService.updateProfile({ isPrivate: next }).subscribe({
      next: (res) => {
        this.isUpdatingPrivacy = false;
        if (res.succeeded) {
          this.isPrivate = next;
          this.privacyMessage = next ? 'Profil gizli yapıldı.' : 'Profil herkese açık.';
          setTimeout(() => this.privacyMessage = '', 2500);
        } else {
          this.privacyMessage = res.message || 'Güncellenemedi.';
        }
      },
      error: () => {
        this.isUpdatingPrivacy = false;
        this.privacyMessage = 'Güncellenemedi.';
      }
    });
  }

  logout(): void {
    if (this.isLoggingOut) return;
    this.isLoggingOut = true;
    this.authService.logout().subscribe({
      next: () => {
        this.authService.clearToken();
        localStorage.removeItem('refreshToken');
        this.router.navigate(['/auth/login']);
      },
      error: () => {
        this.authService.clearToken();
        localStorage.removeItem('refreshToken');
        this.router.navigate(['/auth/login']);
      }
    });
  }

  openDeleteModal(): void {
    this.deleteError = '';
    this.showDeleteModal = true;
  }

  closeDeleteModal(): void {
    this.showDeleteModal = false;
    this.deleteError = '';
  }

  confirmDelete(): void {
    this.isDeleting = true;
    this.deleteError = '';

    this.profileService.deleteAccount().subscribe({
      next: (res) => {
        if (res.succeeded) {
          this.authService.clearToken();
          localStorage.removeItem('refreshToken');
          this.router.navigate(['/auth/login']);
        } else {
          this.deleteError = res.message || 'Hesap silinemedi.';
          this.isDeleting = false;
        }
      },
      error: () => {
        this.deleteError = 'Bir hata oluştu. Lütfen tekrar deneyin.';
        this.isDeleting = false;
      }
    });
  }
}