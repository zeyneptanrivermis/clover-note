import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { AuthService } from '../../features/auth/auth.service';
import { UserSearchResultDto } from './follow.service';

export interface NoteSearchResultDto {
  id: string;
  title: string;
  description?: string;
  fileType: string;
  tags: string[];
  createdAt: string;
  creatorId: string;
  creatorName?: string;
  creatorUsername?: string;
  creatorAvatarUrl?: string;
  likeCount: number;
  viewCount: number;
}

export interface CommunitySearchResultDto {
  id: string;
  name: string;
  description?: string;
  avatarUrl?: string;
  memberCount: number;
  visibility: string | number;
}

export interface GlobalSearchResult {
  users: UserSearchResultDto[];
  notes: NoteSearchResultDto[];
  communities: CommunitySearchResultDto[];
}

interface ApiResponse<T> {
  succeeded: boolean;
  data?: T;
}

@Injectable({ providedIn: 'root' })
export class SearchService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  globalSearch(query: string): Observable<GlobalSearchResult> {
    const params = new HttpParams().set('query', query);
    return this.http
      .get<GlobalSearchResult>(`${this.baseUrl}/search/global`, { headers: this.getHeaders(), params })
      .pipe(map(res => res ?? { users: [], notes: [], communities: [] }));
  }

  searchNotes(query: string, page = 1, pageSize = 20): Observable<NoteSearchResultDto[]> {
    const params = new HttpParams()
      .set('query', query)
      .set('pageNumber', page.toString())
      .set('pageSize', pageSize.toString());
    return this.http
      .get<ApiResponse<NoteSearchResultDto[]>>(`${this.baseUrl}/notes/search`, { headers: this.getHeaders(), params })
      .pipe(map(res => res.data ?? []));
  }

  searchCommunities(query: string, page = 1, pageSize = 20): Observable<CommunitySearchResultDto[]> {
    const params = new HttpParams()
      .set('query', query)
      .set('pageNumber', page.toString())
      .set('pageSize', pageSize.toString());
    return this.http
      .get<ApiResponse<CommunitySearchResultDto[]>>(`${this.baseUrl}/community/search`, { headers: this.getHeaders(), params })
      .pipe(map(res => res.data ?? []));
  }

  searchUsers(query: string, page = 1, pageSize = 20): Observable<UserSearchResultDto[]> {
    const params = new HttpParams()
      .set('query', query)
      .set('pageNumber', page.toString())
      .set('pageSize', pageSize.toString());
    return this.http
      .get<ApiResponse<UserSearchResultDto[]>>(`${this.baseUrl}/users/search`, { headers: this.getHeaders(), params })
      .pipe(map(res => (res.data ?? []).map(u => {
        const s = u.followStatus as any;
        const followStatus = s === 0 ? 'None' : s === 1 ? 'Pending' : s === 2 ? 'Following' : s === 3 ? 'Blocked' : s;
        return { ...u, followStatus };
      })));
  }
}
