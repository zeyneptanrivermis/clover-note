import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { AuthGuard } from './features/auth/auth.guard';

const routes: Routes = [
    { path: '', redirectTo: 'auth/login', pathMatch: 'full' },
    { path: 'auth', loadChildren: () => import('./features/auth/auth.module').then(m => m.AuthModule) },
    { path: 'feed', loadChildren: () => import('./features/feed/feed.module').then(m => m.FeedModule), canActivate: [AuthGuard] },
    { path: 'community', loadChildren: () => import('./features/community/community.module').then(m => m.CommunityModule), canActivate: [AuthGuard] },
    { path: 'notes', loadChildren: () => import('./features/notes/notes.module').then(m => m.NotesModule), canActivate: [AuthGuard] },
    { path: 'repository', loadChildren: () => import('./features/repository/repository.module').then(m => m.RepositoryModule), canActivate: [AuthGuard] },
    { path: 'settings', loadChildren: () => import('./features/settings/settings.module').then(m => m.SettingsModule), canActivate: [AuthGuard] },
    { path: 'profile', loadChildren: () => import('./features/profile/profile.module').then(m => m.ProfileModule), canActivate: [AuthGuard] },
    { path: 'discovery', loadChildren: () => import('./features/discovery/discovery.module').then(m => m.DiscoveryModule), canActivate: [AuthGuard] },
    { path: 'create-hub', loadChildren: () => import('./features/create-hub/create-hub.module').then(m => m.CreateHubModule), canActivate: [AuthGuard] },
];

@NgModule({
    imports: [RouterModule.forRoot(routes)],
    exports: [RouterModule]
})
export class AppRoutingModule { }
