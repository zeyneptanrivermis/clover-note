import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { SearchBarComponent } from './components/search-bar/search-bar.component';
import { AppButtonComponent } from './components/app-button/app-button.component';
import { CommentsComponent } from './components/comments/comments.component';
import { SearchableMultiSelectComponent } from './components/searchable-multiselect/searchable-multiselect.component';
import { TranslocoModule } from '@jsverse/transloco';
import { IconComponent } from './components/icon/icon.component';
import { CloverLogoComponent } from './components/logo/clover-logo.component';

@NgModule({
  declarations: [
    SearchBarComponent,
    AppButtonComponent,
    CommentsComponent,
    SearchableMultiSelectComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    TranslocoModule,
    IconComponent,
    CloverLogoComponent
  ],
  exports: [
    SearchBarComponent,
    AppButtonComponent,
    CommentsComponent,
    SearchableMultiSelectComponent,
    TranslocoModule,
    IconComponent,
    CloverLogoComponent
  ]
})
export class SharedModule { }
