import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { CommunityService, CommunityCategoryOption } from './community.service';
import { AuthService } from '../auth/auth.service';

const ROLE_LABELS: Record<number, string> = {
  1: 'Member',
  2: 'Moderator',
  3: 'Admin',
  4: 'Owner'
};

@Component({
  selector: 'app-community',
  standalone: false,
  templateUrl: './community.component.html',
  styleUrl: './community.component.css'
})
export class CommunityComponent implements OnInit {
  activeTab: 'discover' | 'my-communities' = 'discover';
  communities: any[] = [];
  isLoading = true;
  currentUserId: string | null = null;

  showCreateModal = false;
  isCreating = false;
  createError = '';
  newCommunity: { name: string; description: string; category: number | null; visibility: number } = {
    name: '',
    description: '',
    category: null,
    visibility: 1
  };

  categories: CommunityCategoryOption[] = [];

  pendingInvitations: any[] = [];
  searchQuery = '';
  searchFocused = false;
  selectedCategory: number | null = null;

  focusSearch(input?: HTMLInputElement): void {
    if (input) input.focus();
  }

  clearSearch(event?: Event): void {
    if (event) event.stopPropagation();
    this.searchQuery = '';
  }

  roleLabel(role?: number | null): string {
    return role && ROLE_LABELS[role] ? ROLE_LABELS[role] : '';
  }

  get allJoinedCount(): number {
    return this.communities.filter(c => c.isJoined).length;
  }

  constructor(
    private communityService: CommunityService,
    private authService: AuthService,
    private router: Router,
    private route: ActivatedRoute
  ) {}

  ngOnInit(): void {
    this.currentUserId = this.authService.getUserId();
    this.route.queryParams.subscribe(params => {
      if (params['tab'] === 'my-communities' || params['tab'] === 'discover') {
        this.activeTab = params['tab'];
      }
      if (params['action'] === 'create') {
        setTimeout(() => this.openCreateModal(), 100);
      }
    });
    this.loadCommunities();
    this.loadMyInvitations();
    this.loadCategories();
  }

  selectTab(tab: 'discover' | 'my-communities'): void {
    this.activeTab = tab;
    this.router.navigate([], {
      relativeTo: this.route,
      queryParams: { tab },
      queryParamsHandling: 'merge'
    });
  }

  getCategoryGradient(categoryVal?: string | number | null): string {
    const name = this.categoryName(categoryVal).toLowerCase();
    if (name.includes('bilim') || name.includes('science') || name.includes('matematik') || name.includes('fizik')) {
      return 'from-blue-600/25 via-indigo-600/10 to-transparent';
    }
    if (name.includes('yazılım') || name.includes('teknoloji') || name.includes('tech') || name.includes('kod')) {
      return 'from-emerald-600/25 via-teal-600/10 to-transparent';
    }
    if (name.includes('tıp') || name.includes('sağlık') || name.includes('medikal')) {
      return 'from-cyan-600/25 via-blue-600/10 to-transparent';
    }
    if (name.includes('hukuk') || name.includes('law') || name.includes('adalet')) {
      return 'from-purple-600/25 via-violet-600/10 to-transparent';
    }
    if (name.includes('sanat') || name.includes('müzik') || name.includes('sinema') || name.includes('edebiyat')) {
      return 'from-rose-600/25 via-pink-600/10 to-transparent';
    }
    if (name.includes('ekonomi') || name.includes('kariyer') || name.includes('girişim') || name.includes('finans')) {
      return 'from-amber-600/25 via-orange-600/10 to-transparent';
    }
    return 'from-green-600/25 via-emerald-600/10 to-transparent';
  }

  getCategoryAvatarGradient(categoryVal?: string | number | null): string {
    const name = this.categoryName(categoryVal).toLowerCase();
    if (name.includes('bilim') || name.includes('science') || name.includes('matematik') || name.includes('fizik')) {
      return 'from-blue-500 to-indigo-600 text-white';
    }
    if (name.includes('yazılım') || name.includes('teknoloji') || name.includes('tech') || name.includes('kod')) {
      return 'from-emerald-500 to-teal-600 text-white';
    }
    if (name.includes('tıp') || name.includes('sağlık') || name.includes('medikal')) {
      return 'from-cyan-500 to-blue-600 text-white';
    }
    if (name.includes('hukuk') || name.includes('law') || name.includes('adalet')) {
      return 'from-purple-500 to-violet-600 text-white';
    }
    if (name.includes('sanat') || name.includes('müzik') || name.includes('sinema') || name.includes('edebiyat')) {
      return 'from-rose-500 to-pink-600 text-white';
    }
    if (name.includes('ekonomi') || name.includes('kariyer') || name.includes('girişim') || name.includes('finans')) {
      return 'from-amber-500 to-orange-600 text-white';
    }
    return 'from-green-500 to-emerald-600 text-white';
  }

  loadCategories() {
    this.communityService.getCategories().subscribe({
      next: (res: any) => {
        this.categories = Array.isArray(res) ? res : (res?.data ?? []);
      },
      error: () => {
        this.categories = [];
      }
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

  loadCommunities() {
    this.isLoading = true;
    this.communityService.getAll().subscribe({
      next: (res: any) => {
        this.isLoading = false;
        this.communities = Array.isArray(res) ? res : (res?.data ?? []);
      },
      error: () => {
        this.isLoading = false;
        this.communities = [];
      }
    });
  }

  loadMyInvitations() {
    this.communityService.getMyInvitations().subscribe({
      next: (res: any) => {
        const data = Array.isArray(res) ? res : (res?.data ?? []);
        this.pendingInvitations = data.filter((i: any) => i.status === 0);
      },
      error: () => {}
    });
  }

  get filteredCommunities(): any[] {
    let list = this.communities;
    if (this.selectedCategory != null) {
      list = list.filter(c => (c.categoryId ?? c.category) == this.selectedCategory);
    }
    if (!this.searchQuery.trim()) return list;
    const q = this.searchQuery.toLowerCase();
    return list.filter(c =>
      c.name?.toLowerCase().includes(q) ||
      c.description?.toLowerCase().includes(q) ||
      this.categoryName(c.categoryId ?? c.category).toLowerCase().includes(q)
    );
  }

  get joinedCommunities(): any[] {
    return this.filteredCommunities.filter(c => c.isJoined);
  }

  get discoverCommunities(): any[] {
    return this.filteredCommunities.filter(c => !c.isJoined);
  }

  openCommunity(id: string) {
    this.router.navigate(['/community', id]);
  }

  joinCommunity(event: Event, community: any) {
    event.stopPropagation();
    this.communityService.join(community.id).subscribe({
      next: () => {
        community.isJoined = true;
        community.memberCount = (community.memberCount || 0) + 1;
      },
      error: () => {}
    });
  }

  openCreateModal() {
    this.showCreateModal = true;
    this.createError = '';
    this.newCommunity = { name: '', description: '', category: null, visibility: 1 };
  }

  closeCreateModal() {
    this.showCreateModal = false;
  }

  submitCreate() {
    if (!this.newCommunity.name.trim()) return;
    if (this.newCommunity.category == null) {
      this.createError = 'Please pick a category.';
      return;
    }
    this.isCreating = true;
    this.createError = '';
    this.communityService.create(this.newCommunity).subscribe({
      next: (res: any) => {
        this.isCreating = false;
        this.showCreateModal = false;
        const id = res?.data?.id || res?.id;
        if (id) {
          this.router.navigate(['/community', id]);
        } else {
          this.loadCommunities();
        }
      },
      error: (err: any) => {
        this.isCreating = false;
        this.createError = err.error?.message || 'Failed to create community.';
      }
    });
  }

  acceptInvitation(inv: any) {
    this.communityService.acceptInvitation(inv.id).subscribe({
      next: () => {
        this.pendingInvitations = this.pendingInvitations.filter(i => i.id !== inv.id);
        this.loadCommunities();
      },
      error: () => {}
    });
  }

  declineInvitation(inv: any) {
    this.communityService.declineInvitation(inv.id).subscribe({
      next: () => {
        this.pendingInvitations = this.pendingInvitations.filter(i => i.id !== inv.id);
      },
      error: () => {}
    });
  }

  isPrivate(community: any): boolean {
    return community.visibility === 'Private' || community.visibility === 2;
  }

  isOwner(community: any): boolean {
    return !!this.currentUserId && community.ownerId === this.currentUserId;
  }
}
