import { Component, OnInit, OnDestroy } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Subject } from 'rxjs';
import { takeUntil } from 'rxjs/operators';
import { AuthService } from '../../features/auth/auth.service';
import { CollectionService, CollectionDto, CollectionNoteDto } from '../../core/services/collection.service';

@Component({
  selector: 'app-saved',
  standalone: false,
  templateUrl: './saved.component.html',
  styleUrls: ['./saved.component.css']
})
export class SavedComponent implements OnInit, OnDestroy {
  private destroy$ = new Subject<void>();
  activeTab: 'saved' | 'collections' = 'saved';

  savedNotes: any[] = [];
  isLoadingSaved = false;

  collections: CollectionDto[] = [];
  isLoadingCollections = false;
  activeCollection: CollectionDto | null = null;
  collectionNotes: CollectionNoteDto[] = [];
  isLoadingCollectionNotes = false;
  showCreateCollection = false;
  newCollectionName = '';
  newCollectionPublic = false;
  isCreatingCollection = false;

  constructor(
    private authService: AuthService,
    private collectionService: CollectionService,
    private http: HttpClient,
    private router: Router,
    private route: ActivatedRoute
  ) {}

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
  }

  ngOnInit(): void {
    this.route.queryParamMap.pipe(takeUntil(this.destroy$)).subscribe(qp => {
      const tab = qp.get('tab');
      if (tab === 'collections') {
        this.activeTab = 'collections';
      } else {
        this.activeTab = 'saved';
      }
    });

    this.loadSavedNotes();
    this.loadCollections();
  }

  setTab(tab: 'saved' | 'collections'): void {
    this.activeTab = tab;
    this.router.navigate([], {
      relativeTo: this.route,
      queryParams: { tab },
      queryParamsHandling: 'merge'
    });
  }

  loadSavedNotes(): void {
    this.isLoadingSaved = true;
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    const url = `${protocol}//localhost:${port}/api/notebookmark/my-bookmarks`;
    const token = this.authService.getToken() ?? '';
    this.http.get<any>(url, { headers: new HttpHeaders({ Authorization: `Bearer ${token}` }) }).subscribe({
      next: (res: any) => {
        this.savedNotes = Array.isArray(res) ? res : (res?.data ?? []);
        this.isLoadingSaved = false;
      },
      error: () => { this.isLoadingSaved = false; }
    });
  }

  loadCollections(): void {
    this.isLoadingCollections = true;
    this.collectionService.getMyCollections().subscribe({
      next: (res) => { this.collections = res; this.isLoadingCollections = false; },
      error: () => { this.isLoadingCollections = false; }
    });
  }

  openCollection(col: CollectionDto): void {
    if (this.activeCollection?.id === col.id) {
      this.activeCollection = null;
      this.collectionNotes = [];
      return;
    }
    this.activeCollection = col;
    this.isLoadingCollectionNotes = true;
    this.collectionService.getNotes(col.id).subscribe({
      next: (notes) => { this.collectionNotes = notes; this.isLoadingCollectionNotes = false; },
      error: () => { this.isLoadingCollectionNotes = false; }
    });
  }

  createCollection(): void {
    if (!this.newCollectionName.trim() || this.isCreatingCollection) return;
    this.isCreatingCollection = true;
    this.collectionService.create(this.newCollectionName.trim(), this.newCollectionPublic).subscribe({
      next: () => {
        this.isCreatingCollection = false;
        this.showCreateCollection = false;
        this.newCollectionName = '';
        this.newCollectionPublic = false;
        this.loadCollections();
      },
      error: () => { this.isCreatingCollection = false; }
    });
  }

  deleteCollection(col: CollectionDto): void {
    if (!confirm(`Delete collection "${col.name}"?`)) return;
    this.collectionService.delete(col.id).subscribe({
      next: () => {
        this.collections = this.collections.filter(c => c.id !== col.id);
        if (this.activeCollection?.id === col.id) {
          this.activeCollection = null;
          this.collectionNotes = [];
        }
      }
    });
  }

  removeFromCollection(noteId: string): void {
    if (!this.activeCollection) return;
    this.collectionService.removeNote(this.activeCollection.id, noteId).subscribe({
      next: () => {
        this.collectionNotes = this.collectionNotes.filter(n => n.id !== noteId);
        const col = this.collections.find(c => c.id === this.activeCollection!.id);
        if (col) col.noteCount--;
      }
    });
  }

  openNotePreview(noteId: string): void {
    this.router.navigate(['/notes', noteId]);
  }
}
