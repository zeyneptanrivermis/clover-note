import { Component, OnInit, OnDestroy } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { Subject } from 'rxjs';
import { takeUntil } from 'rxjs/operators';
import { PostService, PostDto } from '../../../core/services/post.service';

@Component({
  selector: 'app-user-posts',
  standalone: false,
  templateUrl: './user-posts.component.html',
  styleUrl: './user-posts.component.css'
})
export class UserPostsComponent implements OnInit, OnDestroy {
  private destroy$ = new Subject<void>();

  posts: PostDto[] = [];
  loading = true;
  userId = '';
  page = 1;
  hasMore = false;
  loadingMore = false;

  constructor(
    private route: ActivatedRoute,
    public router: Router,
    private postService: PostService
  ) {}

  ngOnInit(): void {
    this.route.params.pipe(takeUntil(this.destroy$)).subscribe(params => {
      this.userId = params['id'];
      this.posts = [];
      this.page = 1;
      this.loadPosts();
    });
  }

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
  }

  loadPosts(): void {
    this.loading = true;
    this.postService.getUserPosts(this.userId, this.page, 20).pipe(takeUntil(this.destroy$)).subscribe({
      next: posts => {
        this.posts = posts;
        this.hasMore = posts.length === 20;
        this.loading = false;
      },
      error: () => { this.loading = false; }
    });
  }

  loadMore(): void {
    if (this.loadingMore) return;
    this.loadingMore = true;
    this.page++;
    this.postService.getUserPosts(this.userId, this.page, 20).pipe(takeUntil(this.destroy$)).subscribe({
      next: posts => {
        this.posts = [...this.posts, ...posts];
        this.hasMore = posts.length === 20;
        this.loadingMore = false;
      },
      error: () => { this.loadingMore = false; }
    });
  }

  getAvatar(avatarUrl?: string): string {
    return avatarUrl || 'https://ui-avatars.com/api/?name=User&background=22c55e&color=fff&size=128';
  }

  formatDate(dateStr: string): string {
    const d = new Date(dateStr);
    const now = new Date();
    const diff = now.getTime() - d.getTime();
    if (diff < 60000) return 'just now';
    if (diff < 3600000) return `${Math.floor(diff / 60000)}m`;
    if (diff < 86400000) return `${Math.floor(diff / 3600000)}h`;
    if (diff < 604800000) return `${Math.floor(diff / 86400000)}d`;
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
  }
}
