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
  showCreateModal = false;
  isSubmitting = false;
  newRepo = {
    name: '',
    description: '',
    visibility: 1
  };
  errorMessage = '';

  constructor(private repoService: RepositoryService, private router: Router) {}

  ngOnInit(): void {
    this.loadRepos();
  }

  loadRepos() {
    this.repoService.getMyRepositories().subscribe({
      next: (res: any) => {
        // Handle both Response<T> and raw array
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
        
        // Navigate to the new repository detail page
        // The API returns the created repository object directly (or in .data)
        const repoId = res?.id || res?.data?.id;
        if (repoId) {
          this.router.navigate(['/repository', repoId]);
        } else {
          this.loadRepos();
        }
      },
      error: (err) => {
        console.error(err);
        this.isSubmitting = false;
        this.errorMessage = err.error?.message || 'An error occurred while creating the repository. Please try again.';
      }
    });
  }

  goToRepo(id: string) {
    this.router.navigate(['/repository', id]);
  }
}