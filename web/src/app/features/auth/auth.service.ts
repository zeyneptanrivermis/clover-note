import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { tap } from 'rxjs/operators';

export interface AuthenticationRequest {
  email: string;
  password: string;
}

export interface RegisterRequest {
  firstName: string;
  lastName: string;
  email: string;
  username: string;
  password: string;
  confirmPassword: string;
}

export interface ForgotPasswordRequest {
  email: string;
}

export interface ResetPasswordRequest {
  token: string;
  email: string;
  password: string;
  confirmPassword: string;
}

export interface AuthResponse {
  jwToken?: string;
  refreshToken?: string;
  email?: string;
  userName?: string;
  message?: string;
  succeeded?: boolean;
  errors?: string[];
}

@Injectable({
  providedIn: 'root'
})
export class AuthService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api/Account`;
  }

  constructor(private http: HttpClient) {}

  authenticate(request: AuthenticationRequest): Observable<AuthResponse> {
    console.log('Authentication Request:', request);
    return this.http.post<AuthResponse>(`${this.baseUrl}/authenticate`, request).pipe(
      tap({
        next: response => console.log('Authentication Response:', response),
        error: err => console.log('Authentication Error Details:', err)
      })
    );
  }

  register(request: RegisterRequest): Observable<any> {
    console.log('Register Request:', request);
    return this.http.post(`${this.baseUrl}/register`, request, { responseType: 'text' }).pipe(
      tap({
        next: response => console.log('Register Response:', response),
        error: err => console.log('Register Error Details:', err)
      })
    );
  }

  confirmEmail(userId: string, code: string): Observable<AuthResponse> {
    console.log('Confirm Email Params:', { userId, code });
    return this.http.get<AuthResponse>(`${this.baseUrl}/confirm-email`, {
      params: { userId, code }
    }).pipe(
      tap({
        next: response => console.log('Confirm Email Response:', response),
        error: err => console.log('Confirm Email Error Details:', err)
      })
    );
  }

  forgotPassword(request: ForgotPasswordRequest): Observable<AuthResponse> {
    console.log('Forgot Password Request:', request);
    return this.http.post<AuthResponse>(`${this.baseUrl}/forgot-password`, request).pipe(
      tap({
        next: response => console.log('Forgot Password Response:', response),
        error: err => console.log('Forgot Password Error Details:', err)
      })
    );
  }

  resetPassword(request: ResetPasswordRequest): Observable<AuthResponse> {
    console.log('Reset Password Request:', request);
    return this.http.post<AuthResponse>(`${this.baseUrl}/reset-password`, request).pipe(
      tap({
        next: response => console.log('Reset Password Response:', response),
        error: err => console.log('Reset Password Error Details:', err)
      })
    );
  }

  logout(): Observable<{ message: string }> {
    console.log('Logout Request');
    return this.http.post<{ message: string }>(`${this.baseUrl}/logout`, {}).pipe(
      tap({
        next: response => console.log('Logout Response:', response),
        error: err => console.log('Logout Error Details:', err)
      })
    );
  }

  saveToken(token: string): void {
    localStorage.setItem('access_token', token);
  }

  getToken(): string | null {
    return localStorage.getItem('access_token');
  }

  clearToken(): void {
    localStorage.removeItem('access_token');
  }

  isLoggedIn(): boolean {
    return !!this.getToken();
  }

  handleError(error: any): string {
    console.log('Error Response:', error);
    // Validation errors object (ASP.NET ModelState)
    if (error.error?.errors) {
      return Object.values(error.error.errors).flat().join(', ');
    }
    // ErrorHandlerMiddleware format: { Message: "...", Errors: [...] }
    if (error.error?.Errors?.length) {
      return error.error.Errors.join(', ');
    }
    const msg = error.error?.Message || error.error?.message;
    if (msg) return msg;
    // Plain text response
    if (typeof error.error === 'string' && error.error.trim()) return error.error.trim();
    if (error.status === 0) return 'Sunucuya ulaşılamıyor.';
    return 'Bir hata oluştu.';
  }

  getPayload(): any {
    const token = this.getToken();
    if (!token) return null;
    try {
      const base64Url = token.split('.')[1];
      const base64 = base64Url.replace(/-/g, '+').replace(/_/g, '/');
      const jsonPayload = decodeURIComponent(atob(base64).split('').map(function(c) {
        return '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2);
      }).join(''));
      return JSON.parse(jsonPayload);
    } catch (e) {
      return null;
    }
  }

  getUserId(): string | null {
    const payload = this.getPayload();
    if (!payload) return null;
    return payload.uid || payload.sub || payload.id || null;
  }

  getUserRoles(): string[] {
    const payload = this.getPayload();
    if (!payload) return [];
    const roles = payload.roles || payload.role || payload['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'];
    if (!roles) return [];
    return Array.isArray(roles) ? roles : [roles];
  }

  hasRole(role: string): boolean {
    const roles = this.getUserRoles();
    return roles.some(r => r.toLowerCase() === role.toLowerCase());
  }

  hasAdminAccess(): boolean {
    const roles = this.getUserRoles();
    return roles.some(r => ['superadmin', 'admin', 'moderator'].includes(r.toLowerCase()));
  }
}