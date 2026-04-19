import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { NoteService, NoteListItem } from '../../../core/services/note.service';
import { PaymentService, ResourcePricing, RESOURCE_TYPE } from '../../../core/services/payment.service';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { AuthService } from '../../auth/auth.service';

@Component({
  selector: 'app-note-detail',
  templateUrl: './note-detail.component.html',
  standalone: false
})
export class NoteDetailComponent implements OnInit {
  noteId: string = '';
  note: NoteListItem | null = null;
  isLoading = true;
  safeUrl: SafeResourceUrl | null = null;

  // Paywall
  isStartingCheckout = false;

  // Set Pricing (for owner)
  showOwnerPricingModal = false;
  ownerPricingForm = { stripePriceId: '', stripeProductId: '', amountTry: '', currency: 'try' };
  isLoadingOwnerPricing = false;
  isSavingOwnerPricing = false;
  ownerPricingError = '';
  ownerPricingSuccess = '';
  currentOwnerPricing: ResourcePricing | null = null;

  // Comments
  comments: any[] = [];
  isLoadingComments = false;
  newCommentContent = '';
  isSubmittingComment = false;
  currentUserId: string | null = null;

  constructor(
    private route: ActivatedRoute,
    private router: Router,
    private noteService: NoteService,
    private paymentService: PaymentService,
    private sanitizer: DomSanitizer,
    private http: HttpClient,
    private authService: AuthService
  ) {}

  ngOnInit(): void {
    this.currentUserId = this.authService.getUserId();
    this.route.params.subscribe(params => {
      this.noteId = params['id'];
      if (this.noteId) {
        this.loadNote();
        this.loadComments();
      }
    });
  }

  loadNote() {
    this.isLoading = true;
    this.noteService.getNoteById(this.noteId).subscribe({
      next: (data) => {
        this.note = data;
        if (data.fileUrl) {
          this.safeUrl = this.sanitizer.bypassSecurityTrustResourceUrl(data.fileUrl);
        }
        this.isLoading = false;
        this.noteService.recordView(this.noteId).subscribe();
      },
      error: () => {
        this.isLoading = false;
        this.router.navigate(['/notes']);
      }
    });
  }

  get isOwner(): boolean {
    return !!this.currentUserId && !!this.note && this.note.creatorId === this.currentUserId;
  }

  startCheckout(): void {
    if (!this.note) return;
    this.isStartingCheckout = true;
    const successUrl = `${window.location.origin}/notes/purchases?success=true`;
    const cancelUrl = window.location.href;

    this.paymentService.createCheckoutSession(RESOURCE_TYPE.Note, this.note.id, successUrl, cancelUrl).subscribe({
      next: (res) => {
        this.isStartingCheckout = false;
        if (res.succeeded && res.data?.checkoutUrl) {
          window.location.href = res.data.checkoutUrl;
        }
      },
      error: () => { this.isStartingCheckout = false; }
    });
  }

  openOwnerPricingModal(): void {
    if (!this.note) return;
    this.ownerPricingError = '';
    this.ownerPricingSuccess = '';
    this.ownerPricingForm = { stripePriceId: '', stripeProductId: '', amountTry: '', currency: 'try' };
    this.currentOwnerPricing = null;
    this.isLoadingOwnerPricing = true;
    this.showOwnerPricingModal = true;

    this.paymentService.getPricing(RESOURCE_TYPE.Note, this.note.id).subscribe({
      next: (res) => {
        this.isLoadingOwnerPricing = false;
        if (res.succeeded && res.data) {
          this.currentOwnerPricing = res.data;
          this.ownerPricingForm.stripePriceId = res.data.stripePriceId;
          this.ownerPricingForm.stripeProductId = res.data.stripeProductId;
          this.ownerPricingForm.amountTry = (res.data.unitAmount / 100).toFixed(2);
          this.ownerPricingForm.currency = res.data.currency;
        }
      },
      error: () => { this.isLoadingOwnerPricing = false; }
    });
  }

  closeOwnerPricingModal(): void {
    this.showOwnerPricingModal = false;
  }

  saveOwnerPricing(): void {
    if (!this.note) return;
    const amount = parseFloat(this.ownerPricingForm.amountTry);
    if (!this.ownerPricingForm.stripePriceId || !this.ownerPricingForm.stripeProductId || isNaN(amount) || amount <= 0) {
      this.ownerPricingError = 'Tüm alanları doldurun.';
      return;
    }
    this.isSavingOwnerPricing = true;
    this.ownerPricingError = '';

    this.paymentService.setPricing({
      resourceType: RESOURCE_TYPE.Note,
      resourceId: this.note.id,
      stripePriceId: this.ownerPricingForm.stripePriceId,
      stripeProductId: this.ownerPricingForm.stripeProductId,
      unitAmount: Math.round(amount * 100),
      currency: this.ownerPricingForm.currency
    }).subscribe({
      next: (res) => {
        this.isSavingOwnerPricing = false;
        if (res.succeeded) {
          this.ownerPricingSuccess = 'Fiyatlandırma kaydedildi!';
          this.currentOwnerPricing = res.data;
          this.note!.isPaid = true;
          setTimeout(() => this.closeOwnerPricingModal(), 1200);
        } else {
          this.ownerPricingError = res.message || 'Kaydedilemedi.';
        }
      },
      error: (err) => {
        this.isSavingOwnerPricing = false;
        this.ownerPricingError = err.error?.message || 'Bir hata oluştu.';
      }
    });
  }

  deactivateOwnerPricing(): void {
    if (!this.note) return;
    if (!confirm('Fiyatlandırmayı kaldırmak istiyor musunuz?')) return;
    this.isSavingOwnerPricing = true;
    this.paymentService.deactivatePricing(RESOURCE_TYPE.Note, this.note.id).subscribe({
      next: (res) => {
        this.isSavingOwnerPricing = false;
        if (res.succeeded) {
          this.ownerPricingSuccess = 'Fiyatlandırma kaldırıldı.';
          this.currentOwnerPricing = null;
          this.note!.isPaid = false;
          setTimeout(() => this.closeOwnerPricingModal(), 1200);
        }
      },
      error: () => { this.isSavingOwnerPricing = false; }
    });
  }

  // =========================
  // 🔹 COMMENTS LOGIC
  // =========================

  private get commentUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api/notes/${this.noteId}/comments`;
  }

  private getHeaders() {
    const token = this.authService.getToken();
    return { headers: new HttpHeaders({ Authorization: `Bearer ${token}` }) };
  }

  loadComments() {
    this.isLoadingComments = true;
    this.http.get<any[]>(this.commentUrl, this.getHeaders()).subscribe({
      next: (res) => {
        this.comments = res;
        this.isLoadingComments = false;
      },
      error: () => this.isLoadingComments = false
    });
  }

  submitComment() {
    if (!this.newCommentContent.trim()) return;
    this.isSubmittingComment = true;
    
    this.http.post(this.commentUrl, { content: this.newCommentContent }, this.getHeaders()).subscribe({
      next: (res: any) => {
        this.comments.push(res);
        this.newCommentContent = '';
        this.isSubmittingComment = false;
      },
      error: () => this.isSubmittingComment = false
    });
  }

  deleteComment(commentId: string) {
    if (!confirm('Are you sure?')) return;
    this.http.delete(`${this.commentUrl}/${commentId}`, this.getHeaders()).subscribe({
      next: () => {
        this.comments = this.comments.filter(c => c.id !== commentId);
      }
    });
  }

  // =========================
  // 🔹 INTERACTIONS
  // =========================

  toggleLike() {
    if (!this.note) return;
    this.noteService.toggleLike(this.note.id).subscribe({
      next: (res: any) => {
        this.note!.isLikedByMe = !this.note!.isLikedByMe;
        this.note!.likeCount = res.count;
      }
    });
  }

  isPdf(): boolean {
    return this.note?.fileType === 'application/pdf' || this.note?.fileUrl?.toLowerCase().includes('.pdf') || false;
  }

  isImage(): boolean {
    return this.note?.fileType?.startsWith('image/') || /\.(png|jpg|jpeg|gif|webp)/i.test(this.note?.fileUrl || '') || false;
  }

  formatDate(dateStr: any): string {
    return new Date(dateStr).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
  }

  getUserAvatar(comment: any): string {
    if (comment.userAvatarUrl) return comment.userAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(comment.userName)}&background=10B981&color=fff&size=40`;
  }
}
