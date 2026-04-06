import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { ProfileService, UserProfile } from '../../core/services/profile.service';
import { AuthService } from '../../features/auth/auth.service';

@Component({
  selector: 'app-sidebar',
  standalone: false,
  templateUrl: './sidebar.component.html',
  styleUrl: './sidebar.component.css'
})
export class SidebarComponent implements OnInit {
  profile: UserProfile | null = null;

  constructor(
    private profileService: ProfileService,
    private authService: AuthService,
    private router: Router
  ) {}

  ngOnInit(): void {
    if (this.authService.isLoggedIn()) {
      this.profileService.userProfile$.subscribe(p => {
        this.profile = p;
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
}
