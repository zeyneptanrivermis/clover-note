import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SearchBarComponent } from './components/search-bar/search-bar.component';
import { AppButtonComponent } from './components/app-button/app-button.component';
import { CommentsComponent } from './components/comments/comments.component';



@NgModule({
  declarations: [
    SearchBarComponent,
    AppButtonComponent,
    CommentsComponent
  ],
  imports: [
    CommonModule
  ]
})
export class SharedModule { }
