import { Component, OnInit } from '@angular/core';
import { AdminApiService, AdminDashboardStats } from '../../../core/services/admin-api.service';

@Component({
  selector: 'app-admin-dashboard',
  standalone: false,
  templateUrl: './admin-dashboard.component.html',
  styleUrls: ['./admin-dashboard.component.css']
})
export class AdminDashboardComponent implements OnInit {
  stats: AdminDashboardStats | null = null;
  isLoading = true;
  errorMessage = '';

  constructor(private adminApi: AdminApiService) {}

  ngOnInit(): void {
    this.loadStats();
  }

  loadStats(): void {
    this.isLoading = true;
    this.errorMessage = '';
    this.adminApi.getDashboardStats().subscribe({
      next: res => {
        if (res.succeeded && res.data) {
          this.stats = res.data;
        } else {
          this.errorMessage = res.message || 'İstatistikler yüklenemedi.';
        }
        this.isLoading = false;
      },
      error: err => {
        this.errorMessage = err.error?.message || 'İstatistikler alınırken sunucu hatası oluştu.';
        this.isLoading = false;
      }
    });
  }
}
