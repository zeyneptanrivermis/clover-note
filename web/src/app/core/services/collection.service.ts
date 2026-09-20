import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { AuthService } from '../../features/auth/auth.service';

export interface CollectionDto {
  id: string;
  name: string;
  isPublic: boolean;
  noteCount: number;
  previews: string[];
}

export interface CollectionNoteDto {
  id: string;
  title: string;
  description?: string;
  fileUrl?: string;
  creator: { id: string; name: string; surname: string };
  addedAt: string;
}

@Injectable({ providedIn: 'root' })
export class CollectionService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api/collections`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  getMyCollections(): Observable<CollectionDto[]> {
    return this.http.get<CollectionDto[]>(this.baseUrl, { headers: this.getHeaders() });
  }

  create(name: string, isPublic: boolean): Observable<{ id: string }> {
    return this.http.post<{ id: string }>(this.baseUrl, { name, isPublic }, { headers: this.getHeaders() });
  }

  delete(id: string): Observable<any> {
    return this.http.delete(`${this.baseUrl}/${id}`, { headers: this.getHeaders() });
  }

  getNotes(id: string): Observable<CollectionNoteDto[]> {
    return this.http.get<CollectionNoteDto[]>(`${this.baseUrl}/${id}/notes`, { headers: this.getHeaders() });
  }

  addNote(collectionId: string, noteId: string): Observable<any> {
    return this.http.post(`${this.baseUrl}/${collectionId}/notes/${noteId}`, {}, { headers: this.getHeaders() });
  }

  removeNote(collectionId: string, noteId: string): Observable<any> {
    return this.http.delete(`${this.baseUrl}/${collectionId}/notes/${noteId}`, { headers: this.getHeaders() });
  }
}
