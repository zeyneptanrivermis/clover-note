import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { LayoutsModule } from '../../layouts/layouts.module';
import { RepositoryRoutingModule } from './repository-routing.module';
import { RepositoryComponent } from './repository.component';
import { RepositoryDetailComponent } from './repository-detail/repository-detail.component';
import { FormsModule } from '@angular/forms';


@NgModule({
  declarations: [
    RepositoryComponent,
    RepositoryDetailComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    RepositoryRoutingModule,
    LayoutsModule
  ]
})
export class RepositoryModule { }
