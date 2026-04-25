import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { AuthService } from '../../features/auth/auth.service';
import { ResourcePricing } from './payment.service';

export type VisibilityType = 'Public' | 'Private' | 'FollowersOnly';

export interface CreateNoteRequest {
  title: string;
  description?: string;
  file: File;
  repositoryId?: string;
  visibility: VisibilityType;
}

export interface UpdateNoteRequest {
  title?: string;
  description?: string;
  file?: File;
  visibility?: VisibilityType;
}

export interface NoteListItem {
  id: string;
  title: string;
  description?: string;
  fileUrl: string;
  fileType: string;
  visibility: string;
  repositoryId?: string;
  repositoryName?: string;
  creatorId: string;
  creatorName?: string;
  creatorAvatarUrl?: string;
  createdAt: string;
  tags?: string[];
  likeCount: number;
  viewCount: number;
  commentCount?: number;
  isLikedByMe: boolean;
  isPaid?: boolean;
  hasAccess?: boolean;
  pricing?: ResourcePricing;
}

export interface ShareNoteRequest {
  userIds: string[];
}

export interface ToggleLikeResponse {
  succeeded: boolean;
  message: string;
}

export interface NoteListResponse {
  succeeded: boolean;
  message: string;
  data: NoteListItem[];
}

export interface NoteCreateResponse {
  succeeded: boolean;
  message: string;
  data?: { id: string; title: string; fileUrl: string };
}

// GET /api/Notes/{id}/open returns NoteListDto directly (not wrapped in Response<>)
export type NoteDetailResponse = NoteListItem;

@Injectable({
  providedIn: 'root'
})
export class NoteService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api/Notes`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  getMyNotes(): Observable<NoteListResponse> {
    return this.http.get<NoteListResponse>(this.baseUrl, { headers: this.getHeaders() });
  }

  getNotesByRepository(repositoryId: string): Observable<NoteListResponse> {
    return this.http.get<NoteListResponse>(`${this.baseUrl}/repository/${repositoryId}`, { headers: this.getHeaders() });
  }

  getNoteById(id: string): Observable<NoteDetailResponse> {
    return this.http.get<NoteDetailResponse>(`${this.baseUrl}/${id}/open`, { headers: this.getHeaders() });
  }

  createNote(request: CreateNoteRequest): Observable<NoteCreateResponse> {
    const formData = new FormData();
    formData.append('Title', request.title);
    formData.append('File', request.file, request.file.name);
    formData.append('Visibility', request.visibility);
    if (request.description) formData.append('Description', request.description);
    if (request.repositoryId) formData.append('RepositoryId', request.repositoryId);

    return this.http.post<NoteCreateResponse>(this.baseUrl, formData, {
      headers: this.getHeaders()
    });
  }

  updateNote(id: string, request: UpdateNoteRequest): Observable<NoteCreateResponse> {
    const formData = new FormData();
    if (request.title) formData.append('Title', request.title);
    if (request.description !== undefined) formData.append('Description', request.description);
    if (request.visibility) formData.append('Visibility', request.visibility);
    if (request.file) formData.append('File', request.file, request.file.name);
    return this.http.put<NoteCreateResponse>(`${this.baseUrl}/${id}`, formData, {
      headers: this.getHeaders()
    });
  }

  deleteNote(id: string): Observable<NoteCreateResponse> {
    return this.http.delete<NoteCreateResponse>(`${this.baseUrl}/${id}`, {
      headers: this.getHeaders()
    });
  }

  toggleLike(id: string): Observable<ToggleLikeResponse> {
    return this.http.post<ToggleLikeResponse>(`${this.baseUrl}/${id}/like`, {}, {
      headers: this.getHeaders()
    });
  }

  recordView(id: string): Observable<ToggleLikeResponse> {
    return this.http.post<ToggleLikeResponse>(`${this.baseUrl}/${id}/view`, {}, {
      headers: this.getHeaders()
    });
  }

  shareNote(id: string, userIds: string[]): Observable<NoteCreateResponse> {
    return this.http.post<NoteCreateResponse>(`${this.baseUrl}/${id}/share`, { userIds }, {
      headers: this.getHeaders()
    });
  }

  getNotesByUser(userId: string): Observable<NoteListResponse> {
    return this.http.get<NoteListResponse>(`${this.baseUrl}/user/${userId}`, {
      headers: this.getHeaders()
    });
  }

  getLikedNotes(): Observable<NoteListResponse> {
    return this.http.get<NoteListResponse>(`${this.baseUrl}/liked`, {
      headers: this.getHeaders()
    });
  }
}
