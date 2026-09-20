import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterModule } from '@angular/router';

import { FeedRoutingModule } from './feed-routing.module';
import { FeedComponent } from './feed.component';
import { FeedPageComponent } from './feed-page/feed-page.component';
import { PostDetailComponent } from './post-detail/post-detail.component';

import { LayoutsModule } from '../../layouts/layouts.module';
import { TranslocoModule } from '@jsverse/transloco';

@NgModule({
  declarations: [
    FeedComponent,
    FeedPageComponent,
    PostDetailComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    RouterModule,
    FeedRoutingModule,
    LayoutsModule,
    TranslocoModule
  ]
})
export class FeedModule { }
