import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { RepositoryService } from '../repository.service';
import { NoteService, NoteListItem } from '../../../core/services/note.service';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';

@Component({
  selector: 'app-repository-detail',
  standalone: false,
  templateUrl: './repository-detail.component.html'
})
export class RepositoryDetailComponent implements OnInit {

  repo: any;
  notes: any[] = [];
  isLoadingNotes = false;

  previewNote: NoteListItem | null = null;
  isLoadingPreview = false;
  safePreviewUrl: SafeResourceUrl | null = null;

  showUpdateModal = false;
  isUpdatingRepo = false;
  updateData = { name: '', description: '', visibility: 'Public' };

  showDeleteRepoModal = false;
  isDeletingRepo = false;
  deleteRepoError = '';

  constructor(
    private route: ActivatedRoute,
    private router: Router,
    private repoService: RepositoryService,
    private noteService: NoteService,
    private sanitizer: DomSanitizer
  ) {}

  ngOnInit(): void {
    this.route.paramMap.subscribe(params => {
      const id = params.get('id');
      if (id) {
        this.loadRepo(id);
        this.loadNotes(id);
      }
    });
  }

  loadRepo(id: string) {
    this.repoService.getRepository(id).subscribe(res => {
      this.repo = res;
    });
  }

  loadNotes(id: string) {
    this.isLoadingNotes = true;
    this.noteService.getNotesByRepository(id).subscribe({
      next: (res) => {
        if (res.succeeded && res.data) {
          this.notes = res.data;
        }
        this.isLoadingNotes = false;
      },
      error: () => {
        this.isLoadingNotes = false;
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

  closePreview(): void {
    this.previewNote = null;
    this.safePreviewUrl = null;
  }

  isPdf(note: NoteListItem): boolean {
    return note.fileType === 'application/pdf' || note.fileUrl?.toLowerCase().includes('.pdf');
  }

  isImage(note: NoteListItem): boolean {
    return note.fileType?.startsWith('image/') || /\.(png|jpg|jpeg|gif|webp)/i.test(note.fileUrl);
  }

  formatDate(dateStr: string): string {
    return new Date(dateStr).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
  }

  openUpdateModal(): void {
    const v = this.repo.visibility;
    const visibilityStr = v === 0 ? 'FollowersOnly' : v === 2 ? 'Private' : 'Public';
    this.updateData = {
      name: this.repo.name,
      description: this.repo.description,
      visibility: visibilityStr
    };
    this.showUpdateModal = true;
  }

  closeUpdateModal(): void {
    this.showUpdateModal = false;
  }

  submitUpdateRepo(): void {
    if (!this.updateData.name.trim()) return;
    
    this.isUpdatingRepo = true;
    const visStr = this.updateData.visibility;
    const visEnum = visStr === 'FollowersOnly' ? 0 : visStr === 'Private' ? 2 : 1;

    const payload = {
      name: this.updateData.name,
      description: this.updateData.description,
      visibility: visEnum
    };

    this.repoService.updateRepository(this.repo.id, payload).subscribe({
      next: () => {
        this.isUpdatingRepo = false;
        this.closeUpdateModal();
        this.loadRepo(this.repo.id);
      },
      error: () => {
        this.isUpdatingRepo = false;
      }
    });
  }

  openDeleteRepoModal(): void {
    this.deleteRepoError = '';
    this.showDeleteRepoModal = true;
  }

  closeDeleteRepoModal(): void {
    this.showDeleteRepoModal = false;
  }

  confirmDeleteRepo(): void {
    this.isDeletingRepo = true;
    this.deleteRepoError = '';

    this.repoService.deleteRepository(this.repo.id).subscribe({
      next: () => {
        this.isDeletingRepo = false;
        this.closeDeleteRepoModal();
        this.router.navigate(['/repository']);
      },
      error: (err) => {
        this.isDeletingRepo = false;
        this.deleteRepoError = err.error?.message || 'Depo silinemedi.';
      }
    });
  }
}