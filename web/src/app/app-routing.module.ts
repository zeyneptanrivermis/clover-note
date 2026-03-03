import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';

const routes: Routes = [
    { path: 'feed', loadChildren: () => import('./features/feed/feed.module').then(m => m.FeedModule) },
    { path: 'community', loadChildren: () => import('./features/community/community.module').then(m => m.CommunityModule) },
    { path: 'notes', loadChildren: () => import('./features/notes/notes.module').then(m => m.NotesModule) },
    { path: 'repository', loadChildren: () => import('./features/repository/repository.module').then(m => m.RepositoryModule) },
    { path: 'settings', loadChildren: () => import('./features/settings/settings.module').then(m => m.SettingsModule) },
    { path: 'profile', loadChildren: () => import('./features/profile/profile.module').then(m => m.ProfileModule) },
    { path: 'discovery', loadChildren: () => import('./features/discovery/discovery.module').then(m => m.DiscoveryModule) },
    { path: 'create-hub', loadChildren: () => import('./features/create-hub/create-hub.module').then(m => m.CreateHubModule) },
];

@NgModule({
    imports: [RouterModule.forRoot(routes)],
    exports: [RouterModule]
})
export class AppRoutingModule { }
