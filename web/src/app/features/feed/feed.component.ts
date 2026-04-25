import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { forkJoin, of } from 'rxjs';
import { catchError } from 'rxjs/operators';
import { AuthService } from '../auth/auth.service';
import { FollowService } from '../../core/services/follow.service';
import { NoteService, NoteListItem } from '../../core/services/note.service';

@Component({
  selector: 'app-feed',
  standalone: false,
  templateUrl: './feed.component.html',
  styleUrl: './feed.component.css'
})
export class FeedComponent implements OnInit {
  notes: NoteListItem[] = [];
  isLoading = true;
  followingCount = 0;

  constructor(
    private authService: AuthService,
    private followService: FollowService,
    private noteService: NoteService,
    private router: Router
  ) {}

  ngOnInit(): void {
    const userId = this.authService.getUserId();
    if (!userId) { this.isLoading = false; return; }

    this.followService.getFollowing(userId).subscribe({
      next: (res) => {
        const following = res.data ?? [];
        this.followingCount = following.length;

        if (following.length === 0) { this.isLoading = false; return; }

        const requests = following.map(u =>
          this.noteService.getNotesByUser(u.userId).pipe(catchError(() => of(null)))
        );

        forkJoin(requests).subscribe({
          next: (results) => {
            const all: NoteListItem[] = [];
            results.forEach(res => {
              if (res?.succeeded && res.data) all.push(...res.data);
            });
            this.notes = all.sort((a, b) =>
              new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
            );
            this.isLoading = false;
          },
          error: () => { this.isLoading = false; }
        });
      },
      error: () => { this.isLoading = false; }
    });
  }

  openNote(note: NoteListItem): void {
    this.router.navigate(['/notes', note.id]);
  }

  toggleLike(event: Event, note: NoteListItem): void {
    event.stopPropagation();
    this.noteService.toggleLike(note.id).subscribe({
      next: () => {
        note.isLikedByMe = !note.isLikedByMe;
        note.likeCount += note.isLikedByMe ? 1 : -1;
      }
    });
  }

  getCreatorAvatar(note: NoteListItem): string {
    if (note.creatorAvatarUrl) return note.creatorAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(note.creatorName || 'U')}&background=10B981&color=fff&size=40`;
  }

  formatDate(dateStr: string): string {
    const d = new Date(dateStr);
    const now = new Date();
    const diff = Math.floor((now.getTime() - d.getTime()) / 1000);
    if (diff < 60) return 'just now';
    if (diff < 3600) return `${Math.floor(diff / 60)}m ago`;
    if (diff < 86400) return `${Math.floor(diff / 3600)}h ago`;
    if (diff < 604800) return `${Math.floor(diff / 86400)}d ago`;
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
  }

  getFileTypeLabel(note: NoteListItem): string {
    const type = note.fileType || '';
    if (type.includes('pdf')) return 'PDF';
    if (type.startsWith('image/')) return type.split('/')[1].toUpperCase();
    return type.split('/')[1]?.toUpperCase() || 'FILE';
  }
}
