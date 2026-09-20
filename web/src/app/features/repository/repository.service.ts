import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { AuthService } from '../../features/auth/auth.service';

@Injectable({ providedIn: 'root' })
export class RepositoryService {

  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api/repositories`;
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

  private getJsonHeaders() {
    const token = this.authService.getToken();
    return {
      headers: new HttpHeaders({
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json'
      })
    };
  }

  // =========================
  // 🔹 REPOSITORIES
  // =========================

  getMyRepositories() {
    return this.http.get<any[]>(this.baseUrl, this.getHeaders());
  }

  getUserRepositories(userId: string) {
    return this.http.get<any[]>(
      `${this.baseUrl}/user/${userId}`,
      this.getHeaders()
    );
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

  // =========================
  // 🔹 REPOSITORY INVITATIONS
  // =========================

  private get invitationUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api/invitations`;
  }

  getMyInvitations() {
    return this.http.get<any[]>(
      `${this.invitationUrl}/my`,
      this.getHeaders()
    );
  }

  getSentInvitations() {
    return this.http.get<any[]>(
      `${this.invitationUrl}/sent`,
      this.getHeaders()
    );
  }

  revokeInvitation(id: string) {
    return this.http.delete(
      `${this.invitationUrl}/${id}`,
      this.getHeaders()
    );
  }

  createInvitation(data: any) {
    return this.http.post(
      this.invitationUrl,
      data,
      this.getHeaders()
    );
  }

  acceptInvitation(invitationId: string) {
    return this.http.put(
      `${this.invitationUrl}/${invitationId}/accept`,
      {},
      this.getHeaders()
    );
  }

  rejectInvitation(invitationId: string) {
    return this.http.put(
      `${this.invitationUrl}/${invitationId}/reject`,
      {},
      this.getHeaders()
    );
  }

  // =========================
  // 🔹 REPOSITORY MEMBERS
  // =========================

  getRepositoryMembers(repoId: string) {
    return this.http.get<any[]>(
      `${this.baseUrl}/${repoId}/members`,
      this.getHeaders()
    );
  }

  updateMemberRole(repoId: string, userId: string, data: any) {
    return this.http.put(
      `${this.baseUrl}/${repoId}/members/${userId}/role`,
      data,
      this.getJsonHeaders()
    );
  }

  removeMember(repoId: string, userId: string) {
    return this.http.delete(
      `${this.baseUrl}/${repoId}/members/${userId}`,
      this.getHeaders()
    );
  }

  leaveRepository(repoId: string) {
    return this.http.delete(
      `${this.baseUrl}/${repoId}/members/leave`,
      this.getHeaders()
    );
  }
}