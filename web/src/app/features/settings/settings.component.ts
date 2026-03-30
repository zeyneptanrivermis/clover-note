import { Component } from '@angular/core';
import { Router } from '@angular/router';
import { ProfileService } from '../../core/services/profile.service';
import { AuthService } from '../auth/auth.service';

@Component({
  selector: 'app-settings',
  standalone: false,
  templateUrl: './settings.component.html',
  styleUrl: './settings.component.css'
})
export class SettingsComponent {
  showDeleteModal = false;
  isDeleting = false;
  deleteError = '';

  constructor(
    private profileService: ProfileService,
    private authService: AuthService,
    private router: Router
  ) {}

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