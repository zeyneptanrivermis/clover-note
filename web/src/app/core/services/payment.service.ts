import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { AuthService } from '../../features/auth/auth.service';

export interface ResourcePricing {
  id: string;
  resourceType: number; // 0=Note, 1=Repository
  resourceId: string;
  stripePriceId: string;
  stripeProductId: string;
  unitAmount: number;
  currency: string;
  isActive: boolean;
  formattedPrice: string;
}

export interface SetPricingRequest {
  resourceType: number;
  resourceId: string;
  unitAmount: number;
  currency: string;
}

export interface CheckoutSession {
  checkoutUrl: string;
  sessionId: string;
}

export interface PaidAccess {
  id: string;
  resourceType: number;
  resourceId: string;
  status: number; // 0=Purchased, 1=Granted, 2=Refunded
  amountPaid?: number;
  currency?: string;
  grantedAt: string;
  resourceTitle?: string;
}

export interface PaymentResponse<T> {
  succeeded: boolean;
  message: string;
  data: T;
}

export const RESOURCE_TYPE = { Note: 0, Repository: 1 } as const;

@Injectable({ providedIn: 'root' })
export class PaymentService {
  private get baseUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api/v1/Payment`;
  }

  constructor(private http: HttpClient, private authService: AuthService) {}

  private getHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({ Authorization: `Bearer ${token}` });
  }

  getPricing(resourceType: number, resourceId: string): Observable<PaymentResponse<ResourcePricing | null>> {
    return this.http.get<PaymentResponse<ResourcePricing | null>>(
      `${this.baseUrl}/get-pricing?type=${resourceType}&resourceId=${resourceId}`,
      { headers: this.getHeaders() }
    );
  }

  setPricing(dto: SetPricingRequest): Observable<PaymentResponse<ResourcePricing>> {
    return this.http.post<PaymentResponse<ResourcePricing>>(
      `${this.baseUrl}/set-pricing`,
      dto,
      { headers: this.getHeaders() }
    );
  }

  deactivatePricing(resourceType: number, resourceId: string): Observable<PaymentResponse<any>> {
    return this.http.post<PaymentResponse<any>>(
      `${this.baseUrl}/deactivate-pricing?type=${resourceType}&resourceId=${resourceId}`,
      {},
      { headers: this.getHeaders() }
    );
  }

  createCheckoutSession(
    resourceType: number,
    resourceId: string,
    successUrl: string,
    cancelUrl: string
  ): Observable<PaymentResponse<CheckoutSession>> {
    const params = `type=${resourceType}&resourceId=${resourceId}&successUrl=${encodeURIComponent(successUrl)}&cancelUrl=${encodeURIComponent(cancelUrl)}`;
    return this.http.post<PaymentResponse<CheckoutSession>>(
      `${this.baseUrl}/create-checkout-session?${params}`,
      {},
      { headers: this.getHeaders() }
    );
  }

  verifySession(sessionId: string): Observable<PaymentResponse<any>> {
    return this.http.post<PaymentResponse<any>>(
      `${this.baseUrl}/verify-session?sessionId=${sessionId}`,
      {},
      { headers: this.getHeaders() }
    );
  }

  getMyAccessList(): Observable<PaymentResponse<PaidAccess[]>> {
    return this.http.get<PaymentResponse<PaidAccess[]>>(
      `${this.baseUrl}/my-access-list`,
      { headers: this.getHeaders() }
    );
  }

  getResourceAccessList(resourceType: number, resourceId: string): Observable<PaymentResponse<PaidAccess[]>> {
    return this.http.get<PaymentResponse<PaidAccess[]>>(
      `${this.baseUrl}/resource-access-list?type=${resourceType}&resourceId=${resourceId}`,
      { headers: this.getHeaders() }
    );
  }

  grantAccess(resourceType: number, resourceId: string, targetUserId: string): Observable<PaymentResponse<any>> {
    return this.http.post<PaymentResponse<any>>(
      `${this.baseUrl}/grant-access`,
      { resourceType, resourceId, targetUserId },
      { headers: this.getHeaders() }
    );
  }

  revokeAccess(accessId: string): Observable<PaymentResponse<any>> {
    return this.http.delete<PaymentResponse<any>>(
      `${this.baseUrl}/revoke-access/${accessId}`,
      { headers: this.getHeaders() }
    );
  }

  formatPrice(unitAmount: number, currency: string): string {
    return `${(unitAmount / 100).toFixed(2)} ${currency.toUpperCase()}`;
  }
}
