import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { AuthService } from '../../features/auth/auth.service';

export type VisibilityType = 'Public' | 'Private' | 'FollowersOnly';

export interface CreateNoteRequest {
  title: string;
  file: File;
  repositoryId?: string;
  visibility: VisibilityType;
}

export interface NoteListItem {
  id: string;
  title: string;
  fileUrl: string;
  fileType: string;
  visibility: string;
  repositoryId?: string;
  repositoryName?: string;
  createdAt: string;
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

  createNote(request: CreateNoteRequest): Observable<NoteCreateResponse> {
    const formData = new FormData();
    formData.append('Title', request.title);
    formData.append('File', request.file, request.file.name);
    formData.append('Visibility', request.visibility);
    if (request.repositoryId) {
      formData.append('RepositoryId', request.repositoryId);
    }

    return this.http.post<NoteCreateResponse>(this.baseUrl, formData, {
      headers: this.getHeaders()
    });
  }
}
