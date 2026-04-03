import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

import { DiscoveryRoutingModule } from './discovery-routing.module';
import { DiscoveryComponent } from './discovery.component';
import { LayoutsModule } from '../../layouts/layouts.module';


@NgModule({
  declarations: [
    DiscoveryComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    DiscoveryRoutingModule,
    LayoutsModule
  ]
})
export class DiscoveryModule { }
