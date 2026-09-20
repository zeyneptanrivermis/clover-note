import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterModule } from '@angular/router';
import { MainLayoutComponent } from './main-layout/main-layout.component';
import { BlankLayoutComponent } from './blank-layout/blank-layout.component';
import { FooterComponent } from './footer/footer.component';
import { SidebarComponent } from './sidebar/sidebar.component';
import { NavbarComponent } from './navbar/navbar.component';
import { ToastComponent } from '../shared/components/toast/toast.component';
import { SearchOverlayComponent } from '../shared/components/search-overlay/search-overlay.component';


import { IconComponent } from '../shared/components/icon/icon.component';
import { CloverLogoComponent } from '../shared/components/logo/clover-logo.component';
import { TranslocoModule } from '@jsverse/transloco';

@NgModule({
  declarations: [
    MainLayoutComponent,
    BlankLayoutComponent,
    SidebarComponent,
    NavbarComponent,
    FooterComponent,
    ToastComponent,
    SearchOverlayComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    RouterModule,
    IconComponent,
    CloverLogoComponent,
    TranslocoModule
  ],
  exports: [
    SidebarComponent,
    NavbarComponent,
    FooterComponent,
    MainLayoutComponent,
    BlankLayoutComponent,
    ToastComponent,
    SearchOverlayComponent,
    IconComponent,
    CloverLogoComponent,
    TranslocoModule
  ]
})
export class LayoutsModule { }
