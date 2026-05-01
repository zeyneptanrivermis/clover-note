import { Component, OnInit, OnDestroy, HostListener } from '@angular/core';
import { Subject } from 'rxjs';
import { takeUntil } from 'rxjs/operators';
import { ActivatedRoute, Router } from '@angular/router';
import { FeedService, FeedNoteItem, FeedSortBy } from '../../core/services/feed.service';
import { NoteService, NoteListItem } from '../../core/services/note.service';
import { PostService, PostDto, PostType, PostCommentDto } from '../../core/services/post.service';
import { ProfileService } from '../../core/services/profile.service';
import { AuthService } from '../auth/auth.service';
import { ToastService } from '../../core/services/toast.service';

type FeedTab = 'following' | 'trending' | 'for-you' | 'posts';

@Component({
  selector: 'app-feed',
  standalone: false,
  templateUrl: './feed.component.html',
  styleUrl: './feed.component.css'
})
export class FeedComponent implements OnInit, OnDestroy {
  private destroy$ = new Subject<void>();
  activeTab: FeedTab = 'following';

  followingNotes: FeedNoteItem[] = [];
  followingCursor: string | null = null;
  followingHasMore = false;
  followingLoading = false;
  followingLoadingMore = false;

  trendingNotes: FeedNoteItem[] = [];
  trendingSortBy: FeedSortBy = 'Trending';
  trendingWithinDays: number | null = null;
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

  // Post actions
  likingPostId: string | null = null;
  myVotedOptions: { [postId: string]: string[] } = {};
  votingPostId: string | null = null;
  activePostMenu: string | null = null;
  editingPost: PostDto | null = null;
  editTitle = '';
  editContent = '';
  isSavingEdit = false;
  editError = '';

  // Inline comments
  expandedPostId: string | null = null;
  postComments: { [postId: string]: PostCommentDto[] } = {};
  commentsLoading: { [postId: string]: boolean } = {};
  newCommentText: { [postId: string]: string } = {};
  submittingComment: { [postId: string]: boolean } = {};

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
    private router: Router,
    private route: ActivatedRoute
  ) {}

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
  }

  ngOnInit(): void {
    this.route.queryParams.pipe(takeUntil(this.destroy$)).subscribe(params => {
      if (params['tab']) {
        this.activeTab = params['tab'] as FeedTab;
        if (this.activeTab === 'trending' && this.trendingNotes.length === 0) this.loadTrendingFeed();
        if (this.activeTab === 'for-you' && this.forYouNotes.length === 0) this.loadForYouFeed();
        if (this.activeTab === 'posts' && this.myPosts.length === 0) this.loadMyPosts();
      } else {
        this.loadFollowingFeed();
      }

      // Ensure posts are loaded if we start on the posts tab
      if (this.activeTab === 'posts' && this.myPosts.length === 0) {
        this.loadMyPosts();
      }

      if (params['action'] === 'post') {
        this.activeTab = 'posts';
        setTimeout(() => this.openPostCompose(), 100);
      }
    });
  }

  selectTab(tab: string): void {
    if (this.activeTab === tab) return;
    this.activeTab = tab as FeedTab;
    
    // Update URL without reloading
    this.router.navigate([], {
      relativeTo: this.route,
      queryParams: { tab: tab },
      queryParamsHandling: 'merge'
    });

    if (tab === 'trending' && this.trendingNotes.length === 0) this.loadTrendingFeed();
    if (tab === 'for-you' && this.forYouNotes.length === 0) this.loadForYouFeed();
    if (tab === 'posts' && this.myPosts.length === 0) this.loadMyPosts();
  }

  loadMyPosts(): void {
    this.myPostsLoading = true;
    
    // Önce profil bilgilerini çekip gerçek Profile ID'yi alıyoruz
    this.profileService.getMyProfile().subscribe({
      next: (res) => {
        const profileId = res.data.id;
        if (!profileId) {
          this.myPostsLoading = false;
          return;
        }
        
        this.postService.getUserPosts(profileId).subscribe({
          next: (posts) => {
            this.myPosts = posts;
            this.myPostsLoading = false;
          },
          error: () => { this.myPostsLoading = false; }
        });
      },
      error: () => { this.myPostsLoading = false; }
    });
  }

  getPostAuthorAvatar(post: PostDto): string {
    if (post.authorAvatarUrl) return post.authorAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(post.authorName || 'U')}&background=10B981&color=fff&size=40`;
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

  get activeNotes(): any[] {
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

  @HostListener('document:click')
  onDocumentClick(): void {
    this.activePostMenu = null;
  }

  togglePostMenu(event: Event, postId: string): void {
    event.stopPropagation();
    this.activePostMenu = this.activePostMenu === postId ? null : postId;
  }

  openEditPost(event: Event, post: PostDto): void {
    event.stopPropagation();
    this.activePostMenu = null;
    this.editingPost = post;
    this.editTitle = post.title;
    this.editContent = post.content || '';
    this.editError = '';
  }

  closeEditPost(): void {
    this.editingPost = null;
  }

  saveEditPost(): void {
    if (!this.editingPost || !this.editTitle.trim() || this.isSavingEdit) return;
    this.isSavingEdit = true;
    this.editError = '';
    this.postService.update(this.editingPost.id, { title: this.editTitle.trim(), content: this.editContent.trim() || undefined }).subscribe({
      next: (updated) => {
        const idx = this.myPosts.findIndex(p => p.id === updated.id);
        if (idx !== -1) { this.myPosts[idx] = { ...this.myPosts[idx], ...updated }; }
        this.isSavingEdit = false;
        this.editingPost = null;
      },
      error: (err) => {
        this.isSavingEdit = false;
        this.editError = err?.error?.message || 'Failed to save changes.';
      }
    });
  }

  deletePost(event: Event, post: PostDto): void {
    event.stopPropagation();
    this.activePostMenu = null;
    if (!confirm('Delete this post?')) return;
    this.postService.delete(post.id).subscribe({
      next: () => { this.myPosts = this.myPosts.filter(p => p.id !== post.id); }
    });
  }

  toggleComments(event: Event, post: PostDto): void {
    event.stopPropagation();
    if (this.expandedPostId === post.id) {
      this.expandedPostId = null;
      return;
    }
    this.expandedPostId = post.id;
    if (!this.postComments[post.id]) {
      this.commentsLoading[post.id] = true;
      this.postService.getComments(post.id).subscribe({
        next: (comments) => { this.postComments[post.id] = comments; this.commentsLoading[post.id] = false; },
        error: () => { this.commentsLoading[post.id] = false; }
      });
    }
  }

  submitPostComment(post: PostDto): void {
    const text = (this.newCommentText[post.id] || '').trim();
    if (!text || this.submittingComment[post.id]) return;
    this.submittingComment[post.id] = true;
    this.postService.addComment(post.id, { content: text }).subscribe({
      next: (comment) => {
        if (!this.postComments[post.id]) this.postComments[post.id] = [];
        this.postComments[post.id] = [...this.postComments[post.id], comment];
        post.commentCount++;
        this.newCommentText[post.id] = '';
        this.submittingComment[post.id] = false;
      },
      error: () => { this.submittingComment[post.id] = false; }
    });
  }

  deletePostComment(post: PostDto, commentId: string): void {
    this.postService.deleteComment(commentId).subscribe({
      next: () => {
        this.postComments[post.id] = this.postComments[post.id].filter(c => c.id !== commentId);
        post.commentCount--;
      }
    });
  }

  getCommentAvatar(comment: PostCommentDto): string {
    if (comment.authorAvatarUrl) return comment.authorAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(comment.authorName || 'U')}&background=10B981&color=fff&size=32`;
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

        // Add to view immediately
        this.myPosts = [createdPost, ...this.myPosts];
        this.activeTab = 'posts';
      },
      error: (err) => {
        this.isCreatingPost = false;
        this.postComposeError = err?.error?.message || 'Failed to create post. Please try again.';
      }
    });
  }
}
