import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { MainLayoutComponent } from './main-layout/main-layout.component';
import { BlankLayoutComponent } from './blank-layout/blank-layout.component';



@NgModule({
  declarations: [
    MainLayoutComponent,
    BlankLayoutComponent
  ],
  imports: [
    CommonModule
  ]
})
export class LayoutsModule { }
