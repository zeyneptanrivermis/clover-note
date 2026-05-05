import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterModule } from '@angular/router';
import { FormsModule } from '@angular/forms';

import { SavedRoutingModule } from './saved-routing.module';
import { SavedComponent } from './saved.component';

@NgModule({
  declarations: [
    SavedComponent
  ],
  imports: [
    CommonModule,
    RouterModule,
    SavedRoutingModule,
    FormsModule
  ]
})
export class SavedModule { }
