import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule } from '@angular/forms';

import { ProfileRoutingModule } from './profile-routing.module';
import { ProfileComponent } from './profile.component';
import { LayoutsModule } from '../../layouts/layouts.module';
import { CompleteProfileComponent } from './pages/complete-profile/complete-profile.component';

@NgModule({
  declarations: [
    ProfileComponent,
    CompleteProfileComponent
  ],
  imports: [
    CommonModule,
    ReactiveFormsModule,
    ProfileRoutingModule,
    LayoutsModule
  ]
})
export class ProfileModule { }

