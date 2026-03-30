import { Component, OnInit, inject } from '@angular/core';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../auth.service';
import { ProfileService } from '../../../core/services/profile.service';

@Component({
  selector: 'app-login',
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.css'],
  standalone: false
})
export class LoginComponent implements OnInit {
  private fb = inject(FormBuilder);
  private authService = inject(AuthService);
  private profileService = inject(ProfileService);
  private router = inject(Router);

  loginForm!: FormGroup;
  showPassword = false;
  isLoading = false;
  errorMessage = '';

  ngOnInit(): void {
    if (this.authService.isLoggedIn()) {
      this.router.navigate(['/feed']);
      return;
    }

    this.loginForm = this.fb.group({
      email: ['', [Validators.required, Validators.email]],
      password: ['', [Validators.required, Validators.minLength(6)]]
    });
  }

  togglePasswordVisibility(): void {
    this.showPassword = !this.showPassword;
  }

  onSubmit(): void {
    if (this.loginForm.invalid) {
      this.loginForm.markAllAsTouched();
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    this.authService.authenticate(this.loginForm.value).subscribe({
      next: (response) => {
        this.isLoading = false;
        if (response.jwToken) {
          this.authService.saveToken(response.jwToken);
          if (response.refreshToken) {
            localStorage.setItem('refreshToken', response.refreshToken);
          }
          // First login: redirect to complete profile unless already seen
          if (localStorage.getItem('profileSetupSeen') !== 'true') {
            this.profileService.getMyProfile().subscribe({
              next: (profileRes) => {
                if (!profileRes?.data?.bio) {
                  this.router.navigate(['/profile/complete']);
                } else {
                  localStorage.setItem('profileSetupSeen', 'true');
                  this.router.navigate(['/feed']);
                }
              },
              error: () => this.router.navigate(['/feed'])
            });
          } else {
            this.router.navigate(['/feed']);
          }
        } else {
          this.errorMessage = response.message || 'Login başarısız oldu.';
        }
      },
      error: () => {
        this.isLoading = false;
        this.errorMessage = 'E-posta veya şifre hatalı.';
      }
    });
  }

  goToRegister(): void {
    this.router.navigate(['/auth/register']);
  }
}