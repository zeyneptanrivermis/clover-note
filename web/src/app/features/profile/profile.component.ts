import { Component, OnInit } from '@angular/core';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { ProfileService, UserProfile } from '../../core/services/profile.service';

@Component({
  selector: 'app-profile',
  standalone: false,
  templateUrl: './profile.component.html',
  styleUrl: './profile.component.css'
})
export class ProfileComponent implements OnInit {

  profile: UserProfile | null = null;
  isLoading = true;
  isSaving = false;
  errorMessage = '';
  successMessage = '';
  heatmapCells: { classes: string }[] = [];
  
  // Modal State
  isModalOpen = false;
  editForm!: FormGroup;

  get avatarUrl(): string {
    if (this.profile?.avatarUrl) return this.profile.avatarUrl;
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

  constructor(
    private profileService: ProfileService, 
    private router: Router,
    private fb: FormBuilder
  ) {}

  ngOnInit(): void {
    this.heatmapCells = Array(364).fill(0).map(() => ({ classes: 'bg-slate-100' }));
    this.initForm();
    this.subscribeToProfile();
    this.loadProfile();
  }

  subscribeToProfile(): void {
    this.profileService.userProfile$.subscribe(p => {
      if (p) {
        this.profile = p;
        this.generateHeatmap();
      }
    });
  }

  initForm(): void {
    this.editForm = this.fb.group({
      firstName: ['', Validators.required],
      lastName: ['', Validators.required],
      bio: ['', Validators.maxLength(300)],
      avatarUrl: [''],
      university: [''],
      department: ['']
    });
  }

  loadProfile(): void {
    this.isLoading = true;
    this.profileService.getMyProfile().subscribe({
      next: (res) => {
        this.isLoading = false;
        if (!res.succeeded) {
          this.errorMessage = res.message;
        }
      },
      error: () => {
        this.isLoading = false;
        this.errorMessage = 'Could not load profile data.';
      }
    });
  }

  editProfile(): void {
    console.log('editProfile called', this.profile);
    if (this.profile) {
      this.editForm.patchValue({
        firstName: this.profile.firstName,
        lastName: this.profile.lastName,
        bio: this.profile.bio || '',
        avatarUrl: this.profile.avatarUrl || '',
        university: this.profile.university || '',
        department: this.profile.department || ''
      });
      this.isModalOpen = true;
    } else {
      console.warn('Profile not loaded yet');
      alert('Profile data not loaded yet!');
    }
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

    this.profileService.updateProfile(this.editForm.value).subscribe({
      next: (res) => {
        this.isSaving = false;
        if (res.succeeded) {
          this.successMessage = 'Profile updated successfully!';
          this.loadProfile(); // Refresh profile data
          setTimeout(() => this.closeModal(), 1500);
        } else {
          this.errorMessage = res.message || 'Update failed.';
        }
      },
      error: () => {
        this.isSaving = false;
        this.errorMessage = 'An error occurred while updating your profile.';
      }
    });
  }

  generateHeatmap(): void {
    if (this.profile?.contributionHistory?.length) {
      this.heatmapCells = this.profile.contributionHistory.map(day => {
        let level = 'bg-slate-100';
        if (day.count > 0 && day.count <= 2) level = 'bg-green-500/20';
        else if (day.count > 2 && day.count <= 5) level = 'bg-green-500/40';
        else if (day.count > 5 && day.count <= 8) level = 'bg-green-500/60';
        else if (day.count > 8) level = 'bg-green-500';
        return { classes: level };
      });
    }
  }

}
