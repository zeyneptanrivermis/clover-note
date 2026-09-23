import { Component, OnInit } from '@angular/core';
import { Subject } from 'rxjs';
import { debounceTime, distinctUntilChanged } from 'rxjs/operators';
import { 
  AdminApiService, 
  AdminUserListItem, 
  AdminUserDetail, 
  AdminUserFilter 
} from '../../../core/services/admin-api.service';
import { AuthService } from '../../../features/auth/auth.service';

@Component({
  selector: 'app-admin-users',
  standalone: false,
  templateUrl: './admin-users.component.html',
  styleUrls: ['./admin-users.component.css']
})
export class AdminUsersComponent implements OnInit {
  users: AdminUserListItem[] = [];
  isLoading = true;
  errorMessage = '';
  successToast = '';

  // Filter & Pagination State
  searchTerm = '';
  selectedRole = '';
  selectedStatus = '';
  pageNumber = 1;
  pageSize = 15;
  totalRecords = 0;
  totalPages = 0;

  private searchSubject = new Subject<string>();

  // Modals state
  showRoleModal = false;
  showLockoutModal = false;
  showDetailModal = false;

  selectedUser: AdminUserListItem | null = null;
  userDetail: AdminUserDetail | null = null;
  isLoadingDetail = false;

  // Role management state
  availableRoles = ['Basic', 'Moderator', 'Admin', 'SuperAdmin'];
  selectedRoles: { [role: string]: boolean } = {};
  isSavingRoles = false;

  // Lockout state
  lockoutDuration: '7' | '30' | 'permanent' = '7';
  lockoutReason = '';
  isSavingLockout = false;

  constructor(
    private adminApi: AdminApiService,
    public authService: AuthService
  ) {}

  ngOnInit(): void {
    this.searchSubject.pipe(
      debounceTime(350),
      distinctUntilChanged()
    ).subscribe(() => {
      this.pageNumber = 1;
      this.loadUsers();
    });

    this.loadUsers();
  }

  onSearchChange(): void {
    this.searchSubject.next(this.searchTerm);
  }

  onFilterChange(): void {
    this.pageNumber = 1;
    this.loadUsers();
  }

  loadUsers(): void {
    this.isLoading = true;
    this.errorMessage = '';

    const filter: AdminUserFilter = {
      searchTerm: this.searchTerm || undefined,
      role: this.selectedRole || undefined,
      status: this.selectedStatus || undefined,
      pageNumber: this.pageNumber,
      pageSize: this.pageSize
    };

    this.adminApi.getUsers(filter).subscribe({
      next: res => {
        if (res.succeeded) {
          this.users = res.data || [];
          this.totalRecords = res.totalRecords;
          this.totalPages = res.totalPages;
        } else {
          this.errorMessage = res.message || 'Kullanıcı listesi yüklenemedi.';
        }
        this.isLoading = false;
      },
      error: err => {
        this.errorMessage = err.error?.message || 'Kullanıcılar alınırken hata oluştu.';
        this.isLoading = false;
      }
    });
  }

  goToPage(page: number): void {
    if (page >= 1 && page <= this.totalPages) {
      this.pageNumber = page;
      this.loadUsers();
    }
  }

  // Details Modal
  openDetail(user: AdminUserListItem): void {
    this.selectedUser = user;
    this.userDetail = null;
    this.isLoadingDetail = true;
    this.showDetailModal = true;

    this.adminApi.getUserDetail(user.appUserId).subscribe({
      next: res => {
        if (res.succeeded && res.data) {
          this.userDetail = res.data;
        }
        this.isLoadingDetail = false;
      },
      error: () => {
        this.isLoadingDetail = false;
      }
    });
  }

  closeDetail(): void {
    this.showDetailModal = false;
    this.selectedUser = null;
    this.userDetail = null;
  }

  // Role Management Modal
  openRoleModal(user: AdminUserListItem): void {
    this.selectedUser = user;
    this.selectedRoles = {};
    for (const r of this.availableRoles) {
      this.selectedRoles[r] = user.roles.some(userRole => userRole.toLowerCase() === r.toLowerCase());
    }
    this.showRoleModal = true;
  }

  closeRoleModal(): void {
    this.showRoleModal = false;
    this.selectedUser = null;
  }

  saveRoles(): void {
    if (!this.selectedUser) return;
    this.isSavingRoles = true;

    const rolesToAssign = Object.keys(this.selectedRoles).filter(r => this.selectedRoles[r]);
    if (rolesToAssign.length === 0) {
      rolesToAssign.push('Basic'); // En az bir rol olmalı
    }

    this.adminApi.updateUserRoles(this.selectedUser.appUserId, rolesToAssign).subscribe({
      next: res => {
        this.isSavingRoles = false;
        if (res.succeeded) {
          this.selectedUser!.roles = rolesToAssign;
          this.showToast('Kullanıcı rolleri başarıyla güncellendi.');
          this.closeRoleModal();
        } else {
          alert(res.message || 'Roller güncellenemedi.');
        }
      },
      error: err => {
        this.isSavingRoles = false;
        alert(err.error?.message || 'Rol güncelleme sırasında yetki veya sunucu hatası oluştu.');
      }
    });
  }

  // Lockout / Ban Modal
  openLockoutModal(user: AdminUserListItem): void {
    this.selectedUser = user;
    this.lockoutDuration = '7';
    this.lockoutReason = '';
    this.showLockoutModal = true;
  }

  closeLockoutModal(): void {
    this.showLockoutModal = false;
    this.selectedUser = null;
  }

  confirmLockout(): void {
    if (!this.selectedUser) return;
    this.isSavingLockout = true;

    let days: number | undefined = undefined;
    if (this.lockoutDuration === '7') days = 7;
    else if (this.lockoutDuration === '30') days = 30;
    else if (this.lockoutDuration === 'permanent') days = undefined; // Permanent

    this.adminApi.toggleUserLockout(this.selectedUser.appUserId, true, days, this.lockoutReason).subscribe({
      next: res => {
        this.isSavingLockout = false;
        if (res.succeeded) {
          this.selectedUser!.isLockedOut = true;
          this.selectedUser!.isActive = false;
          this.showToast('Kullanıcı hesabı askıya alındı.');
          this.closeLockoutModal();
        } else {
          alert(res.message || 'İşlem gerçekleştirilemedi.');
        }
      },
      error: err => {
        this.isSavingLockout = false;
        alert(err.error?.message || 'Kullanıcı kilitlenirken hata oluştu.');
      }
    });
  }

  liftLockout(user: AdminUserListItem): void {
    if (!confirm(`'${user.fullName}' kullanıcısının askıya alınma durumunu kaldırmak istediğinize emin misiniz?`)) {
      return;
    }

    this.adminApi.toggleUserLockout(user.appUserId, false).subscribe({
      next: res => {
        if (res.succeeded) {
          user.isLockedOut = false;
          user.isActive = true;
          this.showToast('Kullanıcı askıdan çıkarıldı ve aktifleştirildi.');
        } else {
          alert(res.message || 'Kullanıcı kilidi kaldırılamadı.');
        }
      },
      error: err => {
        alert(err.error?.message || 'Hata oluştu.');
      }
    });
  }

  canEditSuperAdmin(): boolean {
    return this.authService.hasRole('SuperAdmin');
  }

  private showToast(msg: string): void {
    this.successToast = msg;
    setTimeout(() => {
      this.successToast = '';
    }, 4000);
  }
}
