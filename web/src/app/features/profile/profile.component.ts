import { Component, OnInit } from '@angular/core';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { ProfileService, UserProfile, EnumModel } from '../../core/services/profile.service';
import { FollowService } from '../../core/services/follow.service';
import { MessagingService } from '../../core/services/messaging.service';
import { RepositoryService } from '../repository/repository.service';
import { NoteService, NoteListItem } from '../../core/services/note.service';
import { CommunityService } from '../community/community.service';
import { PostService, PostDto, PostType, PostCommentDto } from '../../core/services/post.service';
import { CollectionService, CollectionDto, CollectionNoteDto } from '../../core/services/collection.service';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { AuthService } from '../auth/auth.service';
import { ContributionService, ContributionStreakDto } from '../../core/services/contribution.service';
import { ToastService } from '../../core/services/toast.service';

@Component({
  selector: 'app-profile',
  standalone: false,
  templateUrl: './profile.component.html',
  styleUrl: './profile.component.css'
})
export class ProfileComponent implements OnInit {

  profile: UserProfile | null = null;
  targetUserId: string | null = null;
  isOwnProfile = true;
  private currentUserId: string | undefined;
  followStatus: string = 'None';
  isLoading = true;
  isSaving = false;
  errorMessage = '';
  successMessage = '';
  heatmapCells: { classes: string; count: number; date: string }[] = [];
  streakData: ContributionStreakDto | null = null;

  activeTab: 'overview' | 'repositories' | 'notes' | 'liked' | 'communities' | 'posts' = 'overview';

  userPosts: PostDto[] = [];
  isLoadingPosts = false;

  showPostCompose = false;
  newPostTitle = '';
  newPostContent = '';
  newPostType: PostType = 1;
  newPollQuestion = '';
  newPollOptions: string[] = ['', ''];
  newPollMultiple = false;
  isCreatingPost = false;
  postComposeError = '';

  // Post actions
  likingPostId: string | null = null;
  activePostMenu: string | null = null;
  editingPost: PostDto | null = null;
  editTitle = '';
  editContent = '';
  isSavingEdit = false;
  editError = '';

  // Inline comments
  expandedPostId: string | null = null;
  postComments: { [postId: string]: PostCommentDto[] } = {};
  commentsLoading: { [postId: string]: boolean } = {};
  newCommentText: { [postId: string]: string } = {};
  submittingComment: { [postId: string]: boolean } = {};
  
  // Note Attachment
  linkedNoteId: string | null = null;
  selectedNote: NoteListItem | null = null;
  showNotePicker = false;
  myNotes: NoteListItem[] = [];
  isLoadingNotesList = false;

  activityLog: { type: string; title: string; timestamp: string }[] = [];

  userRepos: any[] = [];
  isLoadingRepos = false;

  likedNotes: any[] = [];
  isLoadingLiked = false;

  joinedCommunities: any[] = [];
  isLoadingCommunities = false;

  // Modal State
  isModalOpen = false;
  editForm!: FormGroup;

  selectedAvatarFile: File | null = null;
  avatarPreviewUrl: string | null = null;
  hasAvatarError = false;

  isUploadingBanner = false;
  hasBannerError = false;
  bannerErrorMessage = '';

  defaultAvatars: string[] = [];
  showDefaultAvatarPicker = false;
  selectedDefaultAvatar: string | null = null;

  universities: EnumModel[] = [];
  departments: EnumModel[] = [];
  availableInterests: EnumModel[] = [];
  selectedInterests: number[] = [];
  isPrivate: boolean = false;

  showFollowersModal = false;
  showFollowingModal = false;
  followersList: any[] = [];
  followingList: any[] = [];
  isLoadingFollowers = false;
  isLoadingFollowing = false;

  // Note preview
  previewNote: NoteListItem | null = null;
  isLoadingPreview = false;
  safePreviewUrl: SafeResourceUrl | null = null;

  // User notes (loaded from API)
  userNotes: any[] = [];
  isLoadingNotes = false;

  get avatarUrl(): string {
    if (this.profile?.avatarUrl && !this.profile.avatarUrl.includes('clovernote.blob.core.windows.net')) {
      return this.profile.avatarUrl;
    }
    const name = `${this.profile?.firstName || 'U'} ${this.profile?.lastName || ''}`;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=10B981&color=fff&size=128`;
  }

  get fullName(): string {
    return `${this.profile?.firstName || ''} ${this.profile?.lastName || ''}`.trim() || 'User';
  }

  get initials(): string {
    if (!this.profile) return 'U';
    return ((this.profile.firstName?.[0] || '') + (this.profile.lastName?.[0] || '')).toUpperCase() || 'U';
  }

  get interestNames(): string[] {
    if (!this.profile?.interests?.length) return [];
    return this.profile.interests.map(interest => {
      // If already a formatted name (non-numeric string), use as-is
      if (typeof interest === 'string' && !/^\d+$/.test(interest)) {
        return interest;
      }
      const id = typeof interest === 'number' ? interest : parseInt(interest as any, 10);
      if (!isNaN(id)) {
        const found = this.availableInterests.find(i => i.id === id);
        return found ? found.name : String(interest);
      }
      return String(interest);
    });
  }

  get universityName(): string | undefined {
    if (!this.profile?.university) return undefined;
    const match = this.universities.find(u => u.id.toString() === this.profile?.university?.toString());
    return match ? match.name : this.profile.university;
  }

  get departmentName(): string | undefined {
    if (!this.profile?.department) return undefined;
    const match = this.departments.find(d => d.id.toString() === this.profile?.department?.toString());
    return match ? match.name : this.profile.department;
  }

  onAvatarError(): void {
    this.hasAvatarError = true;
  }

  onBannerError(): void {
    this.hasBannerError = true;
  }

  triggerBannerUpload(): void {
    if (!this.isOwnProfile || this.isUploadingBanner) return;
    document.getElementById('bannerFileInput')?.click();
  }

  onBannerFileSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    const file = input.files?.[0];
    if (!file) return;

    if (!file.type.startsWith('image/')) {
      this.bannerErrorMessage = 'Please select an image file.';
      return;
    }

    this.isUploadingBanner = true;
    this.bannerErrorMessage = '';
    this.hasBannerError = false;

    this.profileService.uploadBanner(file).subscribe({
      next: (res) => {
        this.isUploadingBanner = false;
        if (res.succeeded && res.data && this.profile) {
          this.profile = { ...this.profile, bannerUrl: res.data };
        } else {
          this.bannerErrorMessage = res.message || 'Failed to upload banner.';
        }
        input.value = '';
      },
      error: () => {
        this.isUploadingBanner = false;
        this.bannerErrorMessage = 'Failed to upload banner.';
        input.value = '';
      }
    });
  }

  openingDm = false;

  constructor(
    private profileService: ProfileService,
    private followService: FollowService,
    private messagingService: MessagingService,
    private repoService: RepositoryService,
    private noteService: NoteService,
    private communityService: CommunityService,
    private postService: PostService,
    private collectionService: CollectionService,
    private authService: AuthService,
    private http: HttpClient,
    private sanitizer: DomSanitizer,
    private route: ActivatedRoute,
    public router: Router,
    private fb: FormBuilder,
    private contributionService: ContributionService,
    private toastService: ToastService
  ) {}

  openDirectMessage(): void {
    if (!this.targetUserId || this.openingDm) return;
    this.openingDm = true;
    this.messagingService.getOrCreateDirect(this.targetUserId).subscribe({
      next: (conv) => {
        this.openingDm = false;
        this.router.navigate(['/messages', conv.id]);
      },
      error: () => { this.openingDm = false; }
    });
  }

  ngOnInit(): void {
    this.heatmapCells = Array(364).fill(0).map(() => ({ classes: 'bg-slate-100', count: 0, date: '' }));
    this.initForm();
    this.subscribeToProfile();
    this.loadEnums();
    this.loadActivityLog();

    this.route.queryParamMap.subscribe(qp => {
      const tab = qp.get('tab');
      if (tab && ['overview','repositories','notes','liked','communities','posts'].includes(tab)) {
        this.activeTab = tab as any;
      }
    });

    this.route.paramMap.subscribe(params => {
      this.targetUserId = params.get('id');
      if (this.targetUserId) {
        this.isOwnProfile = false;
        this.loadProfile();
        this.loadFollowStatus();
      } else {
        this.isOwnProfile = true;
        this.loadProfile();
        this.loadMyNotes();
        this.loadMyRepos();
        this.loadLikedNotes();
        this.loadJoinedCommunities();
        this.loadMyPosts();
      }
    });
  }

  loadEnums(): void {
    this.profileService.getUniversities().subscribe({
      next: (res) => this.universities = res,
      error: (err) => console.error('Failed to load universities', err)
    });
    this.profileService.getDepartments().subscribe({
      next: (res) => this.departments = res,
      error: (err) => console.error('Failed to load departments', err)
    });
    this.profileService.getInterests().subscribe({
      next: (res) => this.availableInterests = res,
      error: (err) => console.error('Failed to load interests', err)
    });
    this.profileService.getDefaultAvatars().subscribe({
      next: (res) => { if (res.succeeded) this.defaultAvatars = res.data; },
      error: () => {}
    });
  }

  subscribeToProfile(): void {
    this.profileService.userProfile$.subscribe(p => {
      if (p) {
        this.currentUserId = p.id;
        if (this.isOwnProfile) {
          this.profile = p;
          this.generateHeatmap();
        }
      }
    });
  }

  initForm(): void {
    this.editForm = this.fb.group({
      firstName: ['', Validators.required],
      lastName: ['', Validators.required],
      bio: ['', Validators.maxLength(300)],
      avatarUrl: [''],
      university: [null],
      department: [null]
    });
  }

  loadProfile(): void {
    this.isLoading = true;
    const request = this.isOwnProfile 
      ? this.profileService.getMyProfile() 
      : this.profileService.getPublicProfile(this.targetUserId!);

    request.subscribe({
      next: (res) => {
        this.isLoading = false;
        if (!res.succeeded) {
          this.errorMessage = res.message;
        } else {
          // Explicitly trigger heatmap and map followStatus after loading public profile
          if (res.data) {
            this.profile = res.data;
            
            // Seed notes from recentNotes if available to show something immediately
            if (this.profile.recentNotes && this.profile.recentNotes.length > 0 && this.userNotes.length === 0) {
              this.userNotes = [...this.profile.recentNotes];
            }

            if (!this.isOwnProfile) {
              // If viewing own profile via public URL, treat as own profile
              if (this.currentUserId && res.data.id && this.currentUserId === res.data.id) {
                this.isOwnProfile = true;
                this.loadMyNotes();
                this.loadMyRepos();
              } else if (res.data.id) {
                // Now that we have the GUID from the public profile, load the notes
                this.loadUserNotes(res.data.id);
                this.loadUserRepos(res.data.id);
                this.loadUserPosts(res.data.id);
                this.loadStreak(res.data.id);
              }
            } else {
              this.loadStreak();
              this.loadMyPosts();
            }
            
            this.generateHeatmap();

            // Map backend integer enum to frontend string
            const statusMap: Record<number, string> = {
              0: 'None',
              1: 'Pending',
              2: 'Following',
              3: 'Blocked'
            };
            if (res.data.followStatus !== undefined) {
              this.followStatus = statusMap[res.data.followStatus] || 'None';
            }
          }
        }
      },
      error: () => {
        this.isLoading = false;
        this.errorMessage = 'Could not load profile data.';
      }
    });
  }

  loadFollowStatus(): void {
    // No-op for public profiles, we use data from loadProfile()
    if (!this.targetUserId || !this.isOwnProfile) return;
    this.followService.getFollowStatus(this.targetUserId).subscribe(res => {
      if (res.succeeded && res.data) {
        let statusStr = res.data.status as any;
        if (statusStr === 0) statusStr = 'None';
        else if (statusStr === 1) statusStr = 'Pending';
        else if (statusStr === 2) statusStr = 'Following';
        else if (statusStr === 3) statusStr = 'Blocked';
        this.followStatus = statusStr;
      }
    });
  }

  toggleFollow(): void {
    if (!this.targetUserId) return;
    const isFollowingOrPending = this.followStatus === 'Following' || this.followStatus === 'Pending';
    const action$ = isFollowingOrPending
      ? this.followService.unfollow(this.targetUserId)
      : this.followService.follow(this.targetUserId);

    action$.subscribe({
      next: (res) => {
        if (res.succeeded !== false) {
          if (isFollowingOrPending) {
            const wasFollowing = this.followStatus === 'Following';
            this.followStatus = 'None';
            if (wasFollowing && this.profile) {
               this.profile.followersCount = Math.max(0, (this.profile.followersCount || 1) - 1);
            }
          } else {
            this.followStatus = res.data?.status === 1 || res.data?.status === 'Pending' ? 'Pending' : 'Following';
            if (this.followStatus === 'Following' && this.profile) {
              this.profile.followersCount = (this.profile.followersCount || 0) + 1;
            }
          }
        }
      }
    });
  }

  editProfile(): void {
    if (this.profile) {
      // Backend Profile returns raw enum (e.g. "BogaziciUniversitesi") 
      // while EnumController returns spaced string ("Bogazici Universitesi")
      const foundUni = this.universities.find(u => u.name.replace(/\s+/g, '') === this.profile?.university?.replace(/\s+/g, ''));
      const foundDept = this.departments.find(d => d.name.replace(/\s+/g, '') === this.profile?.department?.replace(/\s+/g, ''));

      this.editForm.patchValue({
        firstName: this.profile.firstName,
        lastName: this.profile.lastName,
        bio: this.profile.bio || '',
        avatarUrl: this.profile.avatarUrl || '',
        university: foundUni ? foundUni.id : (this.profile.university ? parseInt(this.profile.university, 10) : null),
        department: foundDept ? foundDept.id : (this.profile.department ? parseInt(this.profile.department, 10) : null)
      });
      
      this.avatarPreviewUrl = this.avatarUrl;
      this.selectedAvatarFile = null;
      this.selectedDefaultAvatar = null;
      this.isPrivate = this.profile.isPrivate ?? false;

      // Seed current interests — handles both int IDs and string names
      this.selectedInterests = [];
      if (this.profile.interests) {
        this.profile.interests.forEach(interest => {
          const idNum = typeof interest === 'number' ? interest : parseInt(interest as any, 10);
          if (!isNaN(idNum)) {
            const found = this.availableInterests.find(i => i.id === idNum);
            if (found) this.selectedInterests.push(found.id);
          } else {
            const found = this.availableInterests.find(i => i.name === interest);
            if (found) this.selectedInterests.push(found.id);
          }
        });
      }

      this.isModalOpen = true;
    } else {
      console.warn('Profile not loaded yet');
      alert('Profile data not loaded yet!');
    }
  }

  onFileSelected(event: any): void {
    const file: File = event.target.files[0];
    if (file) {
      this.selectedAvatarFile = file;
      this.selectedDefaultAvatar = null;
      const reader = new FileReader();
      reader.onload = (e: any) => {
        this.avatarPreviewUrl = e.target.result;
      };
      reader.readAsDataURL(file);
    }
  }

  pickDefaultAvatar(url: string): void {
    this.selectedDefaultAvatar = url;
    this.selectedAvatarFile = null;
    this.avatarPreviewUrl = url;
    this.hasAvatarError = false;
  }

  toggleInterest(interestId: number): void {
    const idx = this.selectedInterests.indexOf(interestId);
    if (idx > -1) {
      this.selectedInterests.splice(idx, 1);
    } else {
      this.selectedInterests.push(interestId);
    }
  }

  isSelected(interestId: number): boolean {
    return this.selectedInterests.includes(interestId);
  }

  get currentStreak(): number {
    return this.streakData?.currentStreak || 0;
  }

  get bestStreak(): number {
    return this.streakData?.bestStreak || 0;
  }

  loadStreak(userId?: string): void {
    const action$ = userId 
      ? this.contributionService.getUserStreak(userId, 365)
      : this.contributionService.getStreak(365);
    
    action$.subscribe({
      next: (data) => {
        this.streakData = data;
        this.generateHeatmap();
      },
      error: () => {
        // Fallback to legacy calculation if API fails
        this.generateHeatmap();
      }
    });
  }

  get lastWeekBars(): { label: string; height: number }[] {
    const dayLabels = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    const history = this.profile?.contributionHistory || [];
    const last7 = history.slice(-7);
    if (!last7.length) return dayLabels.map(l => ({ label: l, height: 0 }));
    const max = Math.max(...last7.map(d => d.count), 1);
    return last7.map(d => ({
      label: dayLabels[new Date(d.date).getDay()],
      height: Math.round((d.count / max) * 100)
    }));
  }

  closeModal(): void {
    this.isModalOpen = false;
    this.successMessage = '';
    this.errorMessage = '';
  }

  onSubmitModal(): void {
    if (this.editForm.invalid) {
      this.editForm.markAllAsTouched();
      return;
    }

    this.isSaving = true;
    this.errorMessage = '';
    this.successMessage = '';

    const formValues = this.editForm.getRawValue();

    // 1. Default avatar seçildiyse önce onu uygula
    if (this.selectedDefaultAvatar) {
      this.profileService.setDefaultAvatar(this.selectedDefaultAvatar).subscribe({
        next: (avatarRes) => {
          if (avatarRes.succeeded && avatarRes.data) formValues.avatarUrl = avatarRes.data;
          this.executeProfileUpdate(formValues);
        },
        error: () => { this.executeProfileUpdate(formValues); }
      });
    } else if (this.selectedAvatarFile) {
      this.profileService.uploadAvatar(this.selectedAvatarFile).subscribe({
        next: (avatarRes) => {
          if (avatarRes.succeeded && avatarRes.data) formValues.avatarUrl = avatarRes.data;
          this.executeProfileUpdate(formValues);
        },
        error: () => {
          this.errorMessage = 'Failed to upload avatar. Proceeding with other updates...';
          this.executeProfileUpdate(formValues);
        }
      });
    } else {
      this.executeProfileUpdate(formValues);
    }
  }

  private executeProfileUpdate(formValues: any): void {
    const payload = {
      name: formValues.firstName,
      surname: formValues.lastName,
      bio: formValues.bio,
      avatarUrl: formValues.avatarUrl,
      universite: formValues.university ? Number(formValues.university) : undefined,
      departman: formValues.department ? Number(formValues.department) : undefined,
      interests: this.selectedInterests,
      isPrivate: this.isPrivate
    };

    this.profileService.updateProfile(payload).subscribe({
      next: (res) => {
        if (res.succeeded) {
          this.isSaving = false;
          this.successMessage = 'Profile updated successfully!';
          this.logActivity('profile_edit', 'Updated profile');
          this.loadProfile(); // Refresh profile data
          setTimeout(() => this.closeModal(), 1500);
        } else {
          this.isSaving = false;
          this.errorMessage = res.message || 'Update failed.';
        }
      },
      error: () => {
        this.isSaving = false;
        this.errorMessage = 'An error occurred while updating your profile.';
      }
    });
  }

  loadActivityLog(): void {
    try {
      this.activityLog = JSON.parse(localStorage.getItem('clover_activity_log') || '[]');
    } catch {
      this.activityLog = [];
    }
  }

  formatActivityDate(timestamp: string): string {
    const d = new Date(timestamp);
    const now = new Date();
    const diff = Math.floor((now.getTime() - d.getTime()) / 1000);
    if (diff < 60) return 'just now';
    if (diff < 3600) return `${Math.floor(diff / 60)}m ago`;
    if (diff < 86400) return `${Math.floor(diff / 3600)}h ago`;
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
  }

  generateHeatmap(): void {
    const history = this.streakData?.history || this.profile?.contributionHistory || [];
    if (history.length) {
      this.heatmapCells = history.map(day => {
        let level = 'bg-slate-100';
        if (day.count > 0 && day.count <= 2) level = 'bg-green-500/20';
        else if (day.count > 2 && day.count <= 5) level = 'bg-green-500/40';
        else if (day.count > 5 && day.count <= 8) level = 'bg-green-500/60';
        else if (day.count > 8) level = 'bg-green-500';
        return { 
          classes: level,
          count: day.count,
          date: day.date
        };
      });
    } else {
      // Fill with empty cells if no history
      this.heatmapCells = Array(365).fill(0).map((_, i) => ({ 
        classes: 'bg-slate-100',
        count: 0,
        date: ''
      }));
    }
  }

  openFollowersModal(): void {
    const userId = this.targetUserId || this.profile?.id;
    if (!userId) return;
    this.showFollowersModal = true;
    this.isLoadingFollowers = true;
    this.followersList = [];
    this.followService.getFollowers(userId).subscribe({
      next: (res) => {
        this.followersList = res.data || [];
        this.isLoadingFollowers = false;
      },
      error: () => { this.isLoadingFollowers = false; }
    });
  }

  removeFollower(followerId: string): void {
    this.followService.removeFollower(followerId).subscribe({
      next: () => {
        this.followersList = this.followersList.filter((u: any) => u.userId !== followerId);
        if (this.profile) this.profile.followersCount = Math.max(0, (this.profile.followersCount || 1) - 1);
      }
    });
  }

  openFollowingModal(): void {
    const userId = this.targetUserId || this.profile?.id;
    if (!userId) return;
    this.showFollowingModal = true;
    this.isLoadingFollowing = true;
    this.followingList = [];
    this.followService.getFollowing(userId).subscribe({
      next: (res) => {
        this.followingList = res.data || [];
        this.isLoadingFollowing = false;
      },
      error: () => { this.isLoadingFollowing = false; }
    });
  }

  loadUserNotes(userId: string): void {
    this.isLoadingNotes = true;
    this.noteService.getNotesByUser(userId).subscribe({
      next: (res) => {
        this.isLoadingNotes = false;
        if (res.succeeded && res.data && res.data.length > 0) {
          this.userNotes = res.data;
        } else if (this.profile?.recentNotes?.length) {
          // Fallback to recent notes from profile summary
          this.userNotes = [...this.profile.recentNotes];
        } else {
          this.userNotes = [];
        }
      },
      error: () => { 
        this.isLoadingNotes = false;
        if (this.profile?.recentNotes?.length) {
          this.userNotes = [...this.profile.recentNotes];
        }
      }
    });
  }

  loadMyNotes(): void {
    this.isLoadingNotes = true;
    this.noteService.getMyNotes().subscribe({
      next: (res) => {
        this.isLoadingNotes = false;
        if (res.succeeded && res.data && res.data.length > 0) {
          this.userNotes = res.data;
        } else if (this.profile?.recentNotes?.length) {
          // Fallback to recentNotes from profile summary if getMyNotes is empty/failed
          this.userNotes = [...this.profile.recentNotes];
        } else {
          this.userNotes = [];
        }
      },
      error: () => { 
        this.isLoadingNotes = false;
        if (this.profile?.recentNotes?.length) {
          this.userNotes = [...this.profile.recentNotes];
        }
      }
    });
  }

  loadMyRepos(): void {
    this.isLoadingRepos = true;
    this.repoService.getMyRepositories().subscribe({
      next: (res: any) => {
        this.userRepos = Array.isArray(res) ? res : (res.data || []);
        this.isLoadingRepos = false;
      },
      error: () => this.isLoadingRepos = false
    });
  }

  loadUserRepos(userId: string): void {
    this.isLoadingRepos = true;
    this.repoService.getUserRepositories(userId).subscribe({
      next: (res: any) => {
        this.userRepos = Array.isArray(res) ? res : (res.data || []);
        this.isLoadingRepos = false;
      },
      error: () => this.isLoadingRepos = false
    });
  }

  loadLikedNotes(): void {
    this.isLoadingLiked = true;
    this.noteService.getLikedNotes().subscribe({
      next: (res) => {
        this.isLoadingLiked = false;
        this.likedNotes = res.data || [];
      },
      error: () => { this.isLoadingLiked = false; }
    });
  }

  loadJoinedCommunities(): void {
    this.isLoadingCommunities = true;
    this.communityService.getAll().subscribe({
      next: (res: any) => {
        this.isLoadingCommunities = false;
        const all = Array.isArray(res) ? res : (res?.data ?? []);
        this.joinedCommunities = all.filter((c: any) => c.isJoined);
      },
      error: () => { this.isLoadingCommunities = false; }
    });
  }

  loadMyPosts(): void {
    const userId = this.profile?.id;
    if (!userId) return;
    this.isLoadingPosts = true;
    this.postService.getUserPosts(userId).subscribe({
      next: (posts) => { this.userPosts = posts; this.isLoadingPosts = false; },
      error: () => { this.isLoadingPosts = false; }
    });
  }

  loadUserPosts(userId: string): void {
    this.isLoadingPosts = true;
    this.postService.getUserPosts(userId).subscribe({
      next: (posts) => { this.userPosts = posts; this.isLoadingPosts = false; },
      error: () => { this.isLoadingPosts = false; }
    });
  }

  getPostAuthorAvatar(post: PostDto): string {
    if (post.authorAvatarUrl) return post.authorAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(post.authorName || 'U')}&background=10B981&color=fff&size=40`;
  }

  togglePostLike(event: Event, post: PostDto): void {
    event.stopPropagation();
    const prev = post.isLikedByMe;
    post.isLikedByMe = !prev;
    post.likeCount += prev ? -1 : 1;
    this.likingPostId = post.id;
    setTimeout(() => { if (this.likingPostId === post.id) this.likingPostId = null; }, 400);
    this.postService.toggleLike(post.id).subscribe({
      error: () => {
        post.isLikedByMe = prev;
        post.likeCount += prev ? 1 : -1;
      }
    });
  }

  toggleComments(event: Event, post: PostDto): void {
    event.stopPropagation();
    if (this.expandedPostId === post.id) {
      this.expandedPostId = null;
      return;
    }
    this.expandedPostId = post.id;
    if (!this.postComments[post.id]) {
      this.commentsLoading[post.id] = true;
      this.postService.getComments(post.id).subscribe({
        next: (comments) => { this.postComments[post.id] = comments; this.commentsLoading[post.id] = false; },
        error: () => { this.commentsLoading[post.id] = false; }
      });
    }
  }

  submitPostComment(post: PostDto): void {
    const text = (this.newCommentText[post.id] || '').trim();
    if (!text || this.submittingComment[post.id]) return;
    this.submittingComment[post.id] = true;
    this.postService.addComment(post.id, { content: text }).subscribe({
      next: (comment) => {
        if (!this.postComments[post.id]) this.postComments[post.id] = [];
        this.postComments[post.id] = [...this.postComments[post.id], comment];
        post.commentCount++;
        this.newCommentText[post.id] = '';
        this.submittingComment[post.id] = false;
      },
      error: () => { this.submittingComment[post.id] = false; }
    });
  }

  deletePostComment(post: PostDto, commentId: string): void {
    this.postService.deleteComment(commentId).subscribe({
      next: () => {
        this.postComments[post.id] = this.postComments[post.id].filter(c => c.id !== commentId);
        post.commentCount--;
      }
    });
  }

  getCommentAvatar(comment: PostCommentDto): string {
    if (comment.authorAvatarUrl) return comment.authorAvatarUrl;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(comment.authorName || 'U')}&background=10B981&color=fff&size=32`;
  }

  getCurrentUserId(): string | null {
    return this.authService.getUserId();
  }

  togglePostMenu(event: Event, postId: string): void {
    event.stopPropagation();
    this.activePostMenu = this.activePostMenu === postId ? null : postId;
  }

  openEditPost(event: Event, post: PostDto): void {
    event.stopPropagation();
    this.activePostMenu = null;
    this.editingPost = post;
    this.editTitle = post.title;
    this.editContent = post.content || '';
    this.editError = '';
  }

  closeEditPost(): void {
    this.editingPost = null;
  }

  saveEditPost(): void {
    if (!this.editingPost || !this.editTitle.trim() || this.isSavingEdit) return;
    this.isSavingEdit = true;
    this.editError = '';
    this.postService.update(this.editingPost.id, { title: this.editTitle.trim(), content: this.editContent.trim() || undefined }).subscribe({
      next: (updated) => {
        const idx = this.userPosts.findIndex(p => p.id === updated.id);
        if (idx !== -1) { this.userPosts[idx] = { ...this.userPosts[idx], ...updated }; }
        this.isSavingEdit = false;
        this.editingPost = null;
        this.toastService.success('Post updated successfully');
      },
      error: (err) => {
        this.isSavingEdit = false;
        this.editError = err?.error?.message || 'Failed to save changes.';
      }
    });
  }

  deletePost(event: Event, post: PostDto): void {
    event.stopPropagation();
    this.activePostMenu = null;
    if (!confirm('Delete this post?')) return;
    this.postService.delete(post.id).subscribe({
      next: () => { 
        this.userPosts = this.userPosts.filter(p => p.id !== post.id);
        this.toastService.success('Post deleted successfully');
      }
    });
  }

  openNotePreview(noteId: string): void {
    this.router.navigate(['/notes', noteId]);
  }

  closeNotePreview(): void {
    this.previewNote = null;
    this.safePreviewUrl = null;
  }

  toggleLike(note: NoteListItem): void {
    this.noteService.toggleLike(note.id).subscribe({
      next: () => {
        note.isLikedByMe = !note.isLikedByMe;
        note.likeCount += note.isLikedByMe ? 1 : -1;
      }
    });
  }

  isPdf(note: NoteListItem): boolean {
    return note.fileType === 'application/pdf' || note.fileUrl?.toLowerCase().includes('.pdf');
  }

  isImage(note: NoteListItem): boolean {
    return note.fileType?.startsWith('image/') || /\.(png|jpg|jpeg|gif|webp)/i.test(note.fileUrl);
  }

  formatNoteDate(dateStr: string): string {
    return new Date(dateStr).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
  }

  openPostCompose(): void {
    this.showPostCompose = true;
    this.newPostTitle = '';
    this.newPostContent = '';
    this.newPostType = 1;
    this.newPollQuestion = '';
    this.newPollOptions = ['', ''];
    this.newPollMultiple = false;
  }

  closePostCompose(): void { this.showPostCompose = false; }

  addPollOption(): void {
    if (this.newPollOptions.length < 6) this.newPollOptions.push('');
  }

  removePollOption(i: number): void {
    if (this.newPollOptions.length > 2) this.newPollOptions.splice(i, 1);
  }

  toggleNotePicker(): void {
    this.showNotePicker = !this.showNotePicker;
    if (this.showNotePicker && this.myNotes.length === 0) {
      this.loadMyNotesForAttachment();
    }
  }

  loadMyNotesForAttachment(): void {
    this.isLoadingNotesList = true;
    this.noteService.getMyNotes().subscribe({
      next: (res) => {
        this.myNotes = res.data || [];
        this.isLoadingNotesList = false;
      },
      error: () => { this.isLoadingNotesList = false; }
    });
  }

  attachNote(note: NoteListItem): void {
    this.selectedNote = note;
    this.linkedNoteId = note.id;
    this.showNotePicker = false;
  }

  removeAttachedNote(): void {
    this.selectedNote = null;
    this.linkedNoteId = null;
  }

  submitPost(): void {
    if (!this.newPostTitle.trim() || this.isCreatingPost) return;
    // Allow text post without content if a note is attached
    if (this.newPostType === 1 && !this.newPostContent.trim() && !this.selectedNote) return;
    
    if (this.newPostType === 2) {
      if (!this.newPollQuestion.trim()) return;
      if (this.newPollOptions.filter(o => o.trim()).length < 2) return;
    }

    this.isCreatingPost = true;
    this.postService.create({
      title: this.newPostTitle.trim(),
      content: this.newPostType === 1 ? this.newPostContent.trim() : undefined,
      postType: this.newPostType,
      linkedNoteId: this.linkedNoteId ?? undefined,
      poll: this.newPostType === 2 ? {
        question: this.newPollQuestion.trim(),
        isMultipleChoice: this.newPollMultiple,
        options: this.newPollOptions.filter(o => o.trim())
      } : undefined
    }).subscribe({
      next: (createdPost) => {
        this.isCreatingPost = false;
        this.showPostCompose = false;
        
        // Reset
        this.newPostTitle = '';
        this.newPostContent = '';
        this.newPollQuestion = '';
        this.newPollOptions = ['', ''];
        this.selectedNote = null;
        this.linkedNoteId = null;

        if (this.targetUserId && this.targetUserId !== this.currentUserId) {
          this.loadUserPosts(this.targetUserId);
        } else {
          this.userPosts.unshift(createdPost);
          this.loadStreak(); // Refresh streak immediately
          this.logActivity('upload', createdPost.title); // Also log it
        }
      },
      error: () => { this.isCreatingPost = false; }
    });
  }

  private logActivity(type: string, title: string): void {
    try {
      const log = JSON.parse(localStorage.getItem('clover_activity_log') || '[]');
      log.unshift({ type, title, timestamp: new Date().toISOString() });
      localStorage.setItem('clover_activity_log', JSON.stringify(log.slice(0, 50)));
      this.activityLog = log.slice(0, 50);
    } catch {}
  }

}
