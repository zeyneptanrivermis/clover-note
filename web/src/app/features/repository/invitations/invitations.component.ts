import { Component, OnInit } from '@angular/core';
import { RepositoryService } from '../repository.service';
import { Router } from '@angular/router';

@Component({
  selector: 'app-invitations',
  templateUrl: './invitations.component.html',
  standalone: false
})
export class InvitationsComponent implements OnInit {
  activeTab: 'received' | 'sent' = 'received';
  invitations: any[] = [];
  sentInvitations: any[] = [];
  isLoading = false;
  isRevokingId: string | null = null;

  constructor(
    private repositoryService: RepositoryService,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.refresh();
  }

  refresh() {
    this.loadInvitations();
    this.loadSentInvitations();
  }

  loadInvitations() {
    this.isLoading = true;
    this.repositoryService.getMyInvitations().subscribe({
      next: (res: any) => {
        // Handle both Response<T> and raw array
        if (Array.isArray(res)) {
          this.invitations = res.filter((i: any) => i.status === 1);
        } else if (res && res.data && Array.isArray(res.data)) {
          this.invitations = res.data.filter((i: any) => i.status === 1);
        } else if (res && res.succeeded && Array.isArray(res.data)) {
          this.invitations = res.data.filter((i: any) => i.status === 1);
        } else {
          this.invitations = [];
        }
        this.isLoading = false;
      },
      error: () => {
        this.invitations = [];
        this.isLoading = false;
      }
    });
  }

  loadSentInvitations() {
    this.repositoryService.getSentInvitations().subscribe({
      next: (res: any) => {
        if (Array.isArray(res)) {
          this.sentInvitations = res;
        } else if (res && res.data && Array.isArray(res.data)) {
          this.sentInvitations = res.data;
        } else if (res && res.succeeded && Array.isArray(res.data)) {
          this.sentInvitations = res.data;
        } else {
          this.sentInvitations = [];
        }
      },
      error: () => {
        this.sentInvitations = [];
      }
    });
  }

  revokeInvitation(id: string) {
    if (!confirm('Are you sure you want to revoke this invitation?')) return;
    this.isRevokingId = id;
    this.repositoryService.revokeInvitation(id).subscribe({
      next: () => {
        this.isRevokingId = null;
        this.loadSentInvitations();
      },
      error: () => {
        this.isRevokingId = null;
      }
    });
  }

  accept(invitationId: string) {
    this.repositoryService.acceptInvitation(invitationId).subscribe({
      next: () => {
        this.invitations = this.invitations.filter(i => i.id !== invitationId);
      },
      error: (err) => {
        alert(err.error?.message || 'Failed to accept invitation');
      }
    });
  }

  reject(invitationId: string) {
    this.repositoryService.rejectInvitation(invitationId).subscribe({
      next: () => {
        this.invitations = this.invitations.filter(i => i.id !== invitationId);
      },
      error: (err) => {
        alert(err.error?.message || 'Failed to reject invitation');
      }
    });
  }

  getRoleName(role: number): string {
    switch (role) {
      case 1: return 'Member';
      case 2: return 'Contributor';
      case 3: return 'Admin';
      case 4: return 'Owner';
      default: return 'User';
    }
  }

  getInviterAvatar(invitation: any): string {
    const name = this.activeTab === 'received' ? invitation.invitedByName : invitation.invitedUserName;
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(name || 'U')}&background=10B981&color=fff&size=40`;
  }
}
