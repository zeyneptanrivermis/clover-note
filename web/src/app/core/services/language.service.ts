import { Injectable } from '@angular/core';
import { TranslocoService } from '@jsverse/transloco';
import { BehaviorSubject } from 'rxjs';

export type SupportedLang = 'tr' | 'en';

@Injectable({
  providedIn: 'root'
})
export class LanguageService {
  private readonly STORAGE_KEY = 'academic_lang';
  private currentLangSubject: BehaviorSubject<SupportedLang>;
  public currentLang$;

  constructor(private translocoService: TranslocoService) {
    const saved = (typeof localStorage !== 'undefined' ? localStorage.getItem(this.STORAGE_KEY) : null) as SupportedLang;
    const initialLang: SupportedLang = (saved === 'en' || saved === 'tr') ? saved : 'tr';
    
    this.currentLangSubject = new BehaviorSubject<SupportedLang>(initialLang);
    this.currentLang$ = this.currentLangSubject.asObservable();

    this.translocoService.setActiveLang(initialLang);
  }

  get currentLang(): SupportedLang {
    return this.currentLangSubject.value;
  }

  setLanguage(lang: SupportedLang): void {
    if (lang !== this.currentLangSubject.value) {
      this.translocoService.setActiveLang(lang);
      if (typeof localStorage !== 'undefined') {
        localStorage.setItem(this.STORAGE_KEY, lang);
      }
      this.currentLangSubject.next(lang);
    }
  }

  toggleLanguage(): void {
    const next = this.currentLang === 'tr' ? 'en' : 'tr';
    this.setLanguage(next);
  }
}
