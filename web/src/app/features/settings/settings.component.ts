import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { ProfileService, UserProfile } from '../../core/services/profile.service';
import { AuthService } from '../auth/auth.service';

@Component({
  selector: 'app-settings',
  standalone: false,
  templateUrl: './settings.component.html',
  styleUrl: './settings.component.css'
})
export class SettingsComponent implements OnInit {
  showDeleteModal = false;
  isDeleting = false;
  deleteError = '';

  defaultAvatars: string[] = [];
  selectedAvatar: string | null = null;
  isSettingAvatar = false;
  avatarSuccessMessage = '';
  avatarErrorMessage = '';

  profile: UserProfile | null = null;
  isPrivate = false;
  isUpdatingPrivacy = false;
  privacyMessage = '';

  isLoggingOut = false;

  constructor(
    private profileService: ProfileService,
    private authService: AuthService,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.profileService.getDefaultAvatars().subscribe({
      next: (res) => {
        if (res.succeeded) this.defaultAvatars = res.data;
      },
      error: () => {}
    });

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
        // Even on error, sign out locally
        this.authService.clearToken();
        localStorage.removeItem('refreshToken');
        this.router.navigate(['/auth/login']);
      }
    });
  }

  selectAvatar(url: string): void {
    this.selectedAvatar = url;
    this.avatarSuccessMessage = '';
    this.avatarErrorMessage = '';
  }

  applyAvatar(): void {
    if (!this.selectedAvatar) return;
    this.isSettingAvatar = true;
    this.avatarSuccessMessage = '';
    this.avatarErrorMessage = '';

    this.profileService.setDefaultAvatar(this.selectedAvatar).subscribe({
      next: (res) => {
        this.isSettingAvatar = false;
        if (res.succeeded) {
          this.avatarSuccessMessage = 'Avatar güncellendi.';
        } else {
          this.avatarErrorMessage = res.message || 'Güncellenemedi.';
        }
      },
      error: () => {
        this.isSettingAvatar = false;
        this.avatarErrorMessage = 'Bir hata oluştu.';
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