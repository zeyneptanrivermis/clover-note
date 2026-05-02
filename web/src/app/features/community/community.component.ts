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
  selectedCategory: number | null = null;

  roleLabel(role?: number | null): string {
    return role && ROLE_LABELS[role] ? ROLE_LABELS[role] : '';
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
      if (params['action'] === 'create') {
        setTimeout(() => this.openCreateModal(), 100);
      }
    });
    this.loadCommunities();
    this.loadMyInvitations();
    this.loadCategories();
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
