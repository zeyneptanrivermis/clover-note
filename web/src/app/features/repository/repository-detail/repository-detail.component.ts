import { Component, OnInit, OnDestroy } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { RepositoryService } from '../repository.service';
import { NoteService } from '../../../core/services/note.service';
import { FollowService, UserSearchResultDto } from '../../../core/services/follow.service';
import { AuthService } from '../../auth/auth.service';
import { PaymentService, PaidAccess } from '../../../core/services/payment.service';
import { SearchService } from '../../../core/services/search.service';
import { Subject, debounceTime, distinctUntilChanged } from 'rxjs';

@Component({
  selector: 'app-repository-detail',
  templateUrl: './repository-detail.component.html',
  standalone: false
})
export class RepositoryDetailComponent implements OnInit, OnDestroy {
  repositoryId: string = '';
  repo: any = null;
  notes: any[] = [];
  members: any[] = [];
  currentUserId: string = '';
  isLoading = true;
  isLoadingNotes = false;
  isLoadingMembers = false;
  notMember = false;

  // Modals
  showUpdateModal = false;
  updateData = { name: '', description: '', visibility: 1, color: '' };

  readonly colorOptions = [
    { value: '', label: 'Default', bg: 'bg-green-500' },
    { value: '#6366f1', label: 'Indigo', bg: 'bg-green-500' },
    { value: '#8b5cf6', label: 'Violet', bg: 'bg-violet-500' },
    { value: '#ec4899', label: 'Pink', bg: 'bg-pink-500' },
    { value: '#f59e0b', label: 'Amber', bg: 'bg-amber-500' },
    { value: '#ef4444', label: 'Red', bg: 'bg-red-500' },
    { value: '#3b82f6', label: 'Blue', bg: 'bg-blue-500' },
    { value: '#14b8a6', label: 'Teal', bg: 'bg-teal-500' },
    { value: '#64748b', label: 'Slate', bg: 'bg-slate-500' },
  ];
  isUpdating = false;

  showLeaveRepoModal = false;
  isLeaving = false;

  isDeletingRepo = false;
  showDeleteRepoModal = false;
  showAttachNoteModal = false;
  availableNotes: any[] = [];
  isAttaching = false;
  deleteRepoError = '';

  showInviteModal = false;
  isSendingInvite = false;
  inviteSearchQuery = '';
  inviteSearchResults: UserSearchResultDto[] = [];
  isSearchingUsers = false;
  selectedRoleForInvite = 1; // Default to Member
  inviteMessage = '';
  private inviteSearchSubject = new Subject<string>();

  // Access management
  showAccessPanel = false;
  accessList: PaidAccess[] = [];
  isLoadingAccess = false;
  isGrantingAccess = false;
  isRevokingAccess: string | null = null;
  grantUserQuery = '';
  grantUserResults: any[] = [];
  isSearchingGrantUser = false;

  constructor(
    private route: ActivatedRoute,
    private router: Router,
    private repoService: RepositoryService,
    private noteService: NoteService,
    private followService: FollowService,
    private authService: AuthService,
    private paymentService: PaymentService,
    private searchService: SearchService
  ) {
    this.currentUserId = this.authService.getUserId() || '';
  }

  ngOnInit(): void {
    this.route.params.subscribe(params => {
      this.repositoryId = params['id'];
      if (this.repositoryId) {
        this.loadDetails();
      }
    });

    this.route.queryParams.subscribe(params => {
      if (params['invite'] === 'true') {
        setTimeout(() => this.openInviteModal(), 600);
      }
    });

    this.inviteSearchSubject.pipe(
      debounceTime(300),
      distinctUntilChanged()
    ).subscribe(query => {
      if (query.length >= 2) {
        this.searchUsersForInvite(query);
      } else {
        this.inviteSearchResults = [];
      }
    });
  }

  ngOnDestroy(): void {
    this.inviteSearchSubject.complete();
  }

  loadDetails() {
    this.isLoading = true;
    this.repoService.getRepository(this.repositoryId).subscribe({
      next: (res) => {
        this.repo = res;
        this.updateData = {
          name: res.name,
          description: res.description,
          visibility: res.visibility,
          color: res.color || ''
        };
        this.isLoading = false;
        this.loadNotes(res.id);
        this.loadMembers(res.id);
      },
      error: () => {
        this.isLoading = false;
        this.router.navigate(['/repository']);
      }
    });
  }

  loadNotes(repoId: string) {
    this.isLoadingNotes = true;
    this.notMember = false;
    this.noteService.getNotesByRepository(repoId).subscribe({
      next: (res) => {
        this.notes = res.data || [];
        this.isLoadingNotes = false;
      },
      error: (err) => {
        this.isLoadingNotes = false;
        if (err.status === 403 || err.status === 401) {
          this.notMember = true;
        }
      }
    });
  }

  loadMembers(repoId: string) {
    this.isLoadingMembers = true;
    this.repoService.getRepositoryMembers(repoId).subscribe({
      next: (res) => {
        this.members = res;
        this.isLoadingMembers = false;
      },
      error: () => this.isLoadingMembers = false
    });
  }

  // Permissions helper
  private findCurrentMember(): any | null {
    if (!this.members || !this.currentUserId) return null;
    return this.members.find(m =>
      m.userId === this.currentUserId || m.identityId === this.currentUserId
    ) ?? null;
  }

  canManageRepo(): boolean {
    const member = this.findCurrentMember();
    return !!(member && (member.role === 4 || member.role === 3));
  }

  isOwner(): boolean {
    const member = this.findCurrentMember();
    return !!(member && member.role === 4);
  }

  // Repository Actions
  openUpdateModal() {
    this.showUpdateModal = true;
  }

  closeUpdateModal() {
    this.showUpdateModal = false;
  }

  submitUpdate() {
    this.isUpdating = true;
    this.repoService.updateRepository(this.repositoryId, this.updateData).subscribe({
      next: () => {
        this.isUpdating = false;
        this.showUpdateModal = false;
        this.loadDetails();
      },
      error: () => this.isUpdating = false
    });
  }

  confirmDelete() {
    this.isDeletingRepo = true;
    this.repoService.deleteRepository(this.repositoryId).subscribe({
      next: () => {
        this.isDeletingRepo = false;
        this.router.navigate(['/repository']);
      },
      error: () => {
        this.isDeletingRepo = false;
        this.deleteRepoError = 'Failed to delete repository.';
      }
    });
  }

  updateMemberRole(userId: string, newRole: number) {
    if (!this.repo) return;
    this.repoService.updateMemberRole(this.repo.id, userId, { role: newRole }).subscribe({
      next: () => {
        this.loadMembers(this.repo.id);
      }
    });
  }

  removeMember(userId: string) {
    if (!this.repo || !confirm('Are you sure you want to remove this member?')) return;
    this.repoService.removeMember(this.repo.id, userId).subscribe({
      next: () => {
        this.loadMembers(this.repo.id);
      }
    });
  }

  leaveRepo() {
    if (!this.repo || !confirm('Are you sure you want to leave this repository?')) return;
    this.repoService.leaveRepository(this.repo.id).subscribe({
      next: () => {
        this.router.navigate(['/repository']);
      }
    });
  }

  getRoleName(role: number): string {
    switch (role) {
      case 1: return 'Member';
      case 2: return 'Contributor';
      case 3: return 'Admin';
      case 4: return 'Owner';
      default: return 'Participant';
    }
  }

  getMemberAvatar(member: any): string {
    if (member.avatarUrl && !member.avatarUrl.includes('clovernote.blob.core.windows.net')) {
      return member.avatarUrl;
    }
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(member.fullName || member.userName)}&background=10B981&color=fff&size=40`;
  }

  openInviteModal() {
    this.showInviteModal = true;
    this.inviteSearchQuery = '';
    this.inviteSearchResults = [];
    this.inviteMessage = '';
  }

  closeInviteModal() {
    this.showInviteModal = false;
  }

  onInviteSearchChange() {
    this.inviteSearchSubject.next(this.inviteSearchQuery);
  }

  searchUsersForInvite(query: string) {
    this.isSearchingUsers = true;
    this.followService.searchUsers(query).subscribe({
      next: (res) => {
        const memberIds = new Set(this.members.map(m => m.userId));
        this.inviteSearchResults = (res.data || []).filter(u => !memberIds.has(u.id) && u.id !== this.currentUserId);
        this.isSearchingUsers = false;
      },
      error: () => {
        this.isSearchingUsers = false;
      }
    });
  }

  sendInvite(user: UserSearchResultDto) {
    if (!this.repo) return;
    this.isSendingInvite = true;
    const payload = {
      repositoryId: this.repo.id,
      invitedUserName: user.userName,
      role: Number(this.selectedRoleForInvite)
    };

    this.repoService.createInvitation(payload).subscribe({
      next: () => {
        this.isSendingInvite = false;
        this.inviteMessage = `Invitation sent to ${user.fullName || user.userName}`;
        this.inviteSearchResults = this.inviteSearchResults.filter(u => u.id !== user.id);
        setTimeout(() => this.inviteMessage = '', 3000);
      },
      error: (err) => {
        this.isSendingInvite = false;
        alert(err.error?.message || 'Failed to send invitation');
      }
    });
  }

  // =========================
  // 🔹 NOTE ATTACHMENT
  // =========================

  openAttachNoteModal() {
    this.showAttachNoteModal = true;
    this.loadAvailableNotes();
  }

  loadAvailableNotes() {
    this.noteService.getMyNotes().subscribe({
      next: (res) => {
        const currentNoteIds = this.notes.map(n => n.id);
        const allNotes = res.data || [];
        this.availableNotes = allNotes.filter((n: any) => !currentNoteIds.includes(n.id));
      }
    });
  }

  attachNote(noteId: string) {
    this.isAttaching = true;
    this.repoService.addNoteToRepository(this.repositoryId, noteId).subscribe({
      next: () => {
        this.isAttaching = false;
        this.showAttachNoteModal = false;
        this.loadNotes(this.repositoryId);
      },
      error: () => {
        this.isAttaching = false;
      }
    });
  }

  goToNewNote() {
    this.router.navigate(['/notes'], { queryParams: { repositoryId: this.repositoryId } });
  }

  // =========================
  // ACCESS MANAGEMENT
  // =========================

  openAccessPanel(): void {
    this.showAccessPanel = true;
    if (this.accessList.length === 0) this.loadAccessList();
  }

  loadAccessList(): void {
    if (!this.repo) return;
    this.isLoadingAccess = true;
    this.paymentService.getResourceAccessList(1, this.repo.id).subscribe({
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
    if (!this.repo || this.isGrantingAccess) return;
    this.isGrantingAccess = true;
    this.paymentService.grantAccess(1, this.repo.id, userId).subscribe({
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

  formatDate(dateStr: any): string {
    return new Date(dateStr).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
  }
}