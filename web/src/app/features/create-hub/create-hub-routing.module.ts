import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { CreateHubComponent } from './create-hub.component';

const routes: Routes = [{ path: '', component: CreateHubComponent }];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class CreateHubRoutingModule { }
