import { Component, OnInit, OnDestroy } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { Subject, debounceTime, distinctUntilChanged } from 'rxjs';
import { CommunityService, CommunityCategoryOption } from '../community.service';
import { AuthService } from '../../auth/auth.service';
import { FollowService, UserSearchResultDto } from '../../../core/services/follow.service';

@Component({
  selector: 'app-community-detail',
  templateUrl: './community-detail.component.html',
  standalone: false
})
export class CommunityDetailComponent implements OnInit, OnDestroy {
  communityId = '';
  community: any = null;
  members: any[] = [];
  isLoading = true;
  isLoadingMembers = false;
  currentUserId = '';

  activeTab: 'about' | 'members' | 'story' = 'about';

  // Story modal
  showStoryModal = false;
  storyUrl = '';
  isSavingStory = false;
  storyError = '';

  // Invite modal
  showInviteModal = false;
  isSendingInvite = false;
  inviteSearchQuery = '';
  inviteSearchResults: UserSearchResultDto[] = [];
  isSearchingUsers = false;
  selectedRoleForInvite = 1;
  inviteMessage = '';
  private inviteSearchSubject = new Subject<string>();

  // Settings dropdown
  showSettingsMenu = false;

  toggleSettingsMenu() { this.showSettingsMenu = !this.showSettingsMenu; }
  closeSettingsMenu() { this.showSettingsMenu = false; }

  // Edit modal
  showEditModal = false;
  editData: { name: string; description: string; category: number | null; visibility: number; avatarUrl: string; bannerUrl: string } = {
    name: '', description: '', category: null, visibility: 1, avatarUrl: '', bannerUrl: ''
  };
  isUploadingAvatar = false;
  isUploadingBanner = false;
  isUpdating = false;
  editError = '';

  categories: CommunityCategoryOption[] = [];

  // Leave/Delete
  isLeaving = false;
  isDeleting = false;
  showDeleteModal = false;
  showLeaveModal = false;

  // Role labels
  roleLabels: Record<number, string> = {
    1: 'Member',
    2: 'Moderator',
    3: 'Admin',
    4: 'Owner'
  };

  constructor(
    private route: ActivatedRoute,
    public router: Router,
    private communityService: CommunityService,
    private authService: AuthService,
    private followService: FollowService
  ) {
    this.currentUserId = this.authService.getUserId() || '';
  }

  ngOnInit(): void {
    this.route.params.subscribe(params => {
      this.communityId = params['id'];
      if (this.communityId) {
        this.loadCommunity();
      }
    });

    this.inviteSearchSubject.pipe(
      debounceTime(350),
      distinctUntilChanged()
    ).subscribe(q => this.performInviteSearch(q));

    this.communityService.getCategories().subscribe({
      next: (res: any) => {
        this.categories = Array.isArray(res) ? res : (res?.data ?? []);
      },
      error: () => { this.categories = []; }
    });
  }

  categoryName(idOrName: number | string | null | undefined): string {
    if (idOrName == null || idOrName === '') return '';
    if (typeof idOrName === 'number') {
      return this.categories.find(c => c.id === idOrName)?.name ?? '';
    }
    const asNum = parseInt(idOrName, 10);
    if (!isNaN(asNum)) {
      const match = this.categories.find(c => c.id === asNum);
      if (match) return match.name;
    }
    const matchByName = this.categories.find(c => c.name === idOrName || c.name.replace(/\s+/g, '') === idOrName);
    return matchByName ? matchByName.name : String(idOrName);
  }

  ngOnDestroy(): void {
    this.inviteSearchSubject.complete();
  }

  loadCommunity() {
    this.isLoading = true;
    this.communityService.getById(this.communityId).subscribe({
      next: (res: any) => {
        this.isLoading = false;
        this.community = res?.data ?? res;
        this.loadMembers();
      },
      error: () => {
        this.isLoading = false;
      }
    });
  }

  loadMembers() {
    this.isLoadingMembers = true;
    this.communityService.getMembers(this.communityId).subscribe({
      next: (res: any) => {
        this.isLoadingMembers = false;
        this.members = Array.isArray(res) ? res : (res?.data ?? []);
      },
      error: () => {
        this.isLoadingMembers = false;
        this.members = [];
      }
    });
  }

  get currentMember(): any | null {
    return this.members.find(m =>
      m.userId === this.currentUserId || m.user?.identityId === this.currentUserId
    ) ?? null;
  }

  get currentRole(): number {
    return this.currentMember?.role ?? 0;
  }

  get isOwner(): boolean {
    return this.currentRole >= 4;
  }

  get isAdmin(): boolean {
    return this.currentRole >= 3;
  }

  get isMember(): boolean {
    return !!this.currentMember || this.community?.isJoined;
  }

  join() {
    this.communityService.join(this.communityId).subscribe({
      next: () => {
        if (this.community) {
          this.community.isJoined = true;
          this.community.memberCount = (this.community.memberCount || 0) + 1;
        }
        this.loadMembers();
      },
      error: () => {}
    });
  }

  openLeaveModal() { this.showLeaveModal = true; }
  closeLeaveModal() { this.showLeaveModal = false; }

  confirmLeave() {
    this.isLeaving = true;
    this.communityService.leave(this.communityId).subscribe({
      next: () => {
        this.router.navigate(['/community']);
      },
      error: () => { this.isLeaving = false; }
    });
  }

  openDeleteModal() { this.showDeleteModal = true; }
  closeDeleteModal() { this.showDeleteModal = false; }

  confirmDelete() {
    this.isDeleting = true;
    this.communityService.delete(this.communityId).subscribe({
      next: () => {
        this.router.navigate(['/community']);
      },
      error: () => { this.isDeleting = false; }
    });
  }

  // Edit
  openEditModal() {
    let categoryId: number | null = null;
    if (typeof this.community?.categoryId === 'number') {
      categoryId = this.community.categoryId;
    } else if (typeof this.community?.category === 'number') {
      categoryId = this.community.category;
    } else if (this.community?.category) {
      const fromName = this.categories.find(
        c => c.name === this.community.category || c.name.replace(/\s+/g, '') === this.community.category
      );
      categoryId = fromName?.id ?? null;
    }

    this.editData = {
      name: this.community?.name ?? '',
      description: this.community?.description ?? '',
      category: categoryId,
      visibility: this.community?.visibility === 'Private' || this.community?.visibility === 2 ? 2 : 1,
      avatarUrl: this.community?.avatarUrl ?? '',
      bannerUrl: this.community?.bannerUrl ?? ''
    };
    this.editError = '';
    this.showEditModal = true;
  }

  closeEditModal() { this.showEditModal = false; }

  onAvatarFileChange(event: Event) {
    const file = (event.target as HTMLInputElement).files?.[0];
    if (!file) return;
    this.isUploadingAvatar = true;
    this.communityService.uploadImage(file).subscribe({
      next: (res: any) => {
        this.isUploadingAvatar = false;
        this.editData.avatarUrl = res?.data ?? res;
      },
      error: () => { this.isUploadingAvatar = false; }
    });
  }

  onBannerFileChange(event: Event) {
    const file = (event.target as HTMLInputElement).files?.[0];
    if (!file) return;
    this.isUploadingBanner = true;
    this.communityService.uploadImage(file).subscribe({
      next: (res: any) => {
        this.isUploadingBanner = false;
        this.editData.bannerUrl = res?.data ?? res;
      },
      error: () => { this.isUploadingBanner = false; }
    });
  }

  saveEdit() {
    this.isUpdating = true;
    this.editError = '';
    this.communityService.update(this.communityId, this.editData).subscribe({
      next: () => {
        this.isUpdating = false;
        this.showEditModal = false;
        this.loadCommunity();
      },
      error: (err: any) => {
        this.isUpdating = false;
        this.editError = err.error?.message || 'Failed to update community.';
      }
    });
  }

  // Story
  openStoryModal() {
    this.storyUrl = this.community?.storyUrl ?? '';
    this.storyError = '';
    this.showStoryModal = true;
  }

  closeStoryModal() { this.showStoryModal = false; }

  saveStory() {
    if (!this.storyUrl.trim()) return;
    this.isSavingStory = true;
    this.storyError = '';
    this.communityService.updateStory(this.communityId, this.storyUrl).subscribe({
      next: () => {
        this.isSavingStory = false;
        if (this.community) this.community.storyUrl = this.storyUrl;
        this.showStoryModal = false;
      },
      error: (err: any) => {
        this.isSavingStory = false;
        this.storyError = err.error?.message || 'Failed to update story.';
      }
    });
  }

  // Invite
  openInviteModal() {
    this.inviteSearchQuery = '';
    this.inviteSearchResults = [];
    this.inviteMessage = '';
    this.selectedRoleForInvite = 1;
    this.showInviteModal = true;
  }

  closeInviteModal() { this.showInviteModal = false; }

  onInviteSearchInput() {
    if (this.inviteSearchQuery.trim().length >= 2) {
      this.isSearchingUsers = true;
      this.inviteSearchSubject.next(this.inviteSearchQuery.trim());
    } else {
      this.inviteSearchResults = [];
    }
  }

  private performInviteSearch(q: string) {
    const memberIds = new Set(this.members.map(m => m.userId));
    this.followService.searchUsers(q).subscribe({
      next: (res: any) => {
        this.isSearchingUsers = false;
        const all: UserSearchResultDto[] = Array.isArray(res) ? res : (res?.data ?? []);
        this.inviteSearchResults = all.filter(u => !memberIds.has(u.id) && u.id !== this.currentUserId);
      },
      error: () => { this.isSearchingUsers = false; }
    });
  }

  sendInvite(user: UserSearchResultDto) {
    this.isSendingInvite = true;
    this.communityService.invite(this.communityId, user.id, this.selectedRoleForInvite).subscribe({
      next: () => {
        this.isSendingInvite = false;
        this.inviteMessage = `Invitation sent to ${user.userName}!`;
        this.inviteSearchResults = this.inviteSearchResults.filter(u => u.id !== user.id);
        setTimeout(() => { this.inviteMessage = ''; }, 3000);
      },
      error: (err: any) => {
        this.isSendingInvite = false;
        this.inviteMessage = err.error?.message || 'Failed to send invitation.';
      }
    });
  }

  // Member actions
  changeMemberRole(member: any, newRole: number) {
    this.communityService.changeMemberRole(this.communityId, member.userId, newRole).subscribe({
      next: () => { member.role = newRole; },
      error: () => {}
    });
  }

  removeMember(member: any) {
    this.communityService.removeMember(this.communityId, member.userId).subscribe({
      next: () => {
        this.members = this.members.filter(m => m.userId !== member.userId);
        if (this.community) this.community.memberCount = Math.max(0, (this.community.memberCount || 1) - 1);
      },
      error: () => {}
    });
  }

  banMember(member: any) {
    const reason = prompt('Ban reason:');
    if (reason === null) return;
    this.communityService.banMember(this.communityId, member.userId, reason).subscribe({
      next: () => { member.isBanned = true; },
      error: () => {}
    });
  }

  unbanMember(member: any) {
    this.communityService.unbanMember(this.communityId, member.userId).subscribe({
      next: () => { member.isBanned = false; },
      error: () => {}
    });
  }

  goBack() {
    this.router.navigate(['/community']);
  }

  getMemberName(member: any): string {
    if (member.user?.name) {
      const full = `${member.user.name} ${member.user.surname || ''}`.trim();
      return full;
    }
    return member.user?.userName || member.userId;
  }

  getMemberAvatar(member: any): string {
    const url = member.user?.profile?.avatarUrl ?? member.user?.avatarUrl;
    if (url && !url.includes('clovernote.blob.core.windows.net')) return url;
    const name = this.getMemberName(member);
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=10B981&color=fff&size=40`;
  }

  hasStory(): boolean {
    return !!this.community?.storyUrl;
  }
}
