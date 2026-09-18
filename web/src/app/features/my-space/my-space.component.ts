import { Component, OnInit, OnDestroy } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { Subject } from 'rxjs';
import { takeUntil } from 'rxjs/operators';
import { NoteService, NoteListItem, VisibilityType, CreateNoteRequest } from '../../core/services/note.service';
import { RepositoryService } from '../repository/repository.service';
import { PaymentService, PaidAccess } from '../../core/services/payment.service';
import { CollectionService, CollectionDto } from '../../core/services/collection.service';
import { AuthService } from '../auth/auth.service';

export type MySpaceTab = 'notes' | 'repositories' | 'saved' | 'purchases';

@Component({
  selector: 'app-my-space',
  standalone: false,
  templateUrl: './my-space.component.html',
  styleUrl: './my-space.component.css'
})
export class MySpaceComponent implements OnInit, OnDestroy {
  private destroy$ = new Subject<void>();
  activeTab: MySpaceTab = 'notes';

  // Global search in My Space
  searchQuery = '';

  // Notes state
  notes: NoteListItem[] = [];
  isLoadingNotes = false;
  activeTag: string | null = null;
  showCreateNoteModal = false;
  newNoteTitle = '';
  newNoteDescription = '';
  newNoteVisibility: VisibilityType = 'Public';
  newNoteFile: File | null = null;
  newNoteFileName = '';
  isSavingNote = false;
  noteErrorMessage = '';
  previewNote: NoteListItem | null = null;
  safePreviewUrl: SafeResourceUrl | null = null;
  isLoadingPreview = false;

  // Repositories state
  repos: any[] = [];
  isLoadingRepos = false;
  showCreateRepoModal = false;
  isCreatingRepo = false;
  newRepo = { name: '', description: '', visibility: 1, color: '#19C37D' };
  repoErrorMessage = '';

  // Saved state
  savedNotes: any[] = [];
  collections: CollectionDto[] = [];
  isLoadingSaved = false;

  // Purchases state
  purchases: PaidAccess[] = [];
  isLoadingPurchases = false;

  constructor(
    private noteService: NoteService,
    private repositoryService: RepositoryService,
    private paymentService: PaymentService,
    private collectionService: CollectionService,
    private authService: AuthService,
    private sanitizer: DomSanitizer,
    private route: ActivatedRoute,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.route.queryParams.pipe(takeUntil(this.destroy$)).subscribe(params => {
      if (params['tab']) {
        const t = params['tab'] as MySpaceTab;
        if (['notes', 'repositories', 'saved', 'purchases'].includes(t)) {
          this.activeTab = t;
        }
      }
      if (params['action'] === 'upload') {
        this.activeTab = 'notes';
        this.openCreateNoteModal();
      } else if (params['action'] === 'new-repo') {
        this.activeTab = 'repositories';
        this.openCreateRepoModal();
      }
    });

    this.loadNotes();
    this.loadRepositories();
    this.loadSaved();
    this.loadPurchases();
  }

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
  }

  setTab(tab: MySpaceTab): void {
    this.activeTab = tab;
    this.router.navigate([], {
      relativeTo: this.route,
      queryParams: { tab },
      queryParamsHandling: 'merge'
    });
  }

  // --- Notes Methods ---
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

  get filteredNotes(): NoteListItem[] {
    let list = this.notes;
    if (this.activeTag) {
      list = list.filter(n => n.tags?.includes(this.activeTag!));
    }
    if (this.searchQuery.trim()) {
      const q = this.searchQuery.toLowerCase().trim();
      list = list.filter(n =>
        n.title?.toLowerCase().includes(q) ||
        n.description?.toLowerCase().includes(q) ||
        n.tags?.some(t => t.toLowerCase().includes(q))
      );
    }
    return list;
  }

  get allTags(): string[] {
    const set = new Set<string>();
    this.notes.forEach(n => n.tags?.forEach(t => set.add(t)));
    return Array.from(set).sort();
  }

  setTagFilter(tag: string): void {
    this.activeTag = this.activeTag === tag ? null : tag;
  }

  openCreateNoteModal(): void {
    this.newNoteTitle = '';
    this.newNoteDescription = '';
    this.newNoteVisibility = 'Public';
    this.newNoteFile = null;
    this.newNoteFileName = '';
    this.noteErrorMessage = '';
    this.showCreateNoteModal = true;
  }

  closeCreateNoteModal(): void {
    this.showCreateNoteModal = false;
  }

  onNoteFileSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files.length > 0) {
      this.newNoteFile = input.files[0];
      this.newNoteFileName = this.newNoteFile.name;
    }
  }

  saveNewNote(): void {
    if (!this.newNoteTitle.trim()) {
      this.noteErrorMessage = 'Please provide a title for your note.';
      return;
    }
    if (!this.newNoteFile) {
      this.noteErrorMessage = 'Please select a file to upload.';
      return;
    }

    this.isSavingNote = true;
    this.noteErrorMessage = '';

    const req: CreateNoteRequest = {
      title: this.newNoteTitle.trim(),
      description: this.newNoteDescription.trim(),
      visibility: this.newNoteVisibility,
      file: this.newNoteFile
    };

    this.noteService.createNote(req).subscribe({
      next: () => {
        this.isSavingNote = false;
        this.closeCreateNoteModal();
        this.loadNotes();
      },
      error: (err: any) => {
        this.isSavingNote = false;
        this.noteErrorMessage = err?.error?.message || 'Failed to create note.';
      }
    });
  }

  openPreview(note: NoteListItem): void {
    this.previewNote = note;
    this.safePreviewUrl = null;
    if (note.fileUrl) {
      this.safePreviewUrl = this.sanitizer.bypassSecurityTrustResourceUrl(note.fileUrl);
    }
  }

  closePreview(): void {
    this.previewNote = null;
    this.safePreviewUrl = null;
  }

  isPdf(note: NoteListItem): boolean {
    return !!(note.fileType?.toLowerCase().includes('pdf') || note.fileUrl?.toLowerCase().endsWith('.pdf'));
  }

  isImage(note: NoteListItem): boolean {
    const ext = note.fileUrl?.toLowerCase().split('.').pop() || '';
    return !!(note.fileType?.toLowerCase().includes('image') || ['jpg', 'jpeg', 'png', 'webp', 'gif'].includes(ext));
  }

  formatDate(dateStr?: string): string {
    if (!dateStr) return '';
    const d = new Date(dateStr);
    return d.toLocaleDateString('tr-TR', { day: 'numeric', month: 'short', year: 'numeric' });
  }

  // --- Repositories Methods ---
  loadRepositories(): void {
    this.isLoadingRepos = true;
    this.repositoryService.getMyRepositories().subscribe({
      next: (res: any) => {
        this.repos = Array.isArray(res) ? res : (res?.data ?? []);
        this.isLoadingRepos = false;
      },
      error: () => { this.isLoadingRepos = false; }
    });
  }

  get filteredRepos(): any[] {
    if (!this.searchQuery.trim()) return this.repos;
    const q = this.searchQuery.toLowerCase().trim();
    return this.repos.filter(r =>
      r.name?.toLowerCase().includes(q) ||
      r.description?.toLowerCase().includes(q)
    );
  }

  openCreateRepoModal(): void {
    this.newRepo = { name: '', description: '', visibility: 1, color: '#19C37D' };
    this.repoErrorMessage = '';
    this.showCreateRepoModal = true;
  }

  closeCreateRepoModal(): void {
    this.showCreateRepoModal = false;
  }

  saveNewRepo(): void {
    if (!this.newRepo.name.trim()) {
      this.repoErrorMessage = 'Repository name is required.';
      return;
    }
    this.isCreatingRepo = true;
    this.repoErrorMessage = '';

    this.repositoryService.createRepository(this.newRepo).subscribe({
      next: () => {
        this.isCreatingRepo = false;
        this.closeCreateRepoModal();
        this.loadRepositories();
      },
      error: (err: any) => {
        this.isCreatingRepo = false;
        this.repoErrorMessage = err?.error?.message || 'Failed to create repository.';
      }
    });
  }

  goToRepo(id: string): void {
    this.router.navigate(['/repository', id]);
  }

  // --- Saved Methods ---
  loadSaved(): void {
    this.isLoadingSaved = true;
    this.collectionService.getMyCollections().subscribe({
      next: (cols: CollectionDto[]) => {
        this.collections = cols || [];
        this.isLoadingSaved = false;
      },
      error: () => { this.isLoadingSaved = false; }
    });
  }

  // --- Purchases Methods ---
  loadPurchases(): void {
    this.isLoadingPurchases = true;
    this.paymentService.getMyAccessList().subscribe({
      next: (res: any) => {
        this.purchases = res?.data || [];
        this.isLoadingPurchases = false;
      },
      error: () => { this.isLoadingPurchases = false; }
    });
  }
}
