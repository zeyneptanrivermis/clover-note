import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { NoteService, NoteListItem } from '../../../core/services/note.service';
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
