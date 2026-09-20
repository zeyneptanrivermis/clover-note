import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable, BehaviorSubject } from 'rxjs';
import { map, tap } from 'rxjs/operators';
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
  id?: string;
  firstName: string;
  lastName: string;
  email?: string;
  userName?: string;
  avatarUrl?: string;
  bannerUrl?: string;
  bio?: string;
  university?: string;
  department?: string;
  isPrivate?: boolean;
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
  followStatus?: number;
}

export interface UpdateProfileRequest {
  name?: string;
  surname?: string;
  bio?: string;
  avatarUrl?: string;
  universite?: number;
  departman?: number;
  interests?: number[];
  isPrivate?: boolean;
}

export interface EnumModel {
  id: number;
  name: string;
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
    const port = protocol === 'https:' ? '9001' : '5050';
    return `${protocol}//localhost:${port}/api/Profile`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  getMyProfile(): Observable<ProfileResponse<UserProfile>> {
    return this.http.get<ProfileResponse<any>>(this.baseUrl, {
      headers: this.getHeaders()
    }).pipe(
      map(res => {
        if (res.succeeded && res.data) {
          const d = res.data;
          const normalized: UserProfile = {
            ...d,
            firstName:      d.firstName      || d.name     || '',
            lastName:       d.lastName       || d.surname  || '',
            followersCount: d.followersCount ?? d.followerCount ?? 0,
            followingCount: d.followingCount ?? 0,
            notesCount:     d.notesCount     ?? 0,
            likesCount:     d.likesCount     ?? 0,
            university:     d.university     || d.universityName  || undefined,
            department:     d.department     || d.departmentName  || undefined,
            interests:      (d.interestNames && d.interestNames.length ? d.interestNames : d.interests) || [],
            badges:         d.badges         || [],
            recentNotes:    d.recentNotes    || [],
            upcomingEvents: d.upcomingEvents || [],
            communities:    d.communities    || [],
            totalContributions: d.totalContributions ?? 0,
            contributionHistory: d.contributionHistory || [],
          };
          return { ...res, data: normalized };
        }
        return res as ProfileResponse<UserProfile>;
      }),
      tap(res => {
        if (res.succeeded && res.data) {
          this.userProfileSubject.next(res.data);
        }
      })
    );
  }

  getUniversities(): Observable<EnumModel[]> {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return this.http.get<EnumModel[]>(`${protocol}//localhost:${port}/api/Enum/universities`, {
      headers: this.getHeaders()
    });
  }

  getDepartments(): Observable<EnumModel[]> {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return this.http.get<EnumModel[]>(`${protocol}//localhost:${port}/api/Enum/departments`, {
      headers: this.getHeaders()
    });
  }

  getInterests(): Observable<EnumModel[]> {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return this.http.get<EnumModel[]>(`${protocol}//localhost:${port}/api/Enum/interests`, {
      headers: this.getHeaders()
    });
  }

  updateProfile(request: UpdateProfileRequest): Observable<ProfileResponse<string>> {
    return this.http.put<ProfileResponse<string>>(this.baseUrl, request, {
      headers: this.getHeaders()
    });
  }

  uploadAvatar(file: File): Observable<ProfileResponse<string>> {
    const formData = new FormData();
    formData.append('file', file, file.name);

    return this.http.post<ProfileResponse<string>>(`${this.baseUrl}/avatar`, formData, {
      headers: this.getHeaders()
    });
  }

  uploadBanner(file: File): Observable<ProfileResponse<string>> {
    const formData = new FormData();
    formData.append('file', file, file.name);

    return this.http.post<ProfileResponse<string>>(`${this.baseUrl}/banner`, formData, {
      headers: this.getHeaders()
    });
  }

  getCommunityCategories(): Observable<EnumModel[]> {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5050';
    return this.http.get<EnumModel[]>(`${protocol}//localhost:${port}/api/Enum/community-categories`, {
      headers: this.getHeaders()
    });
  }

  deleteAccount(): Observable<ProfileResponse<string>> {
    return this.http.delete<ProfileResponse<string>>(`${this.baseUrl}/delete-user`, {
      headers: this.getHeaders()
    });
  }

  getPublicProfile(userId: string): Observable<ProfileResponse<UserProfile>> {
    return this.http.get<ProfileResponse<any>>(`${this.baseUrl}/${userId}`, {
      headers: this.getHeaders()
    }).pipe(
      map(res => {
        if (res.succeeded && res.data) {
          const d = res.data;
          const normalized: UserProfile = {
            ...d,
            firstName:      d.firstName      || d.name    || '',
            lastName:       d.lastName       || d.surname || '',
            followersCount: d.followersCount ?? d.followerCount ?? 0,
            followingCount: d.followingCount ?? 0,
            notesCount:     d.notesCount     ?? 0,
            likesCount:     d.likesCount     ?? 0,
            university:     d.university     || d.universityName  || undefined,
            department:     d.department     || d.departmentName  || undefined,
            interests:      (d.interestNames && d.interestNames.length ? d.interestNames : d.interests) || [],
            badges:         d.badges         || [],
            recentNotes:    d.recentNotes    || [],
            upcomingEvents: d.upcomingEvents || [],
            communities:    d.communities    || [],
            totalContributions: d.totalContributions ?? 0,
            contributionHistory: d.contributionHistory || [],
          };
          return { ...res, data: normalized };
        }
        return res as ProfileResponse<UserProfile>;
      })
    );
  }

  getDefaultAvatars(): Observable<ProfileResponse<string[]>> {
    return this.http.get<ProfileResponse<string[]>>(`${this.baseUrl}/default-avatars`, {
      headers: this.getHeaders()
    });
  }

  setDefaultAvatar(avatarUrl: string): Observable<ProfileResponse<string>> {
    return this.http.post<ProfileResponse<string>>(`${this.baseUrl}/set-default-avatar`, { avatarUrl }, {
      headers: this.getHeaders()
    });
  }

  getDefaultBanners(): Observable<ProfileResponse<string[]>> {
    return this.http.get<ProfileResponse<string[]>>(`${this.baseUrl}/default-banners`, {
      headers: this.getHeaders()
    });
  }

  setDefaultBanner(bannerUrl: string): Observable<ProfileResponse<string>> {
    return this.http.post<ProfileResponse<string>>(`${this.baseUrl}/set-default-banner`, { bannerUrl }, {
      headers: this.getHeaders()
    });
  }
}
