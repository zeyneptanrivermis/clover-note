import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { FollowService, UserSearchResultDto } from '../../core/services/follow.service';
import { ProfileService, UserProfile } from '../../core/services/profile.service';
import { debounceTime, distinctUntilChanged, Subject } from 'rxjs';

@Component({
  selector: 'app-discovery',
  standalone: false,
  templateUrl: './discovery.component.html',
  styleUrl: './discovery.component.css'
})
export class DiscoveryComponent implements OnInit {
  searchQuery = '';
  results: UserSearchResultDto[] = [];
  isLoading = false;
  hasSearched = false;
  errorMessage = '';
  currentUser: UserProfile | null = null;

  private searchSubject = new Subject<string>();

  constructor(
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
      if (query.trim()) {
        this.search(query);
      } else {
        this.results = [];
        this.hasSearched = false;
      }
    });

    this.profileService.userProfile$.subscribe(p => {
      this.currentUser = p;
    });

    this.route.queryParams.subscribe(params => {
      if (params['q']) {
        this.searchQuery = params['q'];
        this.search(params['q']);
      }
    });
  }

  onQueryChange(): void {
    this.searchSubject.next(this.searchQuery);
  }

  search(query: string): void {
    this.isLoading = true;
    this.errorMessage = '';
    this.hasSearched = true;
    this.followService.searchUsers(query).subscribe({
      next: (res) => {
        // Filter out current user from results
        let allResults = res.data ?? [];
        if (this.currentUser) {
          allResults = allResults.filter(u => u.userName !== this.currentUser?.userName && u.id !== this.currentUser?.id);
        }
        this.results = allResults;
        this.isLoading = false;
      },
      error: () => {
        this.errorMessage = 'Search failed. Please try again.';
        this.isLoading = false;
      }
    });
  }

  goToProfile(user: UserSearchResultDto): void {
    this.router.navigate(['/profile', user.id]);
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
          if (isFollowingOrPending) {
            user.followStatus = 'None';
          } else {
            user.followStatus = res.data?.status === 1 || res.data?.status === 'Pending' ? 'Pending' : 'Following';
          }
        }
      }
    });
  }

  getAvatarUrl(user: UserSearchResultDto): string {
    if (user.avatarUrl && !user.avatarUrl.includes('clovernote.blob.core.windows.net')) {
      return user.avatarUrl;
    }
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(user.fullName)}&background=10B981&color=fff&size=64`;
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
      case 'Following':
        return 'bg-slate-100 text-slate-600 hover:bg-red-50 hover:text-red-500 border border-slate-200';
      case 'Pending':
        return 'bg-amber-50 text-amber-600 border border-amber-200 cursor-default';
      default:
        return 'bg-gradient-to-r from-green-500 to-emerald-500 text-white hover:from-green-600 hover:to-emerald-600 shadow-sm shadow-green-500/25';
    }
  }
}
