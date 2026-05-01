import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';

import { SavedRoutingModule } from './saved-routing.module';
import { SavedComponent } from './saved.component';


import { FormsModule } from '@angular/forms';

@NgModule({
  declarations: [
    SavedComponent
  ],
  imports: [
    CommonModule,
    SavedRoutingModule,
    FormsModule
  ]
})
export class SavedModule { }
