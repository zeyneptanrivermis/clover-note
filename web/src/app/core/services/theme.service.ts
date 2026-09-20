import { Injectable, Renderer2, RendererFactory2 } from '@angular/core';
import { BehaviorSubject } from 'rxjs';
import { AuthService } from '../../features/auth/auth.service';

@Injectable({
  providedIn: 'root'
})
export class ThemeService {
  private renderer: Renderer2;
  private isDarkSubject = new BehaviorSubject<boolean>(false);
  isDarkMode$ = this.isDarkSubject.asObservable();

  constructor(
    rendererFactory: RendererFactory2,
    private authService: AuthService
  ) {
    this.renderer = rendererFactory.createRenderer(null, null);
    this.initTheme();
  }

  /**
   * Initializes theme:
   * Non-authenticated guests ALWAYS get light mode.
   * Authenticated users get their saved preference (or default light).
   */
  initTheme(): void {
    if (!this.authService.isLoggedIn()) {
      this.applyTheme(false, false);
      return;
    }

    const saved = localStorage.getItem('theme-preference');
    const isDark = saved === 'dark';
    this.applyTheme(isDark, false);
  }

  setDarkMode(isDark: boolean): void {
    // Only logged in users are allowed to persist theme preference
    if (!this.authService.isLoggedIn()) {
      this.applyTheme(false, false);
      return;
    }

    this.applyTheme(isDark, true);
  }

  private applyTheme(isDark: boolean, savePreference: boolean): void {
    this.isDarkSubject.next(isDark);

    if (isDark) {
      this.renderer.addClass(document.body, 'dark-mode');
      this.renderer.removeClass(document.body, 'light-mode');
      this.renderer.addClass(document.documentElement, 'dark');
      document.body.style.backgroundColor = '#000000';
      document.body.style.color = '#ffffff';
      if (savePreference) {
        localStorage.setItem('theme-preference', 'dark');
      }
    } else {
      this.renderer.removeClass(document.body, 'dark-mode');
      this.renderer.addClass(document.body, 'light-mode');
      this.renderer.removeClass(document.documentElement, 'dark');
      document.body.style.backgroundColor = '#ffffff';
      document.body.style.color = '#000000';
      if (savePreference) {
        localStorage.setItem('theme-preference', 'light');
      }
    }
  }

  toggleTheme(): void {
    if (this.authService.isLoggedIn()) {
      this.setDarkMode(!this.isDarkSubject.value);
    }
  }
}
