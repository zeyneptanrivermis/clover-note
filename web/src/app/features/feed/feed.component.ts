import { Component, OnInit, OnDestroy, HostListener } from '@angular/core';
import { Subject } from 'rxjs';
import { takeUntil } from 'rxjs/operators';
import { ActivatedRoute, Router } from '@angular/router';
import { FeedService, FeedNoteItem, FeedPostItem, FeedSortBy } from '../../core/services/feed.service';
import { NoteService, NoteListItem } from '../../core/services/note.service';
import { PostService, PostDto, PostType } from '../../core/services/post.service';
import { ProfileService } from '../../core/services/profile.service';
import { AuthService } from '../auth/auth.service';
import { ToastService } from '../../core/services/toast.service';

type FeedTab = 'for-you' | 'following' | 'community' | 'trending';

@Component({
  selector: 'app-feed',
  standalone: false,
  templateUrl: './feed.component.html',
  styleUrl: './feed.component.css'
})
export class FeedComponent implements OnInit, OnDestroy {
  private destroy$ = new Subject<void>();
  activeTab: FeedTab = 'for-you';

  forYouNotes: FeedNoteItem[] = [];
  forYouPosts: FeedPostItem[] = [];
  forYouPage = 1;
  forYouHasMore = false;
  forYouLoading = false;
  forYouLoadingMore = false;

  followingNotes: FeedNoteItem[] = [];
  followingPosts: FeedPostItem[] = [];
  followingCursor: string | null = null;
  followingHasMore = false;
  followingLoading = false;
  followingLoadingMore = false;

  communityNotes: FeedNoteItem[] = [];
  communityPosts: FeedPostItem[] = [];
  communityPage = 1;
  communityHasMore = false;
  communityLoading = false;
  communityLoadingMore = false;

  trendingNotes: FeedNoteItem[] = [];
  trendingPosts: FeedPostItem[] = [];
  trendingSortBy: FeedSortBy = 'Trending';
  trendingWithinDays: number | null = null;
  trendingPage = 1;
  trendingHasMore = false;
  trendingLoading = false;
  trendingLoadingMore = false;

  readonly sortOptions: { label: string; labelKey: string; value: FeedSortBy }[] = [
    { label: 'Trending', labelKey: 'FEED.SORT.TRENDING', value: 'Trending' },
    { label: 'Most Liked', labelKey: 'FEED.SORT.MOST_LIKED', value: 'MostLiked' },
    { label: 'Most Viewed', labelKey: 'FEED.SORT.MOST_VIEWED', value: 'MostViewed' },
  ];

  readonly timeOptions: { label: string; labelKey: string; value: number | null }[] = [
    { label: '7 days', labelKey: 'FEED.TIME.SEVEN_DAYS', value: 7 },
    { label: '30 days', labelKey: 'FEED.TIME.THIRTY_DAYS', value: 30 },
    { label: '3 months', labelKey: 'FEED.TIME.THREE_MONTHS', value: 90 },
    { label: 'All time', labelKey: 'FEED.TIME.ALL_TIME', value: null },
  ];

  // Post actions
  likingPostId: string | null = null;
  myVotedOptions: { [postId: string]: string[] } = {};
  votingPostId: string | null = null;


  // Inline comments

  // Post compose
  showPostCompose = false;
  newPostTitle = '';
  newPostContent = '';
  newPostType: PostType = 1;
  newPollQuestion = '';
  newPollOptions: string[] = ['', ''];
  newPollMultiple = false;
  isCreatingPost = false;
  postComposeError = '';
  
  // Note Attachment
  linkedNoteId: string | null = null;
  selectedNote: NoteListItem | null = null;
  showNotePicker = false;
  myNotes: NoteListItem[] = [];
  isLoadingNotesList = false;

  constructor(
    private feedService: FeedService,
    private noteService: NoteService,
    private postService: PostService,
    private profileService: ProfileService,
    private authService: AuthService,
    private toastService: ToastService,
    public router: Router,
    private route: ActivatedRoute
  ) {}

  activeFeedItems: Array<{ kind: 'note'; data: FeedNoteItem } | { kind: 'post'; data: FeedPostItem }> = [];

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
  }

  ngOnInit(): void {
    this.route.queryParams.pipe(takeUntil(this.destroy$)).subscribe(params => {
      const tab = (params['tab'] as FeedTab) || 'for-you';
      if (tab !== this.activeTab || this.isTabEmpty(tab)) {
        this.activeTab = tab;
        this.loadTabFeed(tab);
      } else {
        this.updateActiveFeedItems();
      }

      if (params['action'] === 'post') {
        setTimeout(() => this.openPostCompose(), 100);
      }
    });
  }

  private isTabEmpty(tab: FeedTab): boolean {
    if (tab === 'for-you') return this.forYouNotes.length === 0 && this.forYouPosts.length === 0;
    if (tab === 'following') return this.followingNotes.length === 0 && this.followingPosts.length === 0;
    if (tab === 'community') return this.communityNotes.length === 0 && this.communityPosts.length === 0;
    if (tab === 'trending') return this.trendingNotes.length === 0 && this.trendingPosts.length === 0;
    return true;
  }

  private loadTabFeed(tab: FeedTab): void {
    if (tab === 'for-you') {
      if (this.isTabEmpty('for-you')) this.loadForYouFeed();
      else this.updateActiveFeedItems();
    } else if (tab === 'following') {
      if (this.isTabEmpty('following')) this.loadFollowingFeed();
      else this.updateActiveFeedItems();
    } else if (tab === 'community') {
      if (this.isTabEmpty('community')) this.loadCommunityFeed();
      else this.updateActiveFeedItems();
    } else if (tab === 'trending') {
      if (this.isTabEmpty('trending')) this.loadTrendingFeed();
      else this.updateActiveFeedItems();
    }
  }

  selectTab(tab: string): void {
    if (this.activeTab === tab) return;
    this.activeTab = tab as FeedTab;
    
    // Update URL without page reload
    this.router.navigate([], {
      relativeTo: this.route,
      queryParams: { tab: tab },
      queryParamsHandling: 'merge'
    });
  }

  trackByItem(index: number, item: { kind: 'note' | 'post'; data: FeedNoteItem | FeedPostItem }): string {
    return item.kind + '_' + item.data.id;
  }

  getPostAuthorAvatar(post: PostDto | FeedPostItem): string {
    if (post.authorAvatarUrl) return post.authorAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(post.authorName || 'U')}&background=10B981&color=fff&size=40`;
  }

  toggleFeedPostLike(event: Event, post: FeedPostItem): void {
    event.stopPropagation();
    const prev = post.isLikedByMe;
    post.isLikedByMe = !prev;
    post.likeCount += prev ? -1 : 1;
    this.postService.toggleLike(post.id).subscribe({
      error: () => {
        post.isLikedByMe = prev;
        post.likeCount += prev ? 1 : -1;
      }
    });
  }

  voteOnPoll(event: Event, post: PostDto, optionId: string): void {
    event.stopPropagation();
    if (this.myVotedOptions[post.id]?.length || this.votingPostId === post.id) return;
    this.votingPostId = post.id;
    this.postService.vote(post.id, { optionIds: [optionId] }).subscribe({
      next: poll => {
        post.poll = poll;
        this.myVotedOptions[post.id] = [optionId];
        this.votingPostId = null;
      },
      error: () => { this.votingPostId = null; }
    });
  }

  getPollPct(post: PostDto, voteCount: number): number {
    const total = post.poll?.options.reduce((s, o) => s + o.voteCount, 0) ?? 0;
    return total === 0 ? 0 : Math.round((voteCount / total) * 100);
  }

  togglePostLike(event: Event, post: PostDto): void {
    event.stopPropagation();
    const prev = post.isLikedByMe;
    post.isLikedByMe = !prev;
    post.likeCount += prev ? -1 : 1;
    this.likingPostId = post.id;
    setTimeout(() => { if (this.likingPostId === post.id) this.likingPostId = null; }, 400);
    this.postService.toggleLike(post.id).subscribe({
      error: () => {
        post.isLikedByMe = prev;
        post.likeCount += prev ? 1 : -1;
      }
    });
  }

  loadFollowingFeed(loadMore = false): void {
    if (loadMore) {
      if (this.followingLoadingMore || !this.followingHasMore) return;
      this.followingLoadingMore = true;
    } else {
      this.followingLoading = true;
      this.followingNotes = [];
      this.followingPosts = [];
      this.followingCursor = null;
    }

    const cursor = loadMore ? (this.followingCursor ?? undefined) : undefined;
    this.feedService.getFollowingFeed(cursor).subscribe({
      next: (res) => {
        this.followingNotes = loadMore ? [...this.followingNotes, ...res.items] : res.items;
        this.followingPosts = loadMore ? [...this.followingPosts, ...(res.posts ?? [])] : (res.posts ?? []);
        this.followingCursor = res.nextCursor;
        this.followingHasMore = res.hasMore;
        this.followingLoading = false;
        this.followingLoadingMore = false;
        this.updateActiveFeedItems();
      },
      error: () => {
        this.followingLoading = false;
        this.followingLoadingMore = false;
      }
    });
  }

  loadTrendingFeed(loadMore = false): void {
    if (loadMore) {
      if (this.trendingLoadingMore || !this.trendingHasMore) return;
      this.trendingPage++;
      this.trendingLoadingMore = true;
    } else {
      this.trendingPage = 1;
      this.trendingNotes = [];
      this.trendingPosts = [];
      this.trendingLoading = true;
    }

    this.feedService.getTrendingFeed(this.trendingSortBy, this.trendingWithinDays, undefined, undefined, this.trendingPage).subscribe({
      next: (res) => {
        this.trendingNotes = loadMore ? [...this.trendingNotes, ...res.items] : res.items;
        this.trendingPosts = loadMore ? [...this.trendingPosts, ...(res.posts ?? [])] : (res.posts ?? []);
        this.trendingHasMore = res.hasMore;
        this.trendingLoading = false;
        this.trendingLoadingMore = false;
        this.updateActiveFeedItems();
      },
      error: () => {
        this.trendingLoading = false;
        this.trendingLoadingMore = false;
      }
    });
  }

  loadForYouFeed(loadMore = false): void {
    if (loadMore) {
      if (this.forYouLoadingMore || !this.forYouHasMore) return;
      this.forYouPage++;
      this.forYouLoadingMore = true;
    } else {
      this.forYouPage = 1;
      this.forYouNotes = [];
      this.forYouPosts = [];
      this.forYouLoading = true;
    }

    this.feedService.getForYouFeed(this.forYouPage).subscribe({
      next: (res) => {
        this.forYouNotes = loadMore ? [...this.forYouNotes, ...res.items] : res.items;
        this.forYouPosts = loadMore ? [...this.forYouPosts, ...(res.posts ?? [])] : (res.posts ?? []);
        this.forYouHasMore = res.hasMore;
        this.forYouLoading = false;
        this.forYouLoadingMore = false;
        this.updateActiveFeedItems();
      },
      error: () => {
        this.forYouLoading = false;
        this.forYouLoadingMore = false;
      }
    });
  }

  loadCommunityFeed(loadMore = false): void {
    if (loadMore) {
      if (this.communityLoadingMore || !this.communityHasMore) return;
      this.communityPage++;
      this.communityLoadingMore = true;
    } else {
      this.communityPage = 1;
      this.communityNotes = [];
      this.communityPosts = [];
      this.communityLoading = true;
    }

    this.feedService.getCommunityFeed(this.communityPage).subscribe({
      next: (res) => {
        this.communityNotes = loadMore ? [...this.communityNotes, ...res.items] : res.items;
        this.communityPosts = loadMore ? [...this.communityPosts, ...(res.posts ?? [])] : (res.posts ?? []);
        this.communityHasMore = res.hasMore;
        this.communityLoading = false;
        this.communityLoadingMore = false;
        this.updateActiveFeedItems();
      },
      error: () => {
        this.communityLoading = false;
        this.communityLoadingMore = false;
      }
    });
  }

  onSortChange(sortBy: FeedSortBy): void {
    this.trendingSortBy = sortBy;
    this.loadTrendingFeed();
  }

  onTimeChange(withinDays: number | null): void {
    this.trendingWithinDays = withinDays;
    this.loadTrendingFeed();
  }

  openNote(note: FeedNoteItem): void {
    this.router.navigate(['/notes', note.id]);
  }

  /** Type-cast helpers for template discriminated union */
  asNote(data: FeedNoteItem | FeedPostItem): FeedNoteItem { return data as FeedNoteItem; }
  asPost(data: FeedNoteItem | FeedPostItem): FeedPostItem { return data as FeedPostItem; }

  toggleLike(event: Event, note: FeedNoteItem): void {
    event.stopPropagation();
    this.noteService.toggleLike(note.id).subscribe({
      next: () => {
        note.isLikedByMe = !note.isLikedByMe;
        note.likeCount += note.isLikedByMe ? 1 : -1;
      }
    });
  }

  getCreatorAvatar(note: FeedNoteItem): string {
    if (note.creatorAvatarUrl) return note.creatorAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(note.creatorName || 'U')}&background=10B981&color=fff&size=40`;
  }

  formatDate(dateStr: string): string {
    const d = new Date(dateStr);
    const diff = Math.floor((Date.now() - d.getTime()) / 1000);
    if (diff < 60) return 'just now';
    if (diff < 3600) return `${Math.floor(diff / 60)}m ago`;
    if (diff < 86400) return `${Math.floor(diff / 3600)}h ago`;
    if (diff < 604800) return `${Math.floor(diff / 86400)}d ago`;
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
  }

  getFileTypeLabel(note: FeedNoteItem): string {
    const type = note.fileType || '';
    if (type.includes('pdf')) return 'PDF';
    if (type.startsWith('image/')) return type.split('/')[1].toUpperCase();
    return type.split('/')[1]?.toUpperCase() || 'FILE';
  }

  get activeNotes(): FeedNoteItem[] {
    if (this.activeTab === 'for-you') return this.forYouNotes;
    if (this.activeTab === 'following') return this.followingNotes;
    if (this.activeTab === 'community') return this.communityNotes;
    if (this.activeTab === 'trending') return this.trendingNotes;
    return [];
  }

  get activePosts(): FeedPostItem[] {
    if (this.activeTab === 'for-you') return this.forYouPosts;
    if (this.activeTab === 'following') return this.followingPosts;
    if (this.activeTab === 'community') return this.communityPosts;
    if (this.activeTab === 'trending') return this.trendingPosts;
    return [];
  }

  /** Updates activeFeedItems by merging notes and posts sorted by createdAt DESC. */
  updateActiveFeedItems(): void {
    const notes = this.activeNotes.map(n => ({ kind: 'note' as const, data: n, ts: new Date(n.createdAt).getTime() }));
    const posts = this.activePosts.map(p => ({ kind: 'post' as const, data: p, ts: new Date(p.createdAt).getTime() }));
    this.activeFeedItems = [...notes, ...posts]
      .sort((a, b) => b.ts - a.ts)
      .map(({ kind, data }) => ({ kind, data } as { kind: 'note'; data: FeedNoteItem } | { kind: 'post'; data: FeedPostItem }));
  }

  get isLoading(): boolean {
    if (this.activeTab === 'for-you') return this.forYouLoading;
    if (this.activeTab === 'following') return this.followingLoading;
    if (this.activeTab === 'community') return this.communityLoading;
    if (this.activeTab === 'trending') return this.trendingLoading;
    return false;
  }

  get isLoadingMore(): boolean {
    if (this.activeTab === 'for-you') return this.forYouLoadingMore;
    if (this.activeTab === 'following') return this.followingLoadingMore;
    if (this.activeTab === 'community') return this.communityLoadingMore;
    if (this.activeTab === 'trending') return this.trendingLoadingMore;
    return false;
  }

  get hasMore(): boolean {
    if (this.activeTab === 'for-you') return this.forYouHasMore;
    if (this.activeTab === 'following') return this.followingHasMore;
    if (this.activeTab === 'community') return this.communityHasMore;
    if (this.activeTab === 'trending') return this.trendingHasMore;
    return false;
  }

  loadMore(): void {
    if (this.activeTab === 'for-you') this.loadForYouFeed(true);
    else if (this.activeTab === 'following') this.loadFollowingFeed(true);
    else if (this.activeTab === 'community') this.loadCommunityFeed(true);
    else if (this.activeTab === 'trending') this.loadTrendingFeed(true);
  }

  openPostCompose(): void {
    this.showPostCompose = true;
    this.newPostTitle = '';
    this.newPostContent = '';
    this.newPostType = 1;
    this.newPollQuestion = '';
    this.newPollOptions = ['', ''];
    this.newPollMultiple = false;
    this.postComposeError = '';
    this.linkedNoteId = null;
  }

  toggleNotePicker(): void {
    this.showNotePicker = !this.showNotePicker;
    if (this.showNotePicker && this.myNotes.length === 0) {
      this.loadMyNotesForAttachment();
    }
  }

  loadMyNotesForAttachment(): void {
    this.isLoadingNotesList = true;
    this.noteService.getMyNotes().subscribe({
      next: (res) => {
        this.myNotes = res.data || [];
        this.isLoadingNotesList = false;
      },
      error: () => { this.isLoadingNotesList = false; }
    });
  }

  attachNote(note: NoteListItem): void {
    this.selectedNote = note;
    this.linkedNoteId = note.id;
    this.showNotePicker = false;
  }

  removeAttachedNote(): void {
    this.selectedNote = null;
    this.linkedNoteId = null;
  }

  closePostCompose(): void {
    this.showPostCompose = false;
  }

  addPollOption(): void {
    if (this.newPollOptions.length < 6) this.newPollOptions.push('');
  }

  removePollOption(i: number): void {
    if (this.newPollOptions.length > 2) this.newPollOptions.splice(i, 1);
  }

  getCurrentUserId(): string | null {
    return this.authService.getUserId();
  }

  submitPost(): void {
    this.postComposeError = '';
    if (!this.newPostTitle.trim() || this.isCreatingPost) return;
    
    // Relaxed validation: allow text post without content if note is attached
    if (this.newPostType === 1 && !this.newPostContent.trim() && !this.selectedNote) {
      this.postComposeError = 'Post content or an attached note is required.';
      return;
    }
    if (this.newPostType === 2) {
      if (!this.newPollQuestion.trim()) {
        this.postComposeError = 'Poll question is required.';
        return;
      }
      if (this.newPollOptions.filter(o => o.trim()).length < 2) {
        this.postComposeError = 'At least 2 poll options are required.';
        return;
      }
    }

    this.isCreatingPost = true;
    this.postService.create({
      title: this.newPostTitle.trim(),
      content: this.newPostType === 1 ? this.newPostContent.trim() : undefined,
      postType: this.newPostType,
      linkedNoteId: this.linkedNoteId ?? undefined,
      poll: this.newPostType === 2 ? {
        question: this.newPollQuestion.trim(),
        isMultipleChoice: this.newPollMultiple,
        options: this.newPollOptions.filter(o => o.trim())
      } : undefined
    }).subscribe({
      next: (createdPost) => {
        this.isCreatingPost = false;
        this.showPostCompose = false;
        
        // Reset form
        this.newPostTitle = '';
        this.newPostContent = '';
        this.newPollQuestion = '';
        this.newPollOptions = ['', ''];
        this.selectedNote = null;
        this.linkedNoteId = null;

        this.toastService.success('Post shared successfully!');
        this.loadTabFeed(this.activeTab);
      },
      error: (err) => {
        this.isCreatingPost = false;
        this.postComposeError = err?.error?.message || 'Failed to create post. Please try again.';
      }
    });
  }
}
