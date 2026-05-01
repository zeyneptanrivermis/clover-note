import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { ProfileComponent } from './profile.component';
import { CompleteProfileComponent } from './pages/complete-profile/complete-profile.component';
import { UserPostsComponent } from './user-posts/user-posts.component';
const routes: Routes = [
  { path: '', component: ProfileComponent },
  { path: 'complete', component: CompleteProfileComponent },
  { path: ':id/posts', component: UserPostsComponent },
  { path: ':id', component: ProfileComponent }
];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class ProfileRoutingModule { }

