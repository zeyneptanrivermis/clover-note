import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterModule } from '@angular/router';

import { NotesRoutingModule } from './notes-routing.module';
import { NotesComponent } from './notes.component';
import { NoteDetailComponent } from './note-detail/note-detail.component';
import { PurchasesComponent } from './purchases/purchases.component';
import { LayoutsModule } from '../../layouts/layouts.module';


@NgModule({
  declarations: [
    NotesComponent,
    NoteDetailComponent,
    PurchasesComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    RouterModule,
    NotesRoutingModule,
    LayoutsModule
  ]
})
export class NotesModule { }
