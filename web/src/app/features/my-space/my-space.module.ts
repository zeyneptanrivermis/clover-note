import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterModule } from '@angular/router';
import { MySpaceComponent } from './my-space.component';
import { MySpaceRoutingModule } from './my-space-routing.module';
import { SharedModule } from '../../shared/shared.module';
import { TranslocoModule } from '@jsverse/transloco';

@NgModule({
  declarations: [
    MySpaceComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    RouterModule,
    MySpaceRoutingModule,
    SharedModule,
    TranslocoModule
  ]
})
export class MySpaceModule {}
