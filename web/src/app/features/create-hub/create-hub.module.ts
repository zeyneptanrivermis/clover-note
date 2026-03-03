import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';

import { CreateHubRoutingModule } from './create-hub-routing.module';
import { CreateHubComponent } from './create-hub.component';


@NgModule({
  declarations: [
    CreateHubComponent
  ],
  imports: [
    CommonModule,
    CreateHubRoutingModule
  ]
})
export class CreateHubModule { }
