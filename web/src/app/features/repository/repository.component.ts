import { Component, OnInit } from '@angular/core';
import { RepositoryService } from './repository.service';
import { PaymentService, ResourcePricing, RESOURCE_TYPE } from '../../core/services/payment.service';
import { ActivatedRoute, Router } from '@angular/router';

@Component({
  selector: 'app-repository',
  standalone: false,
  templateUrl: './repository.component.html'
})
export class RepositoryComponent implements OnInit {

  repos: any[] = [];
  
  // Create Modal
  showCreateModal = false;
  isSubmitting = false;
  newRepo = {
    name: '',
    description: '',
    visibility: 1,
    color: ''
  };

  // Edit Modal
  showEditModal = false;
  isUpdating = false;
  editData = {
    id: '',
    name: '',
    description: '',
    visibility: 1,
    color: ''
  };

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

  // Delete Modal
  showDeleteModal = false;
  isDeleting = false;
  repoToDeleteId = '';

  errorMessage = '';

  // Pricing state
  showPricingModal = false;
  pricingRepo: any = null;
  currentPricing: ResourcePricing | null = null;
  isLoadingPricing = false;
  pricingForm = { amountTry: '', currency: 'try' };
  isSavingPricing = false;
  pricingError = '';
  pricingSuccess = '';

  constructor(private repoService: RepositoryService, private paymentService: PaymentService, private router: Router, private route: ActivatedRoute) {}

  ngOnInit(): void {
    this.route.queryParams.subscribe(params => {
      if (params['action'] === 'create') {
        setTimeout(() => this.createRepo(), 100);
      }
    });
    this.loadRepos();
  }

  loadRepos() {
    this.repoService.getMyRepositories().subscribe({
      next: (res: any) => {
        if (Array.isArray(res)) {
          this.repos = res;
        } else if (res && res.data && Array.isArray(res.data)) {
          this.repos = res.data;
        } else if (res && res.succeeded && Array.isArray(res.data)) {
           this.repos = res.data;
        } else {
          this.repos = [];
        }
      },
      error: () => {
        this.repos = [];
      }
    });
  }

  // Create
  createRepo() {
    this.showCreateModal = true;
    this.errorMessage = '';
    this.newRepo = { name: '', description: '', visibility: 1, color: '' };
  }

  closeCreateModal() {
    this.showCreateModal = false;
  }

  submitCreateRepo() {
    if (!this.newRepo.name || !this.newRepo.name.trim()) return;
    this.isSubmitting = true;
    this.errorMessage = '';
    
    this.repoService.createRepository(this.newRepo).subscribe({
      next: (res: any) => {
        this.isSubmitting = false;
        this.showCreateModal = false;
        const repoId = res?.id || res?.data?.id;
        if (repoId) {
          this.router.navigate(['/repository', repoId]);
        } else {
          this.loadRepos();
        }
      },
      error: (err) => {
        this.isSubmitting = false;
        this.errorMessage = err.error?.message || 'An error occurred while creating the repository.';
      }
    });
  }

  // Edit/Update
  openEditModal(event: Event, repo: any) {
    event.stopPropagation();
    this.editData = {
      id: repo.id,
      name: repo.name,
      description: repo.description,
      visibility: repo.visibility,
      color: repo.color || ''
    };
    this.showEditModal = true;
    this.errorMessage = '';
  }

  get totalNoteCount(): number {
    return this.repos.reduce((sum, r) => sum + (r.noteCount || 0), 0);
  }

  getRepoIconStyle(repo: any): { [key: string]: string } {
    const color = repo.color;
    if (!color) return {};
    return { 'background-color': color };
  }

  closeEditModal() {
    this.showEditModal = false;
  }

  submitUpdateRepo() {
    if (!this.editData.name || !this.editData.name.trim()) return;
    this.isUpdating = true;
    this.errorMessage = '';

    this.repoService.updateRepository(this.editData.id, this.editData).subscribe({
      next: () => {
        this.isUpdating = false;
        this.showEditModal = false;
        this.loadRepos();
      },
      error: (err) => {
        this.isUpdating = false;
        this.errorMessage = err.error?.message || 'An error occurred while updating the repository.';
      }
    });
  }

  // Delete
  openDeleteModal(event: Event, id: string) {
    event.stopPropagation();
    this.repoToDeleteId = id;
    this.showDeleteModal = true;
    this.errorMessage = '';
  }

  closeDeleteModal() {
    this.showDeleteModal = false;
    this.repoToDeleteId = '';
  }

  confirmDeleteRepo() {
    if (!this.repoToDeleteId) return;
    this.isDeleting = true;
    
    this.repoService.deleteRepository(this.repoToDeleteId).subscribe({
      next: () => {
        this.isDeleting = false;
        this.showDeleteModal = false;
        this.repoToDeleteId = '';
        this.loadRepos();
      },
      error: (err) => {
        this.isDeleting = false;
        this.errorMessage = err.error?.message || 'An error occurred while deleting the repository.';
      }
    });
  }

  goToRepo(id: string) {
    this.router.navigate(['/repository', id]);
  }

  goToInvite(event: Event, id: string) {
    event.stopPropagation();
    this.router.navigate(['/repository', id], { queryParams: { invite: true } });
  }

  openPricingModal(event: Event, repo: any): void {
    event.stopPropagation();
    this.pricingRepo = repo;
    this.currentPricing = null;
    this.pricingForm = { amountTry: '', currency: 'try' };
    this.pricingError = '';
    this.pricingSuccess = '';
    this.isLoadingPricing = true;
    this.showPricingModal = true;

    this.paymentService.getPricing(RESOURCE_TYPE.Repository, repo.id).subscribe({
      next: (res) => {
        this.isLoadingPricing = false;
        if (res.succeeded && res.data) {
          this.currentPricing = res.data;
          this.pricingForm.amountTry = (res.data.unitAmount / 100).toFixed(2);
          this.pricingForm.currency = res.data.currency;
        }
      },
      error: () => { this.isLoadingPricing = false; }
    });
  }

  closePricingModal(): void {
    this.showPricingModal = false;
    this.pricingRepo = null;
    this.currentPricing = null;
  }

  savePricing(): void {
    if (!this.pricingRepo) return;
    const amount = parseFloat(this.pricingForm.amountTry);
    if (isNaN(amount) || amount <= 0) {
      this.pricingError = 'Geçerli bir tutar girin.';
      return;
    }
    this.isSavingPricing = true;
    this.pricingError = '';

    this.paymentService.setPricing({
      resourceType: RESOURCE_TYPE.Repository,
      resourceId: this.pricingRepo.id,
      unitAmount: Math.round(amount * 100),
      currency: this.pricingForm.currency
    }).subscribe({
      next: (res) => {
        this.isSavingPricing = false;
        if (res.succeeded) {
          this.pricingSuccess = 'Fiyatlandırma kaydedildi!';
          this.currentPricing = res.data;
          setTimeout(() => this.closePricingModal(), 1200);
        } else {
          this.pricingError = res.message || 'Kaydedilemedi.';
        }
      },
      error: (err) => {
        this.isSavingPricing = false;
        this.pricingError = err.error?.message || 'Bir hata oluştu.';
      }
    });
  }

  deactivatePricing(): void {
    if (!this.pricingRepo || !this.currentPricing) return;
    if (!confirm('Fiyatlandırmayı kaldırmak istiyor musunuz?')) return;
    this.isSavingPricing = true;
    this.paymentService.deactivatePricing(RESOURCE_TYPE.Repository, this.pricingRepo.id).subscribe({
      next: (res) => {
        this.isSavingPricing = false;
        if (res.succeeded) {
          this.pricingSuccess = 'Fiyatlandırma kaldırıldı.';
          this.currentPricing = null;
          setTimeout(() => this.closePricingModal(), 1200);
        }
      },
      error: () => { this.isSavingPricing = false; }
    });
  }
}