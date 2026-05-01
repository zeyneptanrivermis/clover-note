import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { AuthService } from '../../features/auth/auth.service';

export interface ContributionDay {
  date: string;
  count: number;
}

export interface ContributionStreakDto {
  currentStreak: number;
  bestStreak: number;
  todayCount: number;
  history: ContributionDay[];
}

export interface ApiResponse<T> {
  succeeded: boolean;
  data: T;
}

@Injectable({
  providedIn: 'root'
})
export class ContributionService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api/Contribution`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  getStreak(days: number = 90): Observable<ContributionStreakDto> {
    const params = new HttpParams().set('days', days.toString());
    return this.http.get<ApiResponse<ContributionStreakDto>>(`${this.baseUrl}/streak`, {
      headers: this.getHeaders(),
      params
    }).pipe(map(res => res.data));
  }

  getUserStreak(userId: string, days: number = 90): Observable<ContributionStreakDto> {
    const params = new HttpParams().set('days', days.toString());
    return this.http.get<ApiResponse<ContributionStreakDto>>(`${this.baseUrl}/${userId}/streak`, {
      headers: this.getHeaders(),
      params
    }).pipe(map(res => res.data));
  }
}
