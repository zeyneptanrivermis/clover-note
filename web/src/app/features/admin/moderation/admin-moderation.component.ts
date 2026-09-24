import { Component, OnInit } from '@angular/core';
import { AdminApiService, AdminReportItem } from '../../../core/services/admin-api.service';

@Component({
  selector: 'app-admin-moderation',
  standalone: false,
  templateUrl: './admin-moderation.component.html',
  styleUrls: ['./admin-moderation.component.css']
})
export class AdminModerationComponent implements OnInit {
  reports: AdminReportItem[] = [];
  isLoading = true;
  errorMessage = '';
  successToast = '';

  filterType: 'all' | 'post' | 'comment' = 'all';

  // Manual deletion controls
  manualDeleteType: 'post' | 'community' | 'note' = 'post';
  manualDeleteId = '';
  manualDeleteReason = '';
  isProcessingManualDelete = false;

  constructor(private adminApi: AdminApiService) {}

  ngOnInit(): void {
    this.loadReports();
  }

  loadReports(): void {
    this.isLoading = true;
    this.errorMessage = '';

    this.adminApi.getPendingReports(1, 50).subscribe({
      next: res => {
        if (res.succeeded) {
          this.reports = res.data || [];
        } else {
          this.errorMessage = res.message || 'Şikayet kuyruğu yüklenemedi.';
        }
        this.isLoading = false;
      },
      error: err => {
        this.errorMessage = err.error?.message || 'Şikayetler alınırken sunucu hatası oluştu.';
        this.isLoading = false;
      }
    });
  }

  get filteredReports(): AdminReportItem[] {
    if (this.filterType === 'all') return this.reports;
    if (this.filterType === 'post') return this.reports.filter(r => r.reportType.toLowerCase() === 'post');
    if (this.filterType === 'comment') return this.reports.filter(r => r.reportType.toLowerCase() === 'comment');
    return this.reports;
  }

  dismissReport(report: AdminReportItem): void {
    this.adminApi.resolveReport(report.reportId, false, 'Yönetici tarafından reddedildi / uygunsuz bulunmadı').subscribe({
      next: res => {
        if (res.succeeded) {
          this.reports = this.reports.filter(r => r.reportId !== report.reportId);
          this.showToast('Şikayet reddedildi.');
        } else {
          alert(res.message || 'İşlem gerçekleştirilemedi.');
        }
      },
      error: err => {
        alert(err.error?.message || 'İşlem sırasında hata oluştu.');
      }
    });
  }

  deleteAndResolve(report: AdminReportItem): void {
    if (!confirm('Bu içeriği platformdan silmek ve şikayeti çözümlemek istediğinize emin misiniz?')) {
      return;
    }

    this.adminApi.resolveReport(report.reportId, true, 'Kural ihlali nedeniyle içerik silindi').subscribe({
      next: res => {
        if (res.succeeded) {
          this.reports = this.reports.filter(r => r.reportId !== report.reportId);
          this.showToast('İçerik başarıyla kaldırıldı ve şikayet çözümlendi.');
        } else {
          alert(res.message || 'İşlem gerçekleştirilemedi.');
        }
      },
      error: err => {
        alert(err.error?.message || 'İçerik silinirken hata oluştu.');
      }
    });
  }

  executeManualDelete(): void {
    if (!this.manualDeleteId.trim()) {
      alert('Lütfen silinecek varlığın ID (GUID) bilgisini giriniz.');
      return;
    }

    if (!confirm(`Bu ${this.manualDeleteType.toUpperCase()} kaydını doğrudan silmek istediğinize emin misiniz?`)) {
      return;
    }

    this.isProcessingManualDelete = true;
    const id = this.manualDeleteId.trim();
    const reason = this.manualDeleteReason.trim() || undefined;

    let obs;
    if (this.manualDeleteType === 'post') obs = this.adminApi.deletePost(id, reason);
    else if (this.manualDeleteType === 'community') obs = this.adminApi.deleteCommunity(id, reason);
    else obs = this.adminApi.deleteNote(id, reason);

    obs.subscribe({
      next: res => {
        this.isProcessingManualDelete = false;
        if (res.succeeded) {
          this.showToast(`${this.manualDeleteType.toUpperCase()} başarıyla kaldırıldı.`);
          this.manualDeleteId = '';
          this.manualDeleteReason = '';
        } else {
          alert(res.message || 'Silme işlemi gerçekleştirilemedi.');
        }
      },
      error: err => {
        this.isProcessingManualDelete = false;
        alert(err.error?.message || 'Silme sırasında hata oluştu (ID bulunamamış olabilir).');
      }
    });
  }

  private showToast(msg: string): void {
    this.successToast = msg;
    setTimeout(() => {
      this.successToast = '';
    }, 4000);
  }
}
