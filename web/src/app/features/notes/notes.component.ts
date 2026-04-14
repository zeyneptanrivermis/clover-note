import { Component, OnInit } from '@angular/core';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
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
  isLoadingPreview = false;
  safePreviewUrl: SafeResourceUrl | null = null;

  // Edit modal state
  showEditModal = false;
  editingNote: NoteListItem | null = null;
  editTitle = '';
  editVisibility: VisibilityType = 'Public';
  editFile: File | null = null;
  editFileName = '';
  isEditing = false;
  editErrorMessage = '';
  editSuccessMessage = '';

  // Delete state
  showDeleteModal = false;
  deletingNote: NoteListItem | null = null;
  isDeleting = false;
  deleteError = '';

  // Share state
  showShareModal = false;
  sharingNote: NoteListItem | null = null;
  shareUserIdsInput = '';
  isSharing = false;
  shareError = '';
  shareSuccess = '';

  constructor(private noteService: NoteService, private sanitizer: DomSanitizer) {}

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
          this.logActivity('upload', this.title);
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
    this.safePreviewUrl = null;
    this.isLoadingPreview = true;

    this.noteService.getNoteById(note.id).subscribe({
      next: (data) => {
        this.isLoadingPreview = false;
        if (data?.fileUrl) {
          this.previewNote = data;
          this.safePreviewUrl = this.sanitizer.bypassSecurityTrustResourceUrl(data.fileUrl);
        }
        this.noteService.recordView(note.id).subscribe();
      },
      error: () => {
        this.isLoadingPreview = false;
      }
    });
  }

  toggleLike(event: Event, note: NoteListItem): void {
    event.stopPropagation();
    this.noteService.toggleLike(note.id).subscribe({
      next: () => {
        note.isLikedByMe = !note.isLikedByMe;
        note.likeCount += note.isLikedByMe ? 1 : -1;
      }
    });
  }

  openShareModal(event: Event, note: NoteListItem): void {
    event.stopPropagation();
    this.sharingNote = note;
    this.shareUserIdsInput = '';
    this.shareError = '';
    this.shareSuccess = '';
    this.showShareModal = true;
  }

  closeShareModal(): void {
    this.showShareModal = false;
    this.sharingNote = null;
  }

  submitShare(): void {
    if (!this.sharingNote) return;
    const userIds = this.shareUserIdsInput.split(',').map(s => s.trim()).filter(s => s.length > 0);
    if (userIds.length === 0) {
      this.shareError = 'Enter at least one User ID.';
      return;
    }
    this.isSharing = true;
    this.shareError = '';
    this.noteService.shareNote(this.sharingNote.id, userIds).subscribe({
      next: (res) => {
        this.isSharing = false;
        if (res.succeeded) {
          this.shareSuccess = 'Note shared!';
          setTimeout(() => this.closeShareModal(), 1000);
        } else {
          this.shareError = res.message || 'Share failed.';
        }
      },
      error: (err) => {
        this.isSharing = false;
        this.shareError = err.error?.message || 'An error occurred.';
      }
    });
  }

  closePreview(): void {
    this.previewNote = null;
    this.safePreviewUrl = null;
  }

  openEditModal(event: Event, note: NoteListItem): void {
    event.stopPropagation();
    this.editingNote = note;
    this.editTitle = note.title;
    this.editVisibility = note.visibility as VisibilityType;
    this.editFile = null;
    this.editFileName = '';
    this.editErrorMessage = '';
    this.editSuccessMessage = '';
    this.showEditModal = true;
  }

  closeEditModal(): void {
    this.showEditModal = false;
    this.editingNote = null;
  }

  onEditFileSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files[0]) {
      this.editFile = input.files[0];
      this.editFileName = input.files[0].name;
    }
  }

  submitEdit(): void {
    if (!this.editTitle.trim()) {
      this.editErrorMessage = 'Title is required.';
      return;
    }
    if (!this.editingNote) return;

    this.isEditing = true;
    this.editErrorMessage = '';

    this.noteService.updateNote(this.editingNote.id, {
      title: this.editTitle,
      visibility: this.editVisibility,
      file: this.editFile || undefined
    }).subscribe({
      next: (res) => {
        this.isEditing = false;
        if (res.succeeded) {
          this.editSuccessMessage = 'Note updated!';
          setTimeout(() => {
            this.closeEditModal();
            this.loadNotes();
          }, 800);
        } else {
          this.editErrorMessage = res.message || 'Update failed.';
        }
      },
      error: (err) => {
        this.isEditing = false;
        this.editErrorMessage = err.error?.message || err.error?.Message || 'An error occurred.';
      }
    });
  }

  isPdf(note: NoteListItem): boolean {
    return note.fileType === 'application/pdf' || note.fileUrl?.toLowerCase().includes('.pdf');
  }

  isImage(note: NoteListItem): boolean {
    return note.fileType?.startsWith('image/') || /\.(png|jpg|jpeg|gif|webp)/i.test(note.fileUrl);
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

  openDeleteModal(event: Event, note: NoteListItem): void {
    event.stopPropagation();
    this.deletingNote = note;
    this.deleteError = '';
    this.showDeleteModal = true;
  }

  closeDeleteModal(): void {
    this.showDeleteModal = false;
    this.deletingNote = null;
  }

  confirmDelete(): void {
    if (!this.deletingNote) return;
    this.isDeleting = true;
    this.deleteError = '';

    this.noteService.deleteNote(this.deletingNote.id).subscribe({
      next: (res) => {
        this.isDeleting = false;
        if (res.succeeded) {
          this.closeDeleteModal();
          this.loadNotes();
        } else {
          this.deleteError = res.message || 'Silinemedi.';
        }
      },
      error: (err) => {
        this.isDeleting = false;
        this.deleteError = err.error?.message || 'Bir hata oluştu.';
      }
    });
  }

  private logActivity(type: string, title: string): void {
    try {
      const log = JSON.parse(localStorage.getItem('clover_activity_log') || '[]');
      log.unshift({ type, title, timestamp: new Date().toISOString() });
      localStorage.setItem('clover_activity_log', JSON.stringify(log.slice(0, 50)));
    } catch {}
  }
}
