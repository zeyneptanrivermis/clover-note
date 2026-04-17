import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { RepositoryComponent } from './repository.component';
import { RepositoryDetailComponent } from './repository-detail/repository-detail.component';
import { InvitationsComponent } from './invitations/invitations.component';

const routes: Routes = [
  {
    path: '',
    component: RepositoryComponent
  },
  {
    path: 'invitations',
    component: InvitationsComponent
  },
  {
    path: ':id',
    component: RepositoryDetailComponent
  }
];
@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class RepositoryRoutingModule { }
