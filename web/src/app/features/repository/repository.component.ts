import { Component, OnInit } from '@angular/core';
import { RepositoryService } from './repository.service';
import { Router } from '@angular/router';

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
    visibility: 1
  };

  // Edit Modal
  showEditModal = false;
  isUpdating = false;
  editData = {
    id: '',
    name: '',
    description: '',
    visibility: 1
  };

  // Delete Modal
  showDeleteModal = false;
  isDeleting = false;
  repoToDeleteId = '';

  errorMessage = '';

  constructor(private repoService: RepositoryService, private router: Router) {}

  ngOnInit(): void {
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
    this.newRepo = {
      name: '',
      description: '',
      visibility: 1
    };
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
    event.stopPropagation(); // Prevents navigating to repo detail
    this.editData = {
      id: repo.id,
      name: repo.name,
      description: repo.description,
      visibility: repo.visibility
    };
    this.showEditModal = true;
    this.errorMessage = '';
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
}