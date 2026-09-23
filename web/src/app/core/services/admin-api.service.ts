import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { AuthService } from '../../features/auth/auth.service';

export interface ApiResponse<T> {
  succeeded: boolean;
  message?: string;
  errors?: string[];
  data: T;
}

export interface PagedResponse<T> extends ApiResponse<T[]> {
  pageNumber: number;
  pageSize: number;
  totalRecords: number;
  totalPages: number;
  hasPreviousPage: boolean;
  hasNextPage: boolean;
}

export interface AdminDashboardStats {
  totalUsers: number;
  activeUsersToday: number;
  suspendedUsers: number;
  totalNotes: number;
  totalCommunities: number;
  totalPosts: number;
  pendingReportsCount: number;
}

export interface AdminUserListItem {
  appUserId: string;
  identityId: string;
  fullName: string;
  email: string;
  userName: string;
  university?: string;
  department?: string;
  avatarUrl?: string;
  roles: string[];
  isActive: boolean;
  isEmailConfirmed: boolean;
  isLockedOut: boolean;
  lockoutEnd?: string;
  createdAt: string;
  notesCount: number;
  postsCount: number;
  reportsReceivedCount: number;
}

export interface AdminUserDetail {
  appUserId: string;
  identityId: string;
  fullName: string;
  email: string;
  userName: string;
  bio?: string;
  university?: string;
  department?: string;
  avatarUrl?: string;
  bannerUrl?: string;
  roles: string[];
  isActive: boolean;
  isEmailConfirmed: boolean;
  isLockedOut: boolean;
  lockoutEnd?: string;
  createdAt: string;
  lastModified?: string;
  notesCount: number;
  postsCount: number;
  commentsCount: number;
  communitiesJoinedCount: number;
  communitiesOwnedCount: number;
  reportsReceivedCount: number;
}

export interface AdminUserFilter {
  searchTerm?: string;
  role?: string;
  status?: string;
  university?: string;
  pageNumber?: number;
  pageSize?: number;
  sortBy?: string;
  isDescending?: boolean;
}

export interface AdminReportItem {
  reportId: string;
  reportType: 'Post' | 'Comment' | string;
  targetId: string;
  targetContentPreview: string;
  targetAuthorId: string;
  targetAuthorName: string;
  reportedById: string;
  reportedByName: string;
  reason: string;
  createdAt: string;
}

@Injectable({
  providedIn: 'root'
})
export class AdminApiService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api/Admin`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({
      Authorization: `Bearer ${token}`
    });
  }

  getDashboardStats(): Observable<ApiResponse<AdminDashboardStats>> {
    return this.http.get<ApiResponse<AdminDashboardStats>>(`${this.baseUrl}/stats`, {
      headers: this.getHeaders()
    });
  }

  getUsers(filter: AdminUserFilter = {}): Observable<PagedResponse<AdminUserListItem>> {
    let params = new HttpParams();
    if (filter.searchTerm) params = params.set('searchTerm', filter.searchTerm);
    if (filter.role) params = params.set('role', filter.role);
    if (filter.status) params = params.set('status', filter.status);
    if (filter.university) params = params.set('university', filter.university);
    if (filter.pageNumber) params = params.set('pageNumber', filter.pageNumber.toString());
    if (filter.pageSize) params = params.set('pageSize', filter.pageSize.toString());
    if (filter.sortBy) params = params.set('sortBy', filter.sortBy);
    if (filter.isDescending !== undefined) params = params.set('isDescending', filter.isDescending.toString());

    return this.http.get<PagedResponse<AdminUserListItem>>(`${this.baseUrl}/users`, {
      headers: this.getHeaders(),
      params
    });
  }

  getUserDetail(userId: string): Observable<ApiResponse<AdminUserDetail>> {
    return this.http.get<ApiResponse<AdminUserDetail>>(`${this.baseUrl}/users/${userId}`, {
      headers: this.getHeaders()
    });
  }

  updateUserRoles(userId: string, roles: string[]): Observable<ApiResponse<boolean>> {
    return this.http.put<ApiResponse<boolean>>(
      `${this.baseUrl}/users/${userId}/roles`,
      { roles },
      { headers: this.getHeaders() }
    );
  }

  toggleUserLockout(userId: string, lockout: boolean, lockoutDays?: number, reason?: string): Observable<ApiResponse<boolean>> {
    return this.http.post<ApiResponse<boolean>>(
      `${this.baseUrl}/users/${userId}/toggle-lockout`,
      { lockout, lockoutDays, reason },
      { headers: this.getHeaders() }
    );
  }

  getPendingReports(pageNumber = 1, pageSize = 20): Observable<PagedResponse<AdminReportItem>> {
    const params = new HttpParams()
      .set('pageNumber', pageNumber.toString())
      .set('pageSize', pageSize.toString());

    return this.http.get<PagedResponse<AdminReportItem>>(`${this.baseUrl}/reports`, {
      headers: this.getHeaders(),
      params
    });
  }

  resolveReport(reportId: string, deleteContent: boolean, actionNotes?: string): Observable<ApiResponse<boolean>> {
    return this.http.post<ApiResponse<boolean>>(
      `${this.baseUrl}/reports/${reportId}/resolve`,
      { deleteContent, actionNotes },
      { headers: this.getHeaders() }
    );
  }

  deletePost(postId: string, reason?: string): Observable<ApiResponse<boolean>> {
    let params = new HttpParams();
    if (reason) params = params.set('reason', reason);

    return this.http.delete<ApiResponse<boolean>>(`${this.baseUrl}/posts/${postId}`, {
      headers: this.getHeaders(),
      params
    });
  }

  deleteCommunity(communityId: string, reason?: string): Observable<ApiResponse<boolean>> {
    let params = new HttpParams();
    if (reason) params = params.set('reason', reason);

    return this.http.delete<ApiResponse<boolean>>(`${this.baseUrl}/communities/${communityId}`, {
      headers: this.getHeaders(),
      params
    });
  }

  deleteNote(noteId: string, reason?: string): Observable<ApiResponse<boolean>> {
    let params = new HttpParams();
    if (reason) params = params.set('reason', reason);

    return this.http.delete<ApiResponse<boolean>>(`${this.baseUrl}/notes/${noteId}`, {
      headers: this.getHeaders(),
      params
    });
  }
}
