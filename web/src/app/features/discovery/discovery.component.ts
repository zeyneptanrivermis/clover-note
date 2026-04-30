import { Component, OnInit, OnDestroy } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { debounceTime, distinctUntilChanged, Subject } from 'rxjs';
import { SearchService, GlobalSearchResult, NoteSearchResultDto, CommunitySearchResultDto } from '../../core/services/search.service';
import { FollowService, UserSearchResultDto } from '../../core/services/follow.service';
import { ProfileService, UserProfile } from '../../core/services/profile.service';

type SearchTab = 'all' | 'notes' | 'people' | 'communities';

@Component({
  selector: 'app-discovery',
  standalone: false,
  templateUrl: './discovery.component.html',
  styleUrl: './discovery.component.css'
})
export class DiscoveryComponent implements OnInit, OnDestroy {
  searchQuery = '';
  activeTab: SearchTab = 'all';

  globalResult: GlobalSearchResult = { users: [], notes: [], communities: [] };
  allUsers: UserSearchResultDto[] = [];
  allNotes: NoteSearchResultDto[] = [];
  allCommunities: CommunitySearchResultDto[] = [];

  isLoadingGlobal = false;
  isLoadingTab = false;
  hasSearched = false;
  currentUser: UserProfile | null = null;

  private searchSubject = new Subject<string>();

  constructor(
    private searchService: SearchService,
    private followService: FollowService,
    private profileService: ProfileService,
    private route: ActivatedRoute,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.searchSubject.pipe(
      debounceTime(400),
      distinctUntilChanged()
    ).subscribe(query => {
      if (query.trim().length >= 2) {
        this.runSearch(query.trim());
      } else {
        this.resetResults();
      }
    });

    this.profileService.userProfile$.subscribe(p => { this.currentUser = p; });

    this.route.queryParams.subscribe(params => {
      if (params['q']) {
        this.searchQuery = params['q'];
        this.runSearch(params['q']);
      }
    });
  }

  ngOnDestroy(): void {
    this.searchSubject.complete();
  }

  onQueryChange(): void {
    this.searchSubject.next(this.searchQuery);
  }

  selectTab(tab: SearchTab): void {
    this.activeTab = tab;
    if (!this.searchQuery.trim()) return;

    if (tab === 'people' && this.allUsers.length === 0) this.loadMoreUsers();
    else if (tab === 'notes' && this.allNotes.length === 0) this.loadMoreNotes();
    else if (tab === 'communities' && this.allCommunities.length === 0) this.loadMoreCommunities();
  }

  private runSearch(query: string): void {
    this.hasSearched = true;
    this.isLoadingGlobal = true;
    this.resetResults();
    this.router.navigate([], { queryParams: { q: query }, replaceUrl: true });

    let pending = 3;
    const done = () => { if (--pending === 0) this.isLoadingGlobal = false; };

    this.searchService.searchUsers(query, 1, 5).subscribe({
      next: (users) => { this.globalResult.users = users; done(); },
      error: () => done()
    });
    this.searchService.searchNotes(query, 1, 5).subscribe({
      next: (notes) => { this.globalResult.notes = notes; done(); },
      error: () => done()
    });
    this.searchService.searchCommunities(query, 1, 5).subscribe({
      next: (communities) => { this.globalResult.communities = communities; done(); },
      error: () => done()
    });
  }

  private resetResults(): void {
    this.globalResult = { users: [], notes: [], communities: [] };
    this.allUsers = [];
    this.allNotes = [];
    this.allCommunities = [];
    this.activeTab = 'all';
  }

  loadMoreUsers(): void {
    if (!this.searchQuery.trim()) return;
    this.isLoadingTab = true;
    this.searchService.searchUsers(this.searchQuery.trim()).subscribe({
      next: (users) => { this.allUsers = users; this.isLoadingTab = false; },
      error: () => { this.isLoadingTab = false; }
    });
  }

  loadMoreNotes(): void {
    if (!this.searchQuery.trim()) return;
    this.isLoadingTab = true;
    this.searchService.searchNotes(this.searchQuery.trim()).subscribe({
      next: (notes) => { this.allNotes = notes; this.isLoadingTab = false; },
      error: () => { this.isLoadingTab = false; }
    });
  }

  loadMoreCommunities(): void {
    if (!this.searchQuery.trim()) return;
    this.isLoadingTab = true;
    this.searchService.searchCommunities(this.searchQuery.trim()).subscribe({
      next: (communities) => { this.allCommunities = communities; this.isLoadingTab = false; },
      error: () => { this.isLoadingTab = false; }
    });
  }

  get displayUsers(): UserSearchResultDto[] {
    return this.activeTab === 'all' ? this.globalResult.users : this.allUsers;
  }

  get displayNotes(): NoteSearchResultDto[] {
    return this.activeTab === 'all' ? this.globalResult.notes : this.allNotes;
  }

  get displayCommunities(): CommunitySearchResultDto[] {
    return this.activeTab === 'all' ? this.globalResult.communities : this.allCommunities;
  }

  goToProfile(user: UserSearchResultDto): void {
    this.router.navigate(['/profile', user.id]);
  }

  goToNote(note: NoteSearchResultDto): void {
    this.router.navigate(['/notes', note.id]);
  }

  goToCommunity(community: CommunitySearchResultDto): void {
    this.router.navigate(['/community', community.id]);
  }

  toggleFollow(event: Event, user: UserSearchResultDto): void {
    event.stopPropagation();
    const isFollowingOrPending = user.followStatus === 'Following' || user.followStatus === 'Pending';
    const action$ = isFollowingOrPending
      ? this.followService.unfollow(user.id)
      : this.followService.follow(user.id);

    action$.subscribe({
      next: (res) => {
        if (res.succeeded !== false) {
          user.followStatus = isFollowingOrPending ? 'None'
            : (res.data?.status === 1 || res.data?.status === 'Pending' ? 'Pending' : 'Following');
        }
      }
    });
  }

  getAvatarUrl(name?: string, avatarUrl?: string): string {
    if (avatarUrl && !avatarUrl.includes('clovernote.blob.core.windows.net')) return avatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(name || 'U')}&background=10B981&color=fff&size=64`;
  }

  getFollowLabel(user: UserSearchResultDto): string {
    switch (user.followStatus) {
      case 'Following': return 'Unfollow';
      case 'Pending': return 'Requested';
      default: return 'Follow';
    }
  }

  getFollowClasses(user: UserSearchResultDto): string {
    switch (user.followStatus) {
      case 'Following': return 'bg-slate-100 text-slate-600 hover:bg-red-50 hover:text-red-500 border border-slate-200';
      case 'Pending': return 'bg-amber-50 text-amber-600 border border-amber-200 cursor-default';
      default: return 'bg-green-500 text-white hover:bg-green-600 shadow-sm';
    }
  }

  getFileTypeLabel(fileType: string): string {
    if (!fileType) return 'FILE';
    if (fileType.includes('pdf')) return 'PDF';
    if (fileType.startsWith('image/')) return fileType.split('/')[1].toUpperCase();
    return fileType.split('/')[1]?.toUpperCase() || 'FILE';
  }

  get totalResults(): number {
    return this.globalResult.users.length + this.globalResult.notes.length + this.globalResult.communities.length;
  }
}
