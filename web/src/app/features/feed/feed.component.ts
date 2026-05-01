import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { FeedService, FeedNoteItem, FeedSortBy } from '../../core/services/feed.service';
import { NoteService } from '../../core/services/note.service';
import { PostService, PostDto, PostType } from '../../core/services/post.service';
import { AuthService } from '../auth/auth.service';

type FeedTab = 'following' | 'trending' | 'for-you' | 'posts';

@Component({
  selector: 'app-feed',
  standalone: false,
  templateUrl: './feed.component.html',
  styleUrl: './feed.component.css'
})
export class FeedComponent implements OnInit {
  activeTab: FeedTab = 'following';

  followingNotes: FeedNoteItem[] = [];
  followingCursor: string | null = null;
  followingHasMore = false;
  followingLoading = false;
  followingLoadingMore = false;

  trendingNotes: FeedNoteItem[] = [];
  trendingSortBy: FeedSortBy = 'Trending';
  trendingWithinDays: number | null = 7;
  trendingPage = 1;
  trendingHasMore = false;
  trendingLoading = false;
  trendingLoadingMore = false;

  forYouNotes: FeedNoteItem[] = [];
  forYouPage = 1;
  forYouHasMore = false;
  forYouLoading = false;
  forYouLoadingMore = false;

  readonly sortOptions: { label: string; value: FeedSortBy }[] = [
    { label: 'Trending', value: 'Trending' },
    { label: 'Most Liked', value: 'MostLiked' },
    { label: 'Most Viewed', value: 'MostViewed' },
  ];

  readonly timeOptions: { label: string; value: number | null }[] = [
    { label: '7 days', value: 7 },
    { label: '30 days', value: 30 },
    { label: '3 months', value: 90 },
    { label: 'All time', value: null },
  ];

  // My Posts tab
  myPosts: PostDto[] = [];
  myPostsLoading = false;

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
  linkedNoteId: string | null = null;
  linkedNoteTitle: string | null = null;
  noteSearchQuery = '';
  noteSearchResults: any[] = [];
  isSearchingNotes = false;

  constructor(
    private feedService: FeedService,
    private noteService: NoteService,
    private postService: PostService,
    private authService: AuthService,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.loadFollowingFeed();
  }

  selectTab(tab: string): void {
    if (this.activeTab === tab) return;
    this.activeTab = tab as FeedTab;
    if (tab === 'trending' && this.trendingNotes.length === 0) this.loadTrendingFeed();
    if (tab === 'for-you' && this.forYouNotes.length === 0) this.loadForYouFeed();
    if (tab === 'posts' && this.myPosts.length === 0) this.loadMyPosts();
  }

  loadMyPosts(): void {
    const userId = this.authService.getUserId();
    if (!userId) return;
    this.myPostsLoading = true;
    this.postService.getUserPosts(userId).subscribe({
      next: (posts) => { this.myPosts = posts; this.myPostsLoading = false; },
      error: () => { this.myPostsLoading = false; }
    });
  }

  getPostAuthorAvatar(post: PostDto): string {
    if (post.authorAvatarUrl) return post.authorAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(post.authorName || 'U')}&background=10B981&color=fff&size=40`;
  }

  togglePostLike(event: Event, post: PostDto): void {
    event.stopPropagation();
    this.postService.toggleLike(post.id).subscribe({
      next: () => {
        post.isLikedByMe = !post.isLikedByMe;
        post.likeCount += post.isLikedByMe ? 1 : -1;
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
      this.followingCursor = null;
    }

    const cursor = loadMore ? (this.followingCursor ?? undefined) : undefined;
    this.feedService.getFollowingFeed(cursor).subscribe({
      next: (res) => {
        this.followingNotes = loadMore ? [...this.followingNotes, ...res.items] : res.items;
        this.followingCursor = res.nextCursor;
        this.followingHasMore = res.hasMore;
        this.followingLoading = false;
        this.followingLoadingMore = false;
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
      this.trendingLoading = true;
    }

    this.feedService.getTrendingFeed(this.trendingSortBy, this.trendingWithinDays, undefined, undefined, this.trendingPage).subscribe({
      next: (res) => {
        this.trendingNotes = loadMore ? [...this.trendingNotes, ...res.items] : res.items;
        this.trendingHasMore = res.hasMore;
        this.trendingLoading = false;
        this.trendingLoadingMore = false;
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
      this.forYouLoading = true;
    }

    this.feedService.getForYouFeed(this.forYouPage).subscribe({
      next: (res) => {
        this.forYouNotes = loadMore ? [...this.forYouNotes, ...res.items] : res.items;
        this.forYouHasMore = res.hasMore;
        this.forYouLoading = false;
        this.forYouLoadingMore = false;
      },
      error: () => {
        this.forYouLoading = false;
        this.forYouLoadingMore = false;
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
    if (this.activeTab === 'following') return this.followingNotes;
    if (this.activeTab === 'trending') return this.trendingNotes;
    return this.forYouNotes;
  }

  get isLoading(): boolean {
    if (this.activeTab === 'following') return this.followingLoading;
    if (this.activeTab === 'trending') return this.trendingLoading;
    return this.forYouLoading;
  }

  get isLoadingMore(): boolean {
    if (this.activeTab === 'following') return this.followingLoadingMore;
    if (this.activeTab === 'trending') return this.trendingLoadingMore;
    return this.forYouLoadingMore;
  }

  get hasMore(): boolean {
    if (this.activeTab === 'following') return this.followingHasMore;
    if (this.activeTab === 'trending') return this.trendingHasMore;
    return this.forYouHasMore;
  }

  loadMore(): void {
    if (this.activeTab === 'following') this.loadFollowingFeed(true);
    else if (this.activeTab === 'trending') this.loadTrendingFeed(true);
    else this.loadForYouFeed(true);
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
    this.linkedNoteTitle = null;
    this.noteSearchQuery = '';
    this.noteSearchResults = [];
  }

  searchNotes(): void {
    if (!this.noteSearchQuery.trim()) { this.noteSearchResults = []; return; }
    this.isSearchingNotes = true;
    this.noteService.getMyNotes().subscribe({
      next: (res: any) => {
        const all: any[] = Array.isArray(res) ? res : (res?.data ?? []);
        const q = this.noteSearchQuery.toLowerCase();
        this.noteSearchResults = all.filter((n: any) => n.title?.toLowerCase().includes(q)).slice(0, 8);
        this.isSearchingNotes = false;
      },
      error: () => { this.isSearchingNotes = false; }
    });
  }

  attachNote(note: any): void {
    this.linkedNoteId = note.id;
    this.linkedNoteTitle = note.title;
    this.noteSearchResults = [];
    this.noteSearchQuery = '';
  }

  detachNote(): void {
    this.linkedNoteId = null;
    this.linkedNoteTitle = null;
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

  submitPost(): void {
    this.postComposeError = '';
    if (!this.newPostTitle.trim() || this.isCreatingPost) return;
    if (this.newPostType === 1 && !this.newPostContent.trim()) {
      this.postComposeError = 'Post content is required.';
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
      next: () => {
        this.isCreatingPost = false;
        this.showPostCompose = false;
      },
      error: (err) => {
        this.isCreatingPost = false;
        this.postComposeError = err?.error?.message || 'Failed to create post. Please try again.';
      }
    });
  }
}
