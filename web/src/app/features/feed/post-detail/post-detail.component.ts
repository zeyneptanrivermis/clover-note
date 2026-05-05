import { Component, OnInit, OnDestroy } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { Location } from '@angular/common';
import { Subject } from 'rxjs';
import { takeUntil } from 'rxjs/operators';
import { PostService, PostDto, PostCommentDto, VotePollDto } from '../../../core/services/post.service';
import { AuthService } from '../../auth/auth.service';
import { ToastService } from '../../../core/services/toast.service';
import { ProfileService } from '../../../core/services/profile.service';

@Component({
  selector: 'app-post-detail',
  standalone: false,
  templateUrl: './post-detail.component.html',
  styleUrl: './post-detail.component.css'
})
export class PostDetailComponent implements OnInit, OnDestroy {
  private destroy$ = new Subject<void>();

  post: PostDto | null = null;
  loading = true;
  error = '';

  comments: PostCommentDto[] = [];
  commentsLoading = false;
  newComment = '';
  submittingComment = false;
  replyTo: PostCommentDto | null = null;

  votingOptionId: string | null = null;
  myVotedOptionIds: string[] = [];

  currentUserId = '';
  currentUserAvatarUrl = '';

  constructor(
    private route: ActivatedRoute,
    private router: Router,
    private location: Location,
    private postService: PostService,
    private authService: AuthService,
    private toast: ToastService,
    private profileService: ProfileService
  ) {}

  ngOnInit(): void {
    this.currentUserId = this.authService.getUserId() || '';
    this.profileService.getMyProfile().pipe(takeUntil(this.destroy$)).subscribe({
      next: res => { if (res?.data?.avatarUrl) this.currentUserAvatarUrl = res.data.avatarUrl; }
    });
    this.route.params.pipe(takeUntil(this.destroy$)).subscribe(params => {
      const id = params['id'];
      if (id) this.loadPost(id);
    });
  }

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
  }

  loadPost(id: string): void {
    this.loading = true;
    this.error = '';
    this.postService.getById(id).pipe(takeUntil(this.destroy$)).subscribe({
      next: post => {
        this.post = post;
        this.loading = false;
        this.loadComments(id);
      },
      error: () => {
        this.error = 'Post not found.';
        this.loading = false;
      }
    });
  }

  loadComments(postId: string): void {
    this.commentsLoading = true;
    this.postService.getComments(postId).pipe(takeUntil(this.destroy$)).subscribe({
      next: comments => {
        this.comments = comments;
        this.commentsLoading = false;
      },
      error: () => { this.commentsLoading = false; }
    });
  }

  toggleLike(): void {
    if (!this.post) return;
    const prev = this.post.isLikedByMe;
    this.post.isLikedByMe = !prev;
    this.post.likeCount += prev ? -1 : 1;
    this.postService.toggleLike(this.post.id).pipe(takeUntil(this.destroy$)).subscribe({
      error: () => {
        if (this.post) {
          this.post.isLikedByMe = prev;
          this.post.likeCount += prev ? 1 : -1;
        }
      }
    });
  }

  get flatComments(): { comment: PostCommentDto; depth: number }[] {
    const result: { comment: PostCommentDto; depth: number }[] = [];
    const flatten = (list: PostCommentDto[], depth: number) => {
      for (const c of list) {
        result.push({ comment: c, depth });
        if (c.replies?.length) flatten(c.replies, depth + 1);
      }
    };
    flatten(this.comments, 0);
    return result;
  }

  private findInTree(id: string, list: PostCommentDto[]): PostCommentDto | null {
    for (const c of list) {
      if (c.id === id) return c;
      const found = this.findInTree(id, c.replies || []);
      if (found) return found;
    }
    return null;
  }

  private removeFromTree(id: string, list: PostCommentDto[]): boolean {
    const idx = list.findIndex(c => c.id === id);
    if (idx !== -1) { list.splice(idx, 1); return true; }
    for (const c of list) {
      if (this.removeFromTree(id, c.replies || [])) return true;
    }
    return false;
  }

  setReplyTo(comment: PostCommentDto | null): void {
    this.replyTo = comment;
    if (comment) setTimeout(() => document.querySelector('textarea')?.focus(), 50);
  }

  submitComment(): void {
    if (!this.post || !this.newComment.trim()) return;
    this.submittingComment = true;
    this.postService.addComment(this.post.id, {
      content: this.newComment.trim(),
      parentCommentId: this.replyTo?.id
    }).pipe(takeUntil(this.destroy$)).subscribe({
      next: comment => {
        if (this.replyTo) {
          const parent = this.findInTree(this.replyTo.id, this.comments);
          if (parent) parent.replies = [...(parent.replies || []), comment];
        } else {
          this.comments = [...this.comments, comment];
        }
        if (this.post) this.post.commentCount++;
        this.newComment = '';
        this.replyTo = null;
        this.submittingComment = false;
      },
      error: () => { this.submittingComment = false; }
    });
  }

  deleteComment(commentId: string): void {
    this.postService.deleteComment(commentId).pipe(takeUntil(this.destroy$)).subscribe({
      next: () => {
        this.removeFromTree(commentId, this.comments);
        this.comments = [...this.comments];
        if (this.post) this.post.commentCount--;
      }
    });
  }

  voteOnPoll(optionId: string): void {
    if (!this.post?.poll || this.votingOptionId) return;
    if (this.myVotedOptionIds.includes(optionId)) return;
    this.votingOptionId = optionId;
    this.postService.vote(this.post.id, { optionIds: [optionId] }).pipe(takeUntil(this.destroy$)).subscribe({
      next: poll => {
        if (this.post) this.post.poll = poll;
        this.myVotedOptionIds = [optionId];
        this.votingOptionId = null;
      },
      error: () => { this.votingOptionId = null; }
    });
  }

  getPollPercentage(voteCount: number): number {
    if (!this.post?.poll) return 0;
    const total = this.post.poll.options.reduce((s, o) => s + o.voteCount, 0);
    return total === 0 ? 0 : Math.round((voteCount / total) * 100);
  }

  getTotalPollVotes(): number {
    return this.post?.poll?.options.reduce((s, o) => s + o.voteCount, 0) ?? 0;
  }

  getAvatar(avatarUrl?: string): string {
    return avatarUrl || 'https://ui-avatars.com/api/?name=User&background=22c55e&color=fff&size=128';
  }

  formatDate(dateStr: string): string {
    const d = new Date(dateStr);
    return d.toLocaleDateString('en-US', { month: 'long', day: 'numeric', year: 'numeric', hour: '2-digit', minute: '2-digit' });
  }

  isOwn(authorId: string): boolean {
    return authorId === this.currentUserId;
  }

  goBack(): void {
    this.location.back();
  }
}
