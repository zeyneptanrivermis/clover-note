import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { AuthGuard } from './features/auth/auth.guard';
import { AdminGuard } from './core/guards/admin.guard';
import { MainLayoutComponent } from './layouts/main-layout/main-layout.component';
import { BlankLayoutComponent } from './layouts/blank-layout/blank-layout.component';

const routes: Routes = [
    { path: '', redirectTo: 'feed', pathMatch: 'full' },
    
    // Auth routes with BlankLayout (No Sidebar)
    {
      path: 'auth',
      component: BlankLayoutComponent,
      loadChildren: () => import('./features/auth/auth.module').then(m => m.AuthModule)
    },

    // Main App routes with MainLayout (Sidebar + Navbar)
    {
      path: '',
      component: MainLayoutComponent,
      canActivate: [AuthGuard],
      children: [
        { path: 'feed', loadChildren: () => import('./features/feed/feed.module').then(m => m.FeedModule) },
        { path: 'my-space', loadChildren: () => import('./features/my-space/my-space.module').then(m => m.MySpaceModule) },
        { path: 'community', loadChildren: () => import('./features/community/community.module').then(m => m.CommunityModule) },
        { path: 'notes', loadChildren: () => import('./features/notes/notes.module').then(m => m.NotesModule) },
        { path: 'repository', loadChildren: () => import('./features/repository/repository.module').then(m => m.RepositoryModule) },
        { path: 'settings', loadChildren: () => import('./features/settings/settings.module').then(m => m.SettingsModule) },
        { path: 'profile', loadChildren: () => import('./features/profile/profile.module').then(m => m.ProfileModule) },
        { path: 'discovery', loadChildren: () => import('./features/discovery/discovery.module').then(m => m.DiscoveryModule) },
        { path: 'create-hub', loadChildren: () => import('./features/create-hub/create-hub.module').then(m => m.CreateHubModule) },
        { path: 'messages', loadChildren: () => import('./features/messages/messages.module').then(m => m.MessagesModule) },
        { path: 'saved', loadChildren: () => import('./features/saved/saved.module').then(m => m.SavedModule) },
        { path: 'notifications', loadChildren: () => import('./features/notifications/notifications.module').then(m => m.NotificationsModule) },
        { path: 'admin', canActivate: [AdminGuard], loadChildren: () => import('./features/admin/admin.module').then(m => m.AdminModule) },
      ]
    }
];

@NgModule({
    imports: [RouterModule.forRoot(routes)],
    exports: [RouterModule]
})
export class AppRoutingModule { }
