import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { AuthService } from '../../features/auth/auth.service';

export type PostType = 1 | 2; // 1 = Standard, 2 = Poll (matches backend enum)

export interface CreatePollOptionDto {
  optionText: string;
}

export interface CreatePollDto {
  question: string;
  isMultipleChoice: boolean;
  endsAt?: string;
  options: string[];
}

export interface CreatePostDto {
  title: string;
  content?: string;
  linkedNoteId?: string;
  communityId?: string;
  postType: PostType;
  poll?: CreatePollDto;
}

export interface UpdatePostDto {
  title?: string;
  content?: string;
}

export interface PollOptionDto {
  id: string;
  optionText: string;
  voteCount: number;
  percentage: number;
}

export interface PollDto {
  id: string;
  question: string;
  isMultipleChoice: boolean;
  endsAt?: string;
  isExpired: boolean;
  totalVotes: number;
  options: PollOptionDto[];
  myVotedOptionIds: string[];
}

export interface PostDto {
  id: string;
  title: string;
  content?: string;
  imageUrl?: string;
  postType: PostType;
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
  poll?: PollDto;
}

export interface PostCommentDto {
  id: string;
  postId: string;
  parentCommentId?: string;
  content: string;
  createdAt: string;
  likeCount: number;
  isLikedByMe: boolean;
  authorId: string;
  authorName?: string;
  authorUsername?: string;
  authorAvatarUrl?: string;
  replies: PostCommentDto[];
}

export interface CreatePostCommentDto {
  content: string;
  parentCommentId?: string;
}

export interface VotePollDto {
  optionIds: string[];
}

export interface PagedPostResponse {
  items: PostDto[];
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
export class PostService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api/Posts`;
  }

  private get pollsUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api/polls`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  getCommunityPosts(communityId: string, page = 1, pageSize = 20): Observable<PostDto[]> {
    const params = new HttpParams().set('page', page.toString()).set('pageSize', pageSize.toString());
    return this.http
      .get<ApiResponse<PostDto[]>>(`${this.baseUrl}/community/${communityId}`, { headers: this.getHeaders(), params })
      .pipe(map(res => res.data ?? []));
  }

  getUserPosts(userId: string, page = 1, pageSize = 20): Observable<PostDto[]> {
    const params = new HttpParams().set('page', page.toString()).set('pageSize', pageSize.toString());
    return this.http
      .get<ApiResponse<PostDto[]>>(`${this.baseUrl}/user/${userId}`, { headers: this.getHeaders(), params })
      .pipe(map(res => res.data ?? []));
  }

  getById(id: string): Observable<PostDto> {
    return this.http
      .get<ApiResponse<PostDto>>(`${this.baseUrl}/${id}`, { headers: this.getHeaders() })
      .pipe(map(res => res.data!));
  }

  create(dto: CreatePostDto): Observable<PostDto> {
    return this.http
      .post<ApiResponse<PostDto>>(this.baseUrl, dto, { headers: this.getHeaders() })
      .pipe(map(res => res.data!));
  }

  update(id: string, dto: UpdatePostDto): Observable<PostDto> {
    return this.http
      .put<ApiResponse<PostDto>>(`${this.baseUrl}/${id}`, dto, { headers: this.getHeaders() })
      .pipe(map(res => res.data!));
  }

  delete(id: string): Observable<any> {
    return this.http.delete(`${this.baseUrl}/${id}`, { headers: this.getHeaders() });
  }

  toggleLike(id: string): Observable<any> {
    return this.http.post(`${this.baseUrl}/${id}/like`, {}, { headers: this.getHeaders() });
  }

  pin(id: string): Observable<any> {
    return this.http.put(`${this.baseUrl}/${id}/pin`, {}, { headers: this.getHeaders() });
  }

  unpin(id: string): Observable<any> {
    return this.http.delete(`${this.baseUrl}/${id}/pin`, { headers: this.getHeaders() });
  }

  getComments(postId: string): Observable<PostCommentDto[]> {
    return this.http
      .get<ApiResponse<PostCommentDto[]>>(`${this.baseUrl}/${postId}/comments`, { headers: this.getHeaders() })
      .pipe(map(res => res.data ?? []));
  }

  addComment(postId: string, dto: CreatePostCommentDto): Observable<PostCommentDto> {
    return this.http
      .post<ApiResponse<PostCommentDto>>(`${this.baseUrl}/${postId}/comments`, dto, { headers: this.getHeaders() })
      .pipe(map(res => res.data!));
  }

  deleteComment(commentId: string): Observable<any> {
    return this.http.delete(`${this.baseUrl}/comments/${commentId}`, { headers: this.getHeaders() });
  }

  toggleCommentLike(commentId: string): Observable<any> {
    return this.http.post(`${this.baseUrl}/comments/${commentId}/like`, {}, { headers: this.getHeaders() });
  }

  vote(postId: string, dto: VotePollDto): Observable<PollDto> {
    return this.http
      .post<ApiResponse<PollDto>>(`${this.pollsUrl}/${postId}/vote`, dto, { headers: this.getHeaders() })
      .pipe(map(res => res.data!));
  }
}
