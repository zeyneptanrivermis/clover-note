import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { NotesComponent } from './notes.component';
import { NoteDetailComponent } from './note-detail/note-detail.component';
import { PurchasesComponent } from './purchases/purchases.component';

const routes: Routes = [
  { path: '', component: NotesComponent },
  { path: 'purchases', component: PurchasesComponent },
  { path: ':id', component: NoteDetailComponent }
];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class NotesRoutingModule { }
