import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { CommunityComponent } from './community.component';
import { CommunityDetailComponent } from './community-detail/community-detail.component';

const routes: Routes = [
  { path: '', component: CommunityComponent },
  { path: ':id', component: CommunityDetailComponent }
];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class CommunityRoutingModule { }
