import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { LayoutsModule } from '../../layouts/layouts.module';
import { RepositoryRoutingModule } from './repository-routing.module';
import { RepositoryComponent } from './repository.component';
import { RepositoryDetailComponent } from './repository-detail/repository-detail.component';
import { InvitationsComponent } from './invitations/invitations.component';
import { FormsModule } from '@angular/forms';


import { MatMenuModule } from '@angular/material/menu';


@NgModule({
  declarations: [
    RepositoryComponent,
    RepositoryDetailComponent,
    InvitationsComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    RepositoryRoutingModule,
    LayoutsModule,
    MatMenuModule
  ]
})
export class RepositoryModule { }
