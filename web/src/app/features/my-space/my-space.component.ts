import { Component, OnInit, OnDestroy, HostListener } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { Subject } from 'rxjs';
import { takeUntil } from 'rxjs/operators';
import { NoteService, NoteListItem, VisibilityType, CreateNoteRequest } from '../../core/services/note.service';
import { RepositoryService } from '../repository/repository.service';
import { PaymentService } from '../../core/services/payment.service';
import { CollectionService, CollectionDto } from '../../core/services/collection.service';
import { AuthService } from '../auth/auth.service';

export type MySpaceTab = 'notes' | 'repositories' | 'saved' | 'liked';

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
  searchFocused = false;

  focusSearch(input?: HTMLInputElement): void {
    if (input) input.focus();
  }

  clearSearch(event?: Event): void {
    if (event) event.stopPropagation();
    this.searchQuery = '';
  }

  // Minimal create dropdown state
  showCreateDropdown = false;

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

  // Liked state
  likedNotes: NoteListItem[] = [];
  isLoadingLiked = false;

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

  @HostListener('document:click', ['$event'])
  onDocumentClick(event: MouseEvent): void {
    const target = event.target as HTMLElement;
    if (!target.closest('.create-dropdown-container')) {
      this.showCreateDropdown = false;
    }
  }

  get tabs(): { id: MySpaceTab; key: string; count: number }[] {
    return [
      { id: 'notes', key: 'MY_SPACE.NOTES', count: this.notes.length },
      { id: 'repositories', key: 'MY_SPACE.REPOSITORIES', count: this.repos.length },
      { id: 'saved', key: 'MY_SPACE.SAVED', count: this.collections.length + this.savedNotes.length },
      { id: 'liked', key: 'MY_SPACE.LIKED', count: this.likedNotes.length }
    ];
  }

  get activeTabCount(): number {
    switch (this.activeTab) {
      case 'notes': return this.filteredNotes.length;
      case 'repositories': return this.filteredRepos.length;
      case 'saved': return this.collections.length + this.savedNotes.length;
      case 'liked': return this.filteredLikedNotes.length;
      default: return 0;
    }
  }

  toggleCreateDropdown(event: Event): void {
    event.stopPropagation();
    this.showCreateDropdown = !this.showCreateDropdown;
  }

  ngOnInit(): void {
    this.route.queryParams.pipe(takeUntil(this.destroy$)).subscribe(params => {
      if (params['tab']) {
        const t = params['tab'] as MySpaceTab;
        if (['notes', 'repositories', 'saved', 'liked'].includes(t)) {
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
    this.loadLikedNotes();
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

  setTagFilter(tag: string | null): void {
    if (tag === null) {
      this.activeTag = null;
    } else {
      this.activeTag = this.activeTag === tag ? null : tag;
    }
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

  // --- Liked Methods ---
  loadLikedNotes(): void {
    this.isLoadingLiked = true;
    this.noteService.getLikedNotes().subscribe({
      next: (res) => {
        this.likedNotes = res.succeeded ? (res.data || []) : [];
        this.isLoadingLiked = false;
      },
      error: () => { this.isLoadingLiked = false; }
    });
  }

  get filteredLikedNotes(): NoteListItem[] {
    if (!this.searchQuery.trim()) return this.likedNotes;
    const q = this.searchQuery.toLowerCase().trim();
    return this.likedNotes.filter(n =>
      n.title?.toLowerCase().includes(q) ||
      n.description?.toLowerCase().includes(q) ||
      n.creatorName?.toLowerCase().includes(q) ||
      n.tags?.some(t => t.toLowerCase().includes(q))
    );
  }

  toggleLike(note: NoteListItem, event: Event): void {
    event.stopPropagation();
    this.noteService.toggleLike(note.id).subscribe({
      next: () => {
        note.isLikedByMe = !note.isLikedByMe;
        note.likeCount += note.isLikedByMe ? 1 : -1;
        if (!note.isLikedByMe) {
          this.likedNotes = this.likedNotes.filter(n => n.id !== note.id);
        }
      }
    });
  }

  goToNoteDetail(noteId: string): void {
    this.router.navigate(['/notes', noteId]);
  }
}
