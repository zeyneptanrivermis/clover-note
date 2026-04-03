import { Component, OnInit } from '@angular/core';
import { NoteService, NoteListItem, VisibilityType } from '../../core/services/note.service';

@Component({
  selector: 'app-notes',
  standalone: false,
  templateUrl: './notes.component.html',
  styleUrl: './notes.component.css'
})
export class NotesComponent implements OnInit {
  showCreateModal = false;

  title = '';
  visibility: VisibilityType = 'Public';
  selectedFile: File | null = null;
  fileName = '';

  isSaving = false;
  errorMessage = '';
  successMessage = '';

  notes: NoteListItem[] = [];
  isLoadingNotes = true;

  previewNote: NoteListItem | null = null;

  constructor(private noteService: NoteService) {}

  ngOnInit(): void {
    this.loadNotes();
  }

  loadNotes(): void {
    this.isLoadingNotes = true;
    this.noteService.getMyNotes().subscribe({
      next: (res) => {
        this.notes = res.succeeded ? res.data : [];
        this.isLoadingNotes = false;
      },
      error: () => { this.isLoadingNotes = false; }
    });
  }

  openCreateModal(): void {
    this.title = '';
    this.visibility = 'Public';
    this.selectedFile = null;
    this.fileName = '';
    this.errorMessage = '';
    this.successMessage = '';
    this.showCreateModal = true;
  }

  closeModal(): void {
    this.showCreateModal = false;
  }

  onFileSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files[0]) {
      this.selectedFile = input.files[0];
      this.fileName = input.files[0].name;
    }
  }

  submit(): void {
    if (!this.title.trim()) {
      this.errorMessage = 'Title is required.';
      return;
    }
    if (!this.selectedFile) {
      this.errorMessage = 'Please select a file.';
      return;
    }

    this.isSaving = true;
    this.errorMessage = '';

    this.noteService.createNote({
      title: this.title,
      file: this.selectedFile,
      visibility: this.visibility
    }).subscribe({
      next: (res) => {
        this.isSaving = false;
        if (res.succeeded) {
          this.successMessage = 'Note uploaded!';
          setTimeout(() => {
            this.closeModal();
            this.loadNotes();
          }, 800);
        } else {
          this.errorMessage = res.message || 'Upload failed.';
        }
      },
      error: (err) => {
        this.isSaving = false;
        this.errorMessage = err.error?.message || err.error?.Message || 'An error occurred.';
      }
    });
  }

  openPreview(note: NoteListItem): void {
    this.previewNote = note;
  }

  closePreview(): void {
    this.previewNote = null;
  }

  isPdf(note: NoteListItem): boolean {
    return note.fileType === 'application/pdf' || note.fileUrl?.endsWith('.pdf');
  }

  isImage(note: NoteListItem): boolean {
    return note.fileType?.startsWith('image/') || /\.(png|jpg|jpeg|gif|webp)$/i.test(note.fileUrl);
  }

  getVisibilityIcon(visibility: string): string {
    switch (visibility) {
      case 'Public': return '🌐';
      case 'FollowersOnly': return '👥';
      case 'Private': return '🔒';
      default: return '🌐';
    }
  }

  formatDate(dateStr: string): string {
    return new Date(dateStr).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
  }
}
