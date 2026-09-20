import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { AuthService } from '../../features/auth/auth.service';

export interface UserActivityDto {
  type: 'NoteAdded' | 'RepositoryCreated' | 'PostCreated' | string;
  resourceId: string;
  title: string;
  createdAt: string;
}

@Injectable({ providedIn: 'root' })
export class ActivityService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api/Activity`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  getRecent(limit = 8): Observable<UserActivityDto[]> {
    const params = new HttpParams().set('limit', limit.toString());
    return this.http.get<{ data: UserActivityDto[] }>(`${this.baseUrl}/recent`, {
      headers: this.getHeaders(), params
    }).pipe(map(res => res.data ?? []));
  }

  getUserActivity(userId: string, limit = 8): Observable<UserActivityDto[]> {
    const params = new HttpParams().set('limit', limit.toString());
    return this.http.get<{ data: UserActivityDto[] }>(`${this.baseUrl}/user/${userId}`, {
      headers: this.getHeaders(), params
    }).pipe(map(res => res.data ?? []));
  }
}
