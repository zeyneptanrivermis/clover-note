import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { AuthService } from '../../features/auth/auth.service';
import { ResourcePricing } from './payment.service';

export type FeedSortBy = 'Trending' | 'MostLiked' | 'MostViewed';

export interface FeedNoteItem {
  id: string;
  title: string;
  fileUrl: string;
  fileType: string;
  visibility: string;
  repositoryId?: string;
  repositoryName?: string;
  description?: string;
  createdAt: string;
  tags: string[];
  creatorId: string;
  creatorName?: string;
  creatorUsername?: string;
  creatorAvatarUrl?: string;
  likeCount: number;
  viewCount: number;
  commentCount: number;
  isLikedByMe: boolean;
  isPaid: boolean;
  hasAccess: boolean;
  pricing?: ResourcePricing;
}

/** Post as returned inside feed responses (FeedPostDto from backend) */
export interface FeedPostItem {
  id: string;
  title: string;
  content?: string;
  imageUrl?: string;
  postType: number;          // 1 = Text, 2 = Poll
  isPinned: boolean;
  createdAt: string;
  likeCount: number;
  commentCount: number;
  viewCount: number;
  isLikedByMe: boolean;
  authorId: string;
  authorName?: string;
  authorUsername?: string;
  authorAvatarUrl?: string;
  communityId?: string;
  communityName?: string;
  linkedNoteId?: string;
  linkedNoteTitle?: string;
}

export interface FollowingFeedResponse {
  items: FeedNoteItem[];
  posts: FeedPostItem[];
  nextCursor: string | null;
  count: number;
  hasMore: boolean;
}

export interface PagedFeedResponse {
  items: FeedNoteItem[];
  posts: FeedPostItem[];
  totalCount: number;
  page: number;
  pageSize: number;
  totalPages: number;
  hasMore: boolean;
}

interface ApiResponse<T> {
  succeeded: boolean;
  data?: T;
}

@Injectable({ providedIn: 'root' })
export class FeedService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api/feed`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  getFollowingFeed(cursor?: string, pageSize = 15): Observable<FollowingFeedResponse> {
    let params = new HttpParams().set('pageSize', pageSize.toString());
    if (cursor) params = params.set('cursor', cursor);
    return this.http
      .get<ApiResponse<FollowingFeedResponse>>(this.baseUrl, { headers: this.getHeaders(), params })
      .pipe(map(res => res.data ?? { items: [], posts: [], nextCursor: null, count: 0, hasMore: false }));
  }

  getTrendingFeed(
    sortBy: FeedSortBy = 'Trending',
    withinDays: number | null = 7,
    minLikeCount?: number,
    minViewCount?: number,
    page = 1,
    pageSize = 20
  ): Observable<PagedFeedResponse> {
    let params = new HttpParams()
      .set('sortBy', sortBy)
      .set('page', page.toString())
      .set('pageSize', pageSize.toString());
    if (withinDays !== null) params = params.set('withinDays', withinDays.toString());
    if (minLikeCount !== undefined) params = params.set('minLikeCount', minLikeCount.toString());
    if (minViewCount !== undefined) params = params.set('minViewCount', minViewCount.toString());
    return this.http
      .get<ApiResponse<PagedFeedResponse>>(`${this.baseUrl}/trending`, { headers: this.getHeaders(), params })
      .pipe(map(res => res.data ?? { items: [], posts: [], totalCount: 0, page, pageSize, totalPages: 0, hasMore: false }));
  }

  getForYouFeed(page = 1, pageSize = 20): Observable<PagedFeedResponse> {
    const params = new HttpParams()
      .set('page', page.toString())
      .set('pageSize', pageSize.toString());
    return this.http
      .get<ApiResponse<PagedFeedResponse>>(`${this.baseUrl}/for-you`, { headers: this.getHeaders(), params })
      .pipe(map(res => res.data ?? { items: [], posts: [], totalCount: 0, page, pageSize, totalPages: 0, hasMore: false }));
  }

  getCommunityFeed(page = 1, pageSize = 20): Observable<PagedFeedResponse> {
    const params = new HttpParams()
      .set('page', page.toString())
      .set('pageSize', pageSize.toString());
    return this.http
      .get<ApiResponse<PagedFeedResponse>>(`${this.baseUrl}/community`, { headers: this.getHeaders(), params })
      .pipe(map(res => res.data ?? { items: [], posts: [], totalCount: 0, page, pageSize, totalPages: 0, hasMore: false }));
  }
}
