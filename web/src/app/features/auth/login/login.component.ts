import { Component, OnInit, inject } from '@angular/core';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../auth.service';

@Component({
  selector: 'app-login',
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.css'],
  standalone: false
})
export class LoginComponent implements OnInit {
  private fb = inject(FormBuilder);
  private authService = inject(AuthService);
  private router = inject(Router);

  loginForm!: FormGroup;
  showPassword = false;
  isLoading = false;
  errorMessage = '';

  ngOnInit(): void {
    // Eğer zaten login ise, feed'e yönlendir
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
          this.router.navigate(['/feed']);
        } else {
          this.errorMessage = response.message || 'Login başarısız oldu.';
        }
      },
      error: (err) => {
        this.isLoading = false;
        this.errorMessage = this.authService.handleError(err);
      }
    });
  }

  goToRegister(): void {
    this.router.navigate(['/login/register']);
  }
}