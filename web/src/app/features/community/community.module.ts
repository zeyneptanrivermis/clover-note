import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

import { CommunityRoutingModule } from './community-routing.module';
import { CommunityComponent } from './community.component';
import { CommunityDetailComponent } from './community-detail/community-detail.component';

@NgModule({
  declarations: [
    CommunityComponent,
    CommunityDetailComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    CommunityRoutingModule
  ]
})
export class CommunityModule { }
