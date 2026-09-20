import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

import { CommunityRoutingModule } from './community-routing.module';
import { CommunityComponent } from './community.component';
import { CommunityDetailComponent } from './community-detail/community-detail.component';
import { SharedModule } from '../../shared/shared.module';

@NgModule({
  declarations: [
    CommunityComponent,
    CommunityDetailComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    CommunityRoutingModule,
    SharedModule
  ]
})
export class CommunityModule { }
