import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { PaymentService, PaidAccess, RESOURCE_TYPE } from '../../../core/services/payment.service';

@Component({
  selector: 'app-purchases',
  templateUrl: './purchases.component.html',
  standalone: false
})
export class PurchasesComponent implements OnInit {
  items: PaidAccess[] = [];
  isLoading = true;
  isVerifying = false;
  toast: { type: 'success' | 'error', message: string } | null = null;

  readonly STATUS_LABELS: Record<number, string> = { 0: 'Satın Alındı', 1: 'Hediye Edildi', 2: 'İade Edildi' };
  readonly TYPE_LABELS: Record<number, string> = { 0: 'Not', 1: 'Depo' };
  readonly RESOURCE_TYPE = RESOURCE_TYPE;

  constructor(
    private paymentService: PaymentService,
    private route: ActivatedRoute,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.route.queryParams.subscribe(params => {
      const sessionId = params['session_id'];
      if (params['success'] === 'true' && sessionId) {
        this.isVerifying = true;
        this.paymentService.verifySession(sessionId).subscribe({
          next: (res) => {
            this.isVerifying = false;
            this.showToast('success', 'Ödeme başarılı! Erişiminiz aktif edildi.');
            this.load();
            this.router.navigate([], { queryParams: {}, replaceUrl: true });
          },
          error: () => {
            this.isVerifying = false;
            this.showToast('error', 'Ödeme doğrulanamadı. Lütfen tekrar deneyin.');
            this.load();
          }
        });
      } else if (params['success'] === 'true') {
        this.showToast('success', 'Ödeme başarılı!');
        this.load();
      } else {
        this.load();
      }
    });
  }

  showToast(type: 'success' | 'error', message: string): void {
    this.toast = { type, message };
    setTimeout(() => this.toast = null, 4000);
  }

  load(): void {
    this.isLoading = true;
    this.paymentService.getMyAccessList().subscribe({
      next: (res) => {
        this.items = res.succeeded ? res.data : [];
        this.isLoading = false;
      },
      error: () => { this.isLoading = false; }
    });
  }

  openResource(item: PaidAccess): void {
    if (item.resourceType === RESOURCE_TYPE.Note) {
      this.router.navigate(['/notes', item.resourceId]);
    } else {
      this.router.navigate(['/repository', item.resourceId]);
    }
  }

  formatDate(dateStr: string): string {
    return new Date(dateStr).toLocaleDateString('tr-TR', { day: 'numeric', month: 'long', year: 'numeric' });
  }

  formatAmount(amount: number | undefined, currency: string | undefined): string {
    if (!amount || !currency) return '';
    return `${(amount / 100).toFixed(2)} ${currency.toUpperCase()}`;
  }
}
