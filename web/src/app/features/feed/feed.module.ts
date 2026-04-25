import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterModule } from '@angular/router';

import { FeedRoutingModule } from './feed-routing.module';
import { FeedComponent } from './feed.component';
import { FeedPageComponent } from './feed-page/feed-page.component';

import { LayoutsModule } from '../../layouts/layouts.module';

@NgModule({
  declarations: [
    FeedComponent,
    FeedPageComponent
  ],
  imports: [
    CommonModule,
    RouterModule,
    FeedRoutingModule,
    LayoutsModule
  ]
})
export class FeedModule { }
