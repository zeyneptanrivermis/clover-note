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
    RouterModule
  ],
  exports: [
    SidebarComponent,
    NavbarComponent,
    FooterComponent,
    MainLayoutComponent,
    BlankLayoutComponent,
    ToastComponent,
    SearchOverlayComponent
  ]
})
export class LayoutsModule { }
