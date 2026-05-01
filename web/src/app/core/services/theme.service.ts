import { Injectable, Renderer2, RendererFactory2 } from '@angular/core';
import { BehaviorSubject } from 'rxjs';

@Injectable({
  providedIn: 'root'
})
export class ThemeService {
  private renderer: Renderer2;
  private isDarkSubject = new BehaviorSubject<boolean>(false);
  isDarkMode$ = this.isDarkSubject.asObservable();

  constructor(rendererFactory: RendererFactory2) {
    this.renderer = rendererFactory.createRenderer(null, null);
    
    // Load preference
    const saved = localStorage.getItem('theme-preference');
    const isDark = saved === 'dark' || (!saved && window.matchMedia('(prefers-color-scheme: dark)').matches);
    this.setDarkMode(isDark);
  }

  setDarkMode(isDark: boolean): void {
    this.isDarkSubject.next(isDark);
    if (isDark) {
      this.renderer.addClass(document.body, 'dark-mode');
      localStorage.setItem('theme-preference', 'dark');
    } else {
      this.renderer.removeClass(document.body, 'dark-mode');
      localStorage.setItem('theme-preference', 'light');
    }
  }

  toggleTheme(): void {
    this.setDarkMode(!this.isDarkSubject.value);
  }
}
