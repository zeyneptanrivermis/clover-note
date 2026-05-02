import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { AuthService } from '../auth/auth.service';

export interface CommunityCategoryOption {
  id: number;
  name: string;
}

@Injectable({ providedIn: 'root' })
export class CommunityService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api/community`;
  }

  private get enumUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api/Enum`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders() {
    const token = this.authService.getToken();
    return { headers: new HttpHeaders({ Authorization: `Bearer ${token}` }) };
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

  getAll() {
    return this.http.get<any>(this.baseUrl, this.getHeaders());
  }

  getById(id: string) {
    return this.http.get<any>(`${this.baseUrl}/${id}`, this.getHeaders());
  }

  create(data: any) {
    return this.http.post<any>(this.baseUrl, data, this.getJsonHeaders());
  }

  join(id: string) {
    return this.http.post<any>(`${this.baseUrl}/${id}/join`, {}, this.getHeaders());
  }

  leave(id: string) {
    return this.http.post<any>(`${this.baseUrl}/${id}/leave`, {}, this.getHeaders());
  }

  delete(id: string) {
    return this.http.delete<any>(`${this.baseUrl}/${id}`, this.getHeaders());
  }

  updateStory(id: string, storyUrl: string) {
    return this.http.post<any>(`${this.baseUrl}/${id}/story`, JSON.stringify(storyUrl), this.getJsonHeaders());
  }

  update(id: string, data: { name?: string; description?: string; category?: number | string | null; visibility?: number; avatarUrl?: string; bannerUrl?: string }) {
    return this.http.put<any>(`${this.baseUrl}/${id}`, data, this.getJsonHeaders());
  }

  getCategories() {
    return this.http.get<CommunityCategoryOption[]>(`${this.enumUrl}/community-categories`, this.getHeaders());
  }

  uploadImage(file: File) {
    const formData = new FormData();
    formData.append('file', file);
    return this.http.post<any>(`${this.baseUrl}/upload`, formData, this.getHeaders());
  }

  // Invitations
  invite(communityId: string, userId: string, role = 1) {
    return this.http.post<any>(
      `${this.baseUrl}/${communityId}/invite/${userId}?role=${role}`,
      {},
      this.getHeaders()
    );
  }

  acceptInvitation(invitationId: string) {
    return this.http.post<any>(`${this.baseUrl}/invitations/${invitationId}/accept`, {}, this.getHeaders());
  }

  declineInvitation(invitationId: string) {
    return this.http.post<any>(`${this.baseUrl}/invitations/${invitationId}/decline`, {}, this.getHeaders());
  }

  getMyInvitations() {
    return this.http.get<any>(`${this.baseUrl}/invitations/my`, this.getHeaders());
  }

  cancelInvitation(invitationId: string) {
    return this.http.delete<any>(`${this.baseUrl}/invitations/${invitationId}`, this.getHeaders());
  }

  // Members
  getMembers(communityId: string) {
    return this.http.get<any>(`${this.baseUrl}/${communityId}/members`, this.getHeaders());
  }

  changeMemberRole(communityId: string, userId: string, role: number) {
    return this.http.put<any>(
      `${this.baseUrl}/${communityId}/members/${userId}/role?role=${role}`,
      {},
      this.getHeaders()
    );
  }

  removeMember(communityId: string, userId: string) {
    return this.http.delete<any>(`${this.baseUrl}/${communityId}/members/${userId}`, this.getHeaders());
  }

  banMember(communityId: string, userId: string, reason: string) {
    return this.http.post<any>(
      `${this.baseUrl}/${communityId}/members/${userId}/ban`,
      JSON.stringify(reason),
      this.getJsonHeaders()
    );
  }

  unbanMember(communityId: string, userId: string) {
    return this.http.post<any>(`${this.baseUrl}/${communityId}/members/${userId}/unban`, {}, this.getHeaders());
  }

  getRules(communityId: string) {
    return this.http.get<any>(`${this.baseUrl}/${communityId}/rules`, this.getHeaders());
  }

  updateRules(communityId: string, rules: { ruleName: string; ruleDescription: string }[]) {
    return this.http.put<any>(`${this.baseUrl}/${communityId}/rules`, { rules }, this.getJsonHeaders());
  }
}
