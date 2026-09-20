import { NgModule } from '@angular/core';
import {
  provideTransloco,
  TranslocoModule
} from '@jsverse/transloco';
import { TranslocoHttpLoader } from './transloco-loader';

// Check saved language or default to Turkish ('tr')
const savedLang = typeof localStorage !== 'undefined' ? localStorage.getItem('academic_lang') || 'tr' : 'tr';

@NgModule({
  exports: [TranslocoModule],
  providers: [
    provideTransloco({
      config: {
        availableLangs: ['tr', 'en'],
        defaultLang: savedLang,
        fallbackLang: 'tr',
        reRenderOnLangChange: true,
        prodMode: false
      },
      loader: TranslocoHttpLoader
    })
  ]
})
export class TranslocoRootModule {}
