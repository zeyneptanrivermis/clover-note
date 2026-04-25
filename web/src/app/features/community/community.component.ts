import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { CommunityService } from './community.service';
import { AuthService } from '../auth/auth.service';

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
  newCommunity = { name: '', description: '', category: '', visibility: 1 };

  pendingInvitations: any[] = [];
  searchQuery = '';

  constructor(
    private communityService: CommunityService,
    private authService: AuthService,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.currentUserId = this.authService.getUserId();
    this.loadCommunities();
    this.loadMyInvitations();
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
    if (!this.searchQuery.trim()) return this.communities;
    const q = this.searchQuery.toLowerCase();
    return this.communities.filter(c =>
      c.name?.toLowerCase().includes(q) ||
      c.description?.toLowerCase().includes(q) ||
      c.category?.toLowerCase().includes(q)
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
    this.newCommunity = { name: '', description: '', category: '', visibility: 1 };
  }

  closeCreateModal() {
    this.showCreateModal = false;
  }

  submitCreate() {
    if (!this.newCommunity.name.trim()) return;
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
