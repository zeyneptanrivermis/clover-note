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

  constructor(private repoService: RepositoryService, private router: Router) {}

  ngOnInit(): void {
    this.loadRepos();
  }

  loadRepos() {
    this.repoService.getMyRepositories().subscribe(res => {
      this.repos = res;
    });
  }

  createRepo() {
    this.showCreateModal = true;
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
    
    this.repoService.createRepository(this.newRepo).subscribe({
      next: (res: any) => {
        this.isSubmitting = false;
        this.showCreateModal = false;
        this.loadRepos();
      },
      error: (err) => {
        console.error(err);
        this.isSubmitting = false;
      }
    });
  }

  goToRepo(id: string) {
    this.router.navigate(['/repository', id]);
  }
}