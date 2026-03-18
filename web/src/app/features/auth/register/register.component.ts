import { Component, OnInit } from '@angular/core';
import { FormBuilder, FormGroup, Validators, AbstractControl, ValidationErrors } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../auth.service';

function passwordMatchValidator(control: AbstractControl): ValidationErrors | null {
  const pw = control.get('password');
  const confirm = control.get('confirmPassword');
  if (pw && confirm && pw.value !== confirm.value) {
    confirm.setErrors({ passwordMismatch: true });
    return { passwordMismatch: true };
  }
  return null;
}

@Component({
  selector: 'app-register',
  standalone: false,
  templateUrl: './register.component.html',
  styleUrls: ['./register.component.css']
})
export class RegisterComponent implements OnInit {
  registerForm!: FormGroup;
  activeTab: 'login' | 'register' = 'register';
  showPassword = false;
  isLoading = false;
  errorMessage = '';
  successMessage = '';

  constructor(
    private fb: FormBuilder,
    private authService: AuthService,
    private router: Router
  ) { }

  get f() {
    return this.registerForm.controls;
  }

  ngOnInit(): void {
    // Eğer zaten login ise, feed'e yönlendir
    if (this.authService.isLoggedIn()) {
      this.router.navigate(['/feed']);
      return;
    }

    this.registerForm = this.fb.group({
      firstName: ['', Validators.required],
      lastName: ['', Validators.required],
      email: ['', [Validators.required, Validators.email]],
      username: ['', Validators.required],
      password: ['', [Validators.required, Validators.minLength(6)]],
      confirmPassword: ['', Validators.required]
    }, { validators: passwordMatchValidator });
  }

  setTab(tab: 'login' | 'register'): void {
    if (tab === 'login') this.router.navigate(['/auth/login']);
  }

  togglePasswordVisibility(): void {
    this.showPassword = !this.showPassword;
  }

  onSubmit(): void {
    if (this.registerForm.invalid) {
      this.registerForm.markAllAsTouched();
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';
    this.successMessage = '';

    const request = this.registerForm.value;

    this.authService.register(request).subscribe({
      next: (response) => {
        this.successMessage = 'Account successfully created, logging in...';
        
        // Auto-login after successful registration
        this.authService.authenticate({ email: request.email, password: request.password }).subscribe({
          next: (authRes) => {
            this.isLoading = false;
            const resData = (authRes as any).data || authRes;
            
            if (resData?.jwToken) {
              this.authService.saveToken(resData.jwToken);
              this.router.navigate(['/profile/complete']);
            } else {
              this.errorMessage = 'Could not login automatically, please log in manually.';
              this.router.navigate(['/auth/login']);
            }
          },
          error: (err) => {
            this.isLoading = false;
            this.errorMessage = 'Registration successful but auto-login failed.';
            this.router.navigate(['/auth/login']);
          }
        });
      },
      error: (err) => {
        this.isLoading = false;
        this.errorMessage = this.authService.handleError(err);
      }
    });
  }
}