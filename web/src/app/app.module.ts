import { NgModule } from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';
import { HttpClientModule, HTTP_INTERCEPTORS } from '@angular/common/http';

import { AppRoutingModule } from './app-routing.module';
import { AppComponent } from './app.component';
import { LoggingInterceptor } from './features/auth/logging.interceptor';
import { AuthInterceptor } from './features/auth/auth.interceptor';
import { FormsModule } from '@angular/forms';
import { LayoutsModule } from './layouts/layouts.module';
import { BrowserAnimationsModule } from '@angular/platform-browser/animations';

import { APP_LUCIDE_ICONS_PROVIDER } from './shared/components/icon/icons.provider';
import { TranslocoRootModule } from './core/i18n/transloco-root.module';

@NgModule({
  declarations: [
    AppComponent
  ],
  imports: [
    BrowserModule,
    BrowserAnimationsModule,
    LayoutsModule,
    HttpClientModule,
    AppRoutingModule,
    FormsModule,
    TranslocoRootModule
  ],
  providers: [
    APP_LUCIDE_ICONS_PROVIDER,
    {
      provide: HTTP_INTERCEPTORS,
      useClass: AuthInterceptor,
      multi: true
    },
    {
      provide: HTTP_INTERCEPTORS,
      useClass: LoggingInterceptor,
      multi: true
    }
  ],
  bootstrap: [AppComponent]
})
export class AppModule { }
