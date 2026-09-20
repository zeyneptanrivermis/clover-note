import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { AuthService } from '../../features/auth/auth.service';

export interface FollowStatusDto {
  status: 'None' | 'Following' | 'Pending' | 'Blocked';
}

export interface FollowUserDto {
  userId: string;
  userName: string;
  fullName?: string;
  firstName?: string;
  lastName?: string;
  avatarUrl?: string;
  isFollowing?: boolean;
  isPending?: boolean;
  followStatus?: string;
}

export interface UserSearchResultDto {
  id: string;
  fullName: string;
  userName: string;
  avatarUrl?: string;
  followStatus: string; // 'None' | 'Following' | 'Pending' | 'Blocked'
}

export interface ApiResponse<T> {
  succeeded: boolean;
  message: string;
  data: T;
}

// Backend returns PagedResponse: { pageNumber, pageSize, data: T[] }
export interface PagedResponse<T> {
  pageNumber: number;
  pageSize: number;
  data: T[];
}

@Injectable({
  providedIn: 'root'
})
export class FollowService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  follow(userId: string): Observable<ApiResponse<any>> {
    return this.http.post<ApiResponse<any>>(`${this.baseUrl}/Follow/${userId}`, {}, {
      headers: this.getHeaders()
    });
  }

  unfollow(userId: string): Observable<ApiResponse<any>> {
    return this.http.delete<ApiResponse<any>>(`${this.baseUrl}/Follow/${userId}`, {
      headers: this.getHeaders()
    });
  }

  getFollowStatus(userId: string): Observable<ApiResponse<FollowStatusDto>> {
    return this.http.get<ApiResponse<FollowStatusDto>>(`${this.baseUrl}/Follow/${userId}/status`, {
      headers: this.getHeaders()
    });
  }

  getFollowers(userId: string): Observable<ApiResponse<FollowUserDto[]>> {
    return this.http.get<ApiResponse<FollowUserDto[]>>(`${this.baseUrl}/Follow/${userId}/followers`, {
      headers: this.getHeaders()
    });
  }

  getFollowing(userId: string): Observable<ApiResponse<FollowUserDto[]>> {
    return this.http.get<ApiResponse<FollowUserDto[]>>(`${this.baseUrl}/Follow/${userId}/following`, {
      headers: this.getHeaders()
    });
  }

  removeFollower(followerId: string): Observable<ApiResponse<any>> {
    return this.http.delete<ApiResponse<any>>(`${this.baseUrl}/Follow/follower/${followerId}`, {
      headers: this.getHeaders()
    });
  }

  getPendingRequests(): Observable<ApiResponse<FollowUserDto[]>> {
    return this.http.get<ApiResponse<FollowUserDto[]>>(`${this.baseUrl}/Follow/pending`, {
      headers: this.getHeaders()
    });
  }

  acceptFollowRequest(userId: string): Observable<ApiResponse<any>> {
    return this.http.put<ApiResponse<any>>(`${this.baseUrl}/Follow/${userId}/accept`, {}, {
      headers: this.getHeaders()
    });
  }

  rejectFollowRequest(userId: string): Observable<ApiResponse<any>> {
    return this.http.delete<ApiResponse<any>>(`${this.baseUrl}/Follow/${userId}/reject`, {
      headers: this.getHeaders()
    });
  }

  searchUsers(query: string, pageNumber = 1, pageSize = 10): Observable<PagedResponse<UserSearchResultDto>> {
    return this.http.get<PagedResponse<any>>(
      `${this.baseUrl}/Users/search?query=${encodeURIComponent(query)}&pageNumber=${pageNumber}&pageSize=${pageSize}`,
      { headers: this.getHeaders() }
    ).pipe(
      map(res => {
        if (res.data) {
          res.data = res.data.map(u => {
            let statusStr = u.followStatus as any;
            if (statusStr === 0) statusStr = 'None';
            else if (statusStr === 1) statusStr = 'Pending';
            else if (statusStr === 2) statusStr = 'Following';
            else if (statusStr === 3) statusStr = 'Blocked';
            return { ...u, followStatus: statusStr };
          });
        }
        return res;
      })
    );
  }
}
