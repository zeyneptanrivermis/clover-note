import { Component, HostListener, OnInit, ElementRef, ViewChild } from '@angular/core';
import { Router } from '@angular/router';
import { NoteService } from '../../../core/services/note.service';
import { CommunityService } from '../../../features/community/community.service';
import { ProfileService } from '../../../core/services/profile.service';
import { FeedService } from '../../../core/services/feed.service';
import { debounceTime, distinctUntilChanged, Subject, forkJoin, of, Observable } from 'rxjs';
import { catchError } from 'rxjs/operators';

@Component({
  selector: 'app-search-overlay',
  standalone: false,
  template: `
    <div *ngIf="isOpen" class="fixed inset-0 z-[10000] flex items-start justify-center pt-[15vh] px-4">
      <!-- Backdrop -->
      <div class="fixed inset-0 bg-slate-900/40 backdrop-blur-sm animate-fade" (click)="close()"></div>
      
      <!-- Search Modal -->
      <div class="w-full max-w-2xl bg-white dark:bg-slate-900 rounded-3xl shadow-2xl border border-slate-200 dark:border-slate-800 overflow-hidden animate-scale relative z-10">
        
        <!-- Header -->
        <div class="flex items-center gap-4 px-6 py-5 border-b border-slate-100 dark:border-slate-800">
          <svg class="w-6 h-6 text-slate-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
          </svg>
          <input #searchInput type="text" [(ngModel)]="query" (ngModelChange)="onQueryChange()"
            placeholder="Search notes, communities, or people..."
            class="flex-1 bg-transparent border-none text-lg font-medium text-slate-800 dark:text-slate-100 focus:ring-0 placeholder:text-slate-400" />
          <div class="flex items-center gap-2">
            <span class="px-2 py-1 bg-slate-100 dark:bg-slate-800 text-slate-500 rounded text-[10px] font-bold uppercase">ESC</span>
          </div>
        </div>

        <!-- Results Area -->
        <div class="max-h-[60vh] overflow-y-auto p-2">
          
          <!-- Empty State / Hints -->
          <div *ngIf="!query && !isSearching" class="py-12 text-center">
            <p class="text-sm font-bold text-slate-400 uppercase tracking-widest mb-4">Quick Links</p>
            <div class="grid grid-cols-2 sm:grid-cols-3 gap-3 px-8">
              <button (click)="navigateTo('/feed')" class="p-4 bg-slate-50 dark:bg-slate-800/50 rounded-2xl hover:bg-green-50 dark:hover:bg-green-500/10 transition-colors group">
                <p class="text-xs font-bold text-slate-600 dark:text-slate-400 group-hover:text-green-600">Home</p>
              </button>
              <button (click)="navigateTo('/discovery')" class="p-4 bg-slate-50 dark:bg-slate-800/50 rounded-2xl hover:bg-green-50 dark:hover:bg-green-500/10 transition-colors group">
                <p class="text-xs font-bold text-slate-600 dark:text-slate-400 group-hover:text-green-600">Explore</p>
              </button>
              <button (click)="navigateTo('/notes')" class="p-4 bg-slate-50 dark:bg-slate-800/50 rounded-2xl hover:bg-green-50 dark:hover:bg-green-500/10 transition-colors group">
                <p class="text-xs font-bold text-slate-600 dark:text-slate-400 group-hover:text-green-600">Notes</p>
              </button>
            </div>
          </div>

          <!-- Loading -->
          <div *ngIf="isSearching" class="py-12 flex flex-col items-center gap-4">
            <div class="w-8 h-8 border-3 border-slate-100 border-t-green-500 rounded-full animate-spin"></div>
            <p class="text-xs font-bold text-slate-400 uppercase tracking-widest">Searching...</p>
          </div>

          <!-- Results -->
          <div *ngIf="!isSearching && query" class="space-y-6 p-4">
            
            <!-- People -->
            <div *ngIf="results.people.length > 0">
              <p class="text-[10px] font-bold text-slate-400 uppercase tracking-widest mb-3 px-2">People</p>
              <div class="grid gap-2">
                <button *ngFor="let p of results.people" (click)="navigateTo('/profile/' + p.id)"
                  class="w-full flex items-center gap-3 p-2 rounded-2xl hover:bg-slate-50 dark:hover:bg-slate-800/50 transition-colors text-left group">
                  <img [src]="p.avatarUrl" class="w-10 h-10 rounded-full border-2 border-white dark:border-slate-800 shadow-sm" />
                  <div class="flex-1 min-w-0">
                    <p class="text-sm font-bold text-slate-800 dark:text-slate-200 group-hover:text-green-600 transition-colors truncate">{{ p.firstName }} {{ p.lastName }}</p>
                    <p class="text-xs text-slate-400 truncate">&#64;{{ p.userName }}</p>
                  </div>
                </button>
              </div>
            </div>

            <!-- Notes -->
            <div *ngIf="results.notes.length > 0">
              <p class="text-[10px] font-bold text-slate-400 uppercase tracking-widest mb-3 px-2">Notes</p>
              <div class="grid gap-2">
                <button *ngFor="let n of results.notes" (click)="navigateTo('/notes/' + n.id)"
                  class="w-full flex items-center gap-3 p-3 rounded-2xl hover:bg-slate-50 dark:hover:bg-slate-800/50 transition-colors text-left group">
                  <div class="w-10 h-10 bg-green-50 dark:bg-green-500/10 rounded-xl flex items-center justify-center text-green-600">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                    </svg>
                  </div>
                  <div class="flex-1 min-w-0">
                    <p class="text-sm font-bold text-slate-800 dark:text-slate-200 group-hover:text-green-600 transition-colors truncate">{{ n.title }}</p>
                    <p class="text-xs text-slate-400 truncate">{{ n.courseName }} • {{ n.creatorName }}</p>
                  </div>
                </button>
              </div>
            </div>

            <!-- Communities -->
            <div *ngIf="results.communities.length > 0">
              <p class="text-[10px] font-bold text-slate-400 uppercase tracking-widest mb-3 px-2">Communities</p>
              <div class="grid gap-2">
                <button *ngFor="let c of results.communities" (click)="navigateTo('/community/' + c.id)"
                  class="w-full flex items-center gap-3 p-3 rounded-2xl hover:bg-slate-50 dark:hover:bg-slate-800/50 transition-colors text-left group">
                  <div class="w-10 h-10 bg-blue-50 dark:bg-blue-500/10 rounded-xl flex items-center justify-center text-blue-600">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z" />
                    </svg>
                  </div>
                  <div class="flex-1 min-w-0">
                    <p class="text-sm font-bold text-slate-800 dark:text-slate-200 group-hover:text-green-600 transition-colors truncate">{{ c.name }}</p>
                    <p class="text-xs text-slate-400 truncate">{{ c.memberCount }} members • {{ c.category }}</p>
                  </div>
                </button>
              </div>
            </div>

            <div *ngIf="query && results.people.length === 0 && results.notes.length === 0 && results.communities.length === 0" class="py-12 text-center">
              <p class="text-sm font-bold text-slate-400">No results found for "{{ query }}"</p>
            </div>

          </div>
        </div>

        <!-- Footer -->
        <div class="bg-slate-50 dark:bg-slate-800/50 px-6 py-3 flex items-center justify-between">
          <div class="flex items-center gap-4">
            <div class="flex items-center gap-1.5 text-[10px] font-bold text-slate-400">
              <span class="px-1.5 py-0.5 bg-white dark:bg-slate-700 border border-slate-200 dark:border-slate-600 rounded">↵</span>
              <span>Select</span>
            </div>
            <div class="flex items-center gap-1.5 text-[10px] font-bold text-slate-400">
              <span class="px-1.5 py-0.5 bg-white dark:bg-slate-700 border border-slate-200 dark:border-slate-600 rounded">↑↓</span>
              <span>Navigate</span>
            </div>
          </div>
          <p class="text-[10px] font-bold text-slate-400 uppercase tracking-widest">Clover Command Center</p>
        </div>

      </div>
    </div>
  `
})
export class SearchOverlayComponent implements OnInit {
  isOpen = false;
  query = '';
  isSearching = false;
  results = {
    people: [] as any[],
    notes: [] as any[],
    communities: [] as any[]
  };

  private searchSubject = new Subject<string>();

  @ViewChild('searchInput') searchInput?: ElementRef;

  constructor(
    private router: Router,
    private noteService: NoteService,
    private communityService: CommunityService,
    private profileService: ProfileService,
    private feedService: FeedService
  ) {}

  ngOnInit(): void {
    this.searchSubject.pipe(
      debounceTime(300),
      distinctUntilChanged()
    ).subscribe(q => this.performSearch(q));
  }

  @HostListener('document:keydown', ['$event'])
  handleKeyboardEvent(event: KeyboardEvent): void {
    if ((event.ctrlKey || event.metaKey) && event.key === 'k') {
      event.preventDefault();
      this.open();
    } else if (event.key === 'Escape' && this.isOpen) {
      this.close();
    }
  }

  open(): void {
    this.isOpen = true;
    this.query = '';
    this.results = { people: [], notes: [], communities: [] };
    setTimeout(() => this.searchInput?.nativeElement.focus(), 100);
  }

  close(): void {
    this.isOpen = false;
  }

  onQueryChange(): void {
    if (!this.query.trim()) {
      this.results = { people: [], notes: [], communities: [] };
      this.isSearching = false;
      return;
    }
    this.isSearching = true;
    this.searchSubject.next(this.query);
  }

  performSearch(q: string): void {
    if (!q.trim()) return;

    forkJoin({
      notes: this.feedService.getTrendingFeed('Trending', 30, undefined, undefined, 1, 50).pipe(catchError(() => of({ items: [] }))),
      communities: this.communityService.getAll().pipe(catchError(() => of({ data: [] }))),
      people: this.profileService.getUniversities().pipe(catchError(() => of([])))
    }).subscribe({
      next: (res: any) => {
        const query = q.toLowerCase();
        
        
        const noteData = Array.isArray(res.notes) ? res.notes : (res.notes?.data ?? []);
        this.results.notes = noteData.filter((n: any) => n.title?.toLowerCase().includes(query)).slice(0, 5);
        
        const communityData = Array.isArray(res.communities) ? res.communities : (res.communities?.data ?? []);
        this.results.communities = communityData.filter((c: any) => c.name?.toLowerCase().includes(query)).slice(0, 5);
        
        this.isSearching = false;
      },
      error: () => { this.isSearching = false; }
    });
  }

  navigateTo(path: string): void {
    this.router.navigateByUrl(path);
    this.close();
  }
}
