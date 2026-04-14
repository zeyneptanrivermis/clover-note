import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { AuthService } from '../../features/auth/auth.service';

@Injectable({ providedIn: 'root' })
export class RepositoryService {

  private get baseUrl(): string {
    return `https://localhost:9001/api/repositories`;
  }

  constructor(
    private http: HttpClient,
    private authService: AuthService
  ) {}

  // 🔐 Auth header (NoteService ile aynı mantık)
  private getHeaders() {
    const token = this.authService.getToken();
    return {
      headers: new HttpHeaders({
        Authorization: `Bearer ${token}`
      })
    };
  }

  // =========================
  // 🔹 REPOSITORIES
  // =========================

  getMyRepositories() {
    return this.http.get<any[]>(this.baseUrl, this.getHeaders());
  }

  getRepository(id: string) {
    return this.http.get<any>(
      `${this.baseUrl}/${id}`,
      this.getHeaders()
    );
  }

  createRepository(data: any) {
    return this.http.post(
      this.baseUrl,
      data,
      this.getHeaders()
    );
  }

  updateRepository(id: string, data: any) {
    return this.http.put(
      `${this.baseUrl}/${id}`,
      data,
      this.getHeaders()
    );
  }

  deleteRepository(id: string) {
    return this.http.delete(
      `${this.baseUrl}/${id}`,
      this.getHeaders()
    );
  }

  // =========================
  // 🔹 NOTES → REPOSITORY
  // =========================

  addNoteToRepository(repoId: string, noteId: string) {
    return this.http.post(
      `${this.baseUrl}/${repoId}/notes/${noteId}`,
      {},
      this.getHeaders()
    );
  }
}