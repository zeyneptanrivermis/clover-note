import { Component, OnInit, OnDestroy } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { Subject, debounceTime, distinctUntilChanged } from 'rxjs';
import { CommunityService, CommunityCategoryOption } from '../community.service';
import { AuthService } from '../../auth/auth.service';
import { FollowService, UserSearchResultDto } from '../../../core/services/follow.service';
import { PostService, PostDto, PostCommentDto, CreatePostDto, PostType } from '../../../core/services/post.service';
import { NoteService, NoteListItem } from '../../../core/services/note.service';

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

  activeTab: 'posts' | 'about' | 'members' | 'story' = 'posts';

  // Posts
  posts: PostDto[] = [];
  postsLoading = false;
  postsPage = 1;
  postsHasMore = false;
  postsLoadingMore = false;

  // Post compose
  showPostCompose = false;
  newPostTitle = '';
  newPostContent = '';
  newPostType: PostType = 1;
  newPollQuestion = '';
  newPollOptions: string[] = ['', ''];
  newPollMultiple = false;
  isCreatingPost = false;
  
  // Note attachment
  myNotes: NoteListItem[] = [];
  selectedNote: NoteListItem | null = null;
  showNotePicker = false;
  isLoadingNotes = false;

  // Post detail / comments
  activePost: PostDto | null = null;
  postComments: PostCommentDto[] = [];
  commentsLoading = false;
  commentDraft = '';
  replyToComment: PostCommentDto | null = null;
  submittingComment = false;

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

  // Post edit
  editingPost: PostDto | null = null;
  editPostTitle = '';
  editPostContent = '';
  isSavingPost = false;
  editPostError = '';

  // Community Rules
  rules: { id?: string; ruleName: string; ruleDescription: string; displayOrder?: number }[] = [];
  rulesLoading = false;
  showRulesEditor = false;
  editRules: { ruleName: string; ruleDescription: string }[] = [];
  isSavingRules = false;
  rulesError = '';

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
    private followService: FollowService,
    private postService: PostService,
    private noteService: NoteService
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
        this.loadPosts();
        this.loadRules();
      },
      error: () => {
        this.isLoading = false;
      }
    });
  }

  // ── Posts ──────────────────────────────────────────────────────────────────

  loadPosts(loadMore = false): void {
    if (loadMore) {
      if (this.postsLoadingMore || !this.postsHasMore) return;
      this.postsPage++;
      this.postsLoadingMore = true;
    } else {
      this.postsPage = 1;
      this.postsLoading = true;
    }

    this.postService.getCommunityPosts(this.communityId, this.postsPage).subscribe({
      next: (items) => {
        this.posts = loadMore ? [...this.posts, ...items] : items;
        this.postsHasMore = items.length >= 20;
        this.postsLoading = false;
        this.postsLoadingMore = false;
      },
      error: () => {
        this.postsLoading = false;
        this.postsLoadingMore = false;
      }
    });
  }

  openPostCompose(): void {
    this.showPostCompose = true;
    this.newPostTitle = '';
    this.newPostContent = '';
    this.newPostType = 1;
    this.newPollQuestion = '';
    this.newPollOptions = ['', ''];
    this.newPollMultiple = false;
    this.selectedNote = null;
    this.showNotePicker = false;
  }

  toggleNotePicker(): void {
    this.showNotePicker = !this.showNotePicker;
    if (this.showNotePicker && this.myNotes.length === 0) {
      this.loadMyNotes();
    }
  }

  loadMyNotes(): void {
    this.isLoadingNotes = true;
    this.noteService.getMyNotes().subscribe({
      next: (res) => {
        this.myNotes = res.data ?? [];
        this.isLoadingNotes = false;
      },
      error: () => { this.isLoadingNotes = false; }
    });
  }

  attachNote(note: NoteListItem): void {
    this.selectedNote = note;
    this.showNotePicker = false;
  }

  removeAttachedNote(): void {
    this.selectedNote = null;
  }

  closePostCompose(): void {
    this.showPostCompose = false;
  }

  addPollOption(): void {
    if (this.newPollOptions.length < 6) this.newPollOptions.push('');
  }

  removePollOption(i: number): void {
    if (this.newPollOptions.length > 2) this.newPollOptions.splice(i, 1);
  }

  submitPost(): void {
    if (!this.newPostTitle.trim() || this.isCreatingPost) return;
    if (this.newPostType === 1 && !this.newPostContent.trim() && !this.selectedNote) return;
    if (this.newPostType === 2) {
      if (!this.newPollQuestion.trim()) return;
      if (this.newPollOptions.filter(o => o.trim()).length < 2) return;
    }

    const dto: CreatePostDto = {
      title: this.newPostTitle.trim(),
      content: this.newPostType === 1 ? this.newPostContent.trim() : undefined,
      communityId: this.communityId,
      postType: this.newPostType,
      linkedNoteId: this.selectedNote?.id,
      poll: this.newPostType === 2 ? {
        question: this.newPollQuestion.trim(),
        isMultipleChoice: this.newPollMultiple,
        options: this.newPollOptions.filter(o => o.trim())
      } : undefined
    };

    this.isCreatingPost = true;
    this.postService.create(dto).subscribe({
      next: (post) => {
        this.posts.unshift(post);
        this.isCreatingPost = false;
        this.showPostCompose = false;
        this.selectedNote = null;
      },
      error: () => { this.isCreatingPost = false; }
    });
  }

  togglePostLike(post: PostDto): void {
    this.postService.toggleLike(post.id).subscribe({
      next: () => {
        post.isLikedByMe = !post.isLikedByMe;
        post.likeCount += post.isLikedByMe ? 1 : -1;
      }
    });
  }

  deletePost(post: PostDto): void {
    this.postService.delete(post.id).subscribe({
      next: () => {
        this.posts = this.posts.filter(p => p.id !== post.id);
        if (this.activePost?.id === post.id) this.activePost = null;
      }
    });
  }

  openEditPost(post: PostDto): void {
    this.editingPost = post;
    this.editPostTitle = post.title;
    this.editPostContent = post.content || '';
    this.editPostError = '';
  }

  closeEditPost(): void {
    this.editingPost = null;
  }

  saveEditPost(): void {
    if (!this.editingPost || !this.editPostTitle.trim() || this.isSavingPost) return;
    this.isSavingPost = true;
    this.editPostError = '';
    this.postService.update(this.editingPost.id, { title: this.editPostTitle.trim(), content: this.editPostContent.trim() || undefined }).subscribe({
      next: (updated) => {
        const idx = this.posts.findIndex(p => p.id === updated.id);
        if (idx !== -1) this.posts[idx] = { ...this.posts[idx], ...updated };
        if (this.activePost?.id === updated.id) this.activePost = { ...this.activePost, ...updated };
        this.isSavingPost = false;
        this.editingPost = null;
      },
      error: (err) => {
        this.isSavingPost = false;
        this.editPostError = err?.error?.message || 'Failed to save changes.';
      }
    });
  }

  pinPost(post: PostDto): void {
    const action = post.isPinned ? this.postService.unpin(post.id) : this.postService.pin(post.id);
    action.subscribe({ next: () => { post.isPinned = !post.isPinned; } });
  }

  openPost(post: PostDto): void {
    this.activePost = post;
    this.commentDraft = '';
    this.replyToComment = null;
    this.loadComments(post.id);
  }

  closePost(): void {
    this.activePost = null;
    this.postComments = [];
  }

  loadComments(postId: string): void {
    this.commentsLoading = true;
    this.postService.getComments(postId).subscribe({
      next: (comments) => {
        this.postComments = comments;
        this.commentsLoading = false;
      },
      error: () => { this.commentsLoading = false; }
    });
  }

  submitComment(): void {
    if (!this.activePost || !this.commentDraft.trim() || this.submittingComment) return;
    this.submittingComment = true;
    this.postService.addComment(this.activePost.id, {
      content: this.commentDraft.trim(),
      parentCommentId: this.replyToComment?.id
    }).subscribe({
      next: (comment) => {
        if (this.replyToComment) {
          const parent = this.postComments.find(c => c.id === this.replyToComment!.id);
          if (parent) parent.replies = [...(parent.replies || []), comment];
        } else {
          this.postComments.push(comment);
        }
        this.activePost!.commentCount++;
        this.commentDraft = '';
        this.replyToComment = null;
        this.submittingComment = false;
      },
      error: () => { this.submittingComment = false; }
    });
  }

  setReplyTo(comment: PostCommentDto): void {
    this.replyToComment = comment;
  }

  cancelReply(): void {
    this.replyToComment = null;
  }

  toggleCommentLike(comment: PostCommentDto): void {
    this.postService.toggleCommentLike(comment.id).subscribe({
      next: () => {
        comment.isLikedByMe = !comment.isLikedByMe;
        comment.likeCount += comment.isLikedByMe ? 1 : -1;
      }
    });
  }

  voteOnPoll(post: PostDto, optionId: string): void {
    if (!post.poll || post.poll.isExpired) return;
    const dto = { optionIds: [optionId] };
    this.postService.vote(post.id, dto).subscribe({
      next: (updatedPoll) => {
        post.poll = updatedPoll;
        if (this.activePost?.id === post.id) this.activePost = { ...this.activePost, poll: updatedPoll };
      }
    });
  }

  getAuthorAvatar(authorName?: string, authorAvatarUrl?: string): string {
    if (authorAvatarUrl) return authorAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(authorName || 'U')}&background=10B981&color=fff&size=40`;
  }

  formatPostDate(dateStr: string): string {
    const d = new Date(dateStr);
    const diff = Math.floor((Date.now() - d.getTime()) / 1000);
    if (diff < 60) return 'just now';
    if (diff < 3600) return `${Math.floor(diff / 60)}m ago`;
    if (diff < 86400) return `${Math.floor(diff / 3600)}h ago`;
    if (diff < 604800) return `${Math.floor(diff / 86400)}d ago`;
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
  }

  loadRules() {
    this.rulesLoading = true;
    this.communityService.getRules(this.communityId).subscribe({
      next: (res: any) => {
        this.rules = Array.isArray(res) ? res : (res?.data ?? []);
        this.rulesLoading = false;
      },
      error: () => { this.rulesLoading = false; }
    });
  }

  openRulesEditor() {
    this.editRules = this.rules.map(r => ({ ruleName: r.ruleName, ruleDescription: r.ruleDescription }));
    if (this.editRules.length === 0) this.editRules.push({ ruleName: '', ruleDescription: '' });
    this.rulesError = '';
    this.showRulesEditor = true;
  }

  addEditRule() {
    if (this.editRules.length < 5) this.editRules.push({ ruleName: '', ruleDescription: '' });
  }

  removeEditRule(i: number) {
    if (this.editRules.length > 1) this.editRules.splice(i, 1);
  }

  saveRules() {
    const valid = this.editRules.filter(r => r.ruleName.trim() && r.ruleDescription.trim());
    if (valid.length === 0) { this.rulesError = 'At least one rule is required.'; return; }
    this.isSavingRules = true;
    this.rulesError = '';
    this.communityService.updateRules(this.communityId, valid).subscribe({
      next: () => {
        this.isSavingRules = false;
        this.showRulesEditor = false;
        this.loadRules();
      },
      error: (err: any) => {
        this.isSavingRules = false;
        this.rulesError = err?.error?.message || 'Failed to save rules.';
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
