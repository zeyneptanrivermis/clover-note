import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable, BehaviorSubject } from 'rxjs';
import { tap } from 'rxjs/operators';
import { AuthService } from '../../features/auth/auth.service';

export interface BadgeInfo {
  name: string;
  iconUrl: string;
  description: string;
  type: string;
}

export interface RecentNote {
  id: string;
  title: string;
  createdAt: string;
  visibility: string;
}

export interface UpcomingEvent {
  id: string;
  title: string;
  startAt: string;
  endAt: string;
  eventType: string;
  colorCode?: string;
}

export interface CommunityInfo {
  id: string;
  name: string;
  avatarUrl?: string;
  memberCount: number;
  category: string;
  role: string;
}

export interface ContributionDay {
  date: string;
  count: number;
}

export interface UserProfile {
  firstName: string;
  lastName: string;
  email?: string;
  userName?: string;
  avatarUrl?: string;
  bio?: string;
  university?: string;
  department?: string;
  notesCount: number;
  followersCount: number;
  followingCount: number;
  likesCount: number;
  badges: BadgeInfo[];
  interests: string[];
  recentNotes: RecentNote[];
  upcomingEvents: UpcomingEvent[];
  communities: CommunityInfo[];
  totalContributions: number;
  contributionHistory: ContributionDay[];
}

export interface UpdateProfileRequest {
  firstName?: string;
  lastName?: string;
  bio?: string;
  avatarUrl?: string;
  university?: string;
  department?: string;
}

export interface ProfileResponse<T> {
  succeeded: boolean;
  message: string;
  errors?: string[];
  data: T;
}

@Injectable({
  providedIn: 'root'
})
export class ProfileService {
  private userProfileSubject = new BehaviorSubject<UserProfile | null>(null);
  public userProfile$ = this.userProfileSubject.asObservable();
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api/Profile`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  getMyProfile(): Observable<ProfileResponse<UserProfile>> {
    console.log('[ProfileService] Fetching profile...');
    return this.http.get<ProfileResponse<UserProfile>>(this.baseUrl, {
      headers: this.getHeaders()
    }).pipe(
      tap(res => {
        console.log('[ProfileService] Profile fetched:', res);
        if (res.succeeded && res.data) {
          this.userProfileSubject.next(res.data);
        }
      })
    );
  }

  updateProfile(request: UpdateProfileRequest): Observable<ProfileResponse<string>> {
    console.log('[ProfileService] Updating profile with:', request);
    return this.http.put<ProfileResponse<string>>(this.baseUrl, request, {
      headers: this.getHeaders()
    }).pipe(
      tap(res => console.log('[ProfileService] Update response:', res))
    );
  }
}
