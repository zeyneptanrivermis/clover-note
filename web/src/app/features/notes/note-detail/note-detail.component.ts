import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { NoteService, NoteListItem } from '../../../core/services/note.service';
import { PaymentService, ResourcePricing, RESOURCE_TYPE } from '../../../core/services/payment.service';
import { CollectionService, CollectionDto } from '../../../core/services/collection.service';
import { SearchService } from '../../../core/services/search.service';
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
  ownerPricingForm = { amountTry: '', currency: 'try' };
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
  replyToComment: any = null;
  currentUserId: string | null = null;

  // Bookmark
  isBookmarked = false;
  isTogglingBookmark = false;

  // Access management (owner only)
  showAccessPanel = false;
  accessList: any[] = [];
  isLoadingAccess = false;
  grantUserQuery = '';
  grantUserResults: any[] = [];
  isSearchingGrantUser = false;
  isGrantingAccess = false;
  isRevokingAccess: string | null = null;

  // Collections
  showCollectionPicker = false;
  collections: CollectionDto[] = [];
  isLoadingCollections = false;
  addingToCollection: string | null = null;

  constructor(
    private route: ActivatedRoute,
    private router: Router,
    private noteService: NoteService,
    private paymentService: PaymentService,
    private collectionService: CollectionService,
    private searchService: SearchService,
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
        this.loadBookmarkStatus();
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
    const successUrl = `${window.location.origin}/notes/purchases?success=true&session_id={CHECKOUT_SESSION_ID}`;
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
    this.ownerPricingForm = { amountTry: '', currency: 'try' };
    this.currentOwnerPricing = null;
    this.isLoadingOwnerPricing = true;
    this.showOwnerPricingModal = true;

    this.paymentService.getPricing(RESOURCE_TYPE.Note, this.note.id).subscribe({
      next: (res) => {
        this.isLoadingOwnerPricing = false;
        if (res.succeeded && res.data) {
          this.currentOwnerPricing = res.data;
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
    if (isNaN(amount) || amount <= 0) {
      this.ownerPricingError = 'Geçerli bir tutar girin.';
      return;
    }
    this.isSavingOwnerPricing = true;
    this.ownerPricingError = '';

    this.paymentService.setPricing({
      resourceType: RESOURCE_TYPE.Note,
      resourceId: this.note.id,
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
        this.comments = this.buildCommentTree(res);
        this.isLoadingComments = false;
      },
      error: () => this.isLoadingComments = false
    });
  }

  private findTopLevelParent(commentId: string): any {
    for (const c of this.comments) {
      if (c.id === commentId) return c;
      if (c.replies?.some((r: any) => r.id === commentId)) return c;
    }
    return null;
  }

  private buildCommentTree(flat: any[]): any[] {
    const map = new Map<string, any>();
    flat.forEach(c => map.set(c.id, { ...c, replies: [] }));
    const roots: any[] = [];
    map.forEach(c => {
      if (c.parentCommentId) {
        const parent = map.get(c.parentCommentId);
        if (parent) parent.replies.push(c);
        else roots.push(c);
      } else {
        roots.push(c);
      }
    });
    return roots;
  }

  submitComment() {
    if (!this.newCommentContent.trim()) return;
    this.isSubmittingComment = true;
    const body: any = { content: this.newCommentContent };
    if (this.replyToComment) body.parentCommentId = this.replyToComment.id;

    this.http.post(this.commentUrl, body, this.getHeaders()).subscribe({
      next: (res: any) => {
        if (this.replyToComment) {
          const topLevelParent = this.findTopLevelParent(this.replyToComment.id);
          if (topLevelParent) {
            topLevelParent.replies = [...(topLevelParent.replies ?? []), { ...res, replies: [] }];
          }
          this.replyToComment = null;
        } else {
          this.comments.push({ ...res, replies: [] });
        }
        this.newCommentContent = '';
        this.isSubmittingComment = false;
      },
      error: () => this.isSubmittingComment = false
    });
  }

  setReplyTo(comment: any): void {
    this.replyToComment = comment;
    this.newCommentContent = '';
  }

  cancelReply(): void {
    this.replyToComment = null;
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
  // 🔹 BOOKMARK LOGIC
  // =========================

  private get bookmarkUrl(): string {
    const protocol = window.location.protocol;
    const port = protocol === 'https:' ? '9001' : '5000';
    return `${protocol}//localhost:${port}/api/notebookmark`;
  }

  loadBookmarkStatus(): void {
    this.http.get<{ isBookmarked: boolean }>(`${this.bookmarkUrl}/${this.noteId}/status`, this.getHeaders()).subscribe({
      next: (res) => { this.isBookmarked = res.isBookmarked; },
      error: () => {}
    });
  }

  toggleBookmark(): void {
    if (this.isTogglingBookmark) return;
    this.isTogglingBookmark = true;
    const req$ = this.isBookmarked
      ? this.http.delete(`${this.bookmarkUrl}/${this.noteId}`, this.getHeaders())
      : this.http.post(`${this.bookmarkUrl}/${this.noteId}`, {}, this.getHeaders());

    req$.subscribe({
      next: () => {
        this.isBookmarked = !this.isBookmarked;
        this.isTogglingBookmark = false;
      },
      error: () => { this.isTogglingBookmark = false; }
    });
  }

  // =========================
  // 🔹 COLLECTIONS
  // =========================

  openCollectionPicker(): void {
    this.showCollectionPicker = true;
    if (this.collections.length === 0) {
      this.isLoadingCollections = true;
      this.collectionService.getMyCollections().subscribe({
        next: (res) => { this.collections = res; this.isLoadingCollections = false; },
        error: () => { this.isLoadingCollections = false; }
      });
    }
  }

  addToCollection(col: CollectionDto): void {
    if (this.addingToCollection) return;
    this.addingToCollection = col.id;
    this.collectionService.addNote(col.id, this.noteId).subscribe({
      next: () => {
        this.addingToCollection = null;
        this.showCollectionPicker = false;
        col.noteCount++;
      },
      error: () => { this.addingToCollection = null; }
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

  // =========================
  // 🔹 ACCESS MANAGEMENT
  // =========================

  openAccessPanel(): void {
    this.showAccessPanel = true;
    if (this.accessList.length === 0) this.loadAccessList();
  }

  loadAccessList(): void {
    if (!this.note) return;
    this.isLoadingAccess = true;
    this.paymentService.getResourceAccessList(0, this.note.id).subscribe({
      next: (res) => { this.accessList = res.data ?? []; this.isLoadingAccess = false; },
      error: () => { this.isLoadingAccess = false; }
    });
  }

  searchGrantUser(): void {
    if (!this.grantUserQuery.trim()) { this.grantUserResults = []; return; }
    this.isSearchingGrantUser = true;
    this.searchService.searchUsers(this.grantUserQuery, 1, 8).subscribe({
      next: (users) => { this.grantUserResults = users; this.isSearchingGrantUser = false; },
      error: () => { this.isSearchingGrantUser = false; }
    });
  }

  grantAccess(userId: string): void {
    if (!this.note || this.isGrantingAccess) return;
    this.isGrantingAccess = true;
    this.paymentService.grantAccess(0, this.note.id, userId).subscribe({
      next: () => {
        this.isGrantingAccess = false;
        this.grantUserQuery = '';
        this.grantUserResults = [];
        this.loadAccessList();
      },
      error: () => { this.isGrantingAccess = false; }
    });
  }

  revokeAccess(accessId: string): void {
    if (this.isRevokingAccess) return;
    this.isRevokingAccess = accessId;
    this.paymentService.revokeAccess(accessId).subscribe({
      next: () => {
        this.accessList = this.accessList.filter(a => a.id !== accessId);
        this.isRevokingAccess = null;
      },
      error: () => { this.isRevokingAccess = null; }
    });
  }

  getAccessStatusLabel(status: number): string {
    return status === 0 ? 'Purchased' : status === 1 ? 'Granted' : 'Refunded';
  }

  getAccessStatusClass(status: number): string {
    return status === 0 ? 'bg-blue-50 text-blue-600' : status === 1 ? 'bg-green-50 text-green-600' : 'bg-slate-50 text-slate-400';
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
