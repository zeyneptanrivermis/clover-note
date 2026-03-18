import { Component, OnInit } from '@angular/core';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { ProfileService, EnumModel, UpdateProfileRequest } from '../../../../core/services/profile.service';
import { finalize } from 'rxjs/operators';

@Component({
  selector: 'app-complete-profile',
  standalone: false,
  templateUrl: './complete-profile.component.html',
  styleUrls: ['./complete-profile.component.css']
})
export class CompleteProfileComponent implements OnInit {
  form!: FormGroup;
  isLoading = false;
  errorMessage = '';
  
  universities: EnumModel[] = [];
  departments: EnumModel[] = [];
  availableInterests: EnumModel[] = [];
  selectedAvatarFile: File | null = null;
  avatarPreviewUrl: string | null = null;
  hasAvatarError = false;

  selectedInterests: number[] = [];

  constructor(
    private fb: FormBuilder,
    private profileService: ProfileService,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.form = this.fb.group({
      firstName: ['', Validators.required],
      lastName: ['', Validators.required],
      bio: ['', [Validators.maxLength(300)]],
      university: [null],
      department: [null]
    });
    
    this.loadEnums();
    this.loadInitialProfile();
  }

  loadEnums(): void {
    this.profileService.getUniversities().subscribe({
      next: (res) => this.universities = res,
      error: (err) => console.error('Failed to load universities', err)
    });
    this.profileService.getDepartments().subscribe({
      next: (res) => this.departments = res,
      error: (err) => console.error('Failed to load departments', err)
    });
    this.profileService.getInterests().subscribe({
      next: (res) => this.availableInterests = res,
      error: (err) => console.error('Failed to load interests', err)
    });
  }

  loadInitialProfile(): void {
    this.profileService.getMyProfile().subscribe({
      next: (res) => {
        if (res.succeeded && res.data) {
          const foundUni = this.universities.find(u => u.name.replace(/\s+/g, '') === res.data.university?.replace(/\s+/g, ''));
          const foundDept = this.departments.find(d => d.name.replace(/\s+/g, '') === res.data.department?.replace(/\s+/g, ''));

          this.form.patchValue({
            firstName: res.data.firstName,
            lastName: res.data.lastName,
            bio: res.data.bio || '',
            university: foundUni ? foundUni.id : (res.data.university ? parseInt(res.data.university, 10) : null),
            department: foundDept ? foundDept.id : (res.data.department ? parseInt(res.data.department, 10) : null)
          });
          
          if (res.data.interests) {
            res.data.interests.forEach(interestName => {
              const foundInterest = this.availableInterests.find(i => i.name.replace(/\s+/g, '') === interestName.replace(/\s+/g, ''));
              if (foundInterest && !this.selectedInterests.includes(foundInterest.id)) {
                this.selectedInterests.push(foundInterest.id);
              }
            });
          }
          
          if (res.data.avatarUrl) {
             if (res.data.avatarUrl.includes('clovernote.blob.core.windows.net')) {
                const name = `${res.data.firstName || 'U'} ${res.data.lastName || ''}`;
                this.avatarPreviewUrl = `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=10B981&color=fff&size=256`;
             } else {
                this.avatarPreviewUrl = res.data.avatarUrl;
             }
          }
        }
      }
    });
  }

  onFileSelected(event: any): void {
    const file = event.target.files[0];
    if (file) {
      if (file.size > 5 * 1024 * 1024) {
        this.errorMessage = 'Image size must be less than 5MB.';
        return;
      }
      this.selectedAvatarFile = file;
      this.errorMessage = '';

      // Create preview
      const reader = new FileReader();
      reader.onload = () => {
        this.avatarPreviewUrl = reader.result as string;
      };
      reader.readAsDataURL(file);
    }
  }

  onAvatarError(): void {
    this.hasAvatarError = true;
  }

  toggleInterest(interestId: number): void {
    const idx = this.selectedInterests.indexOf(interestId);
    if (idx > -1) {
      this.selectedInterests.splice(idx, 1);
    } else {
      this.selectedInterests.push(interestId);
    }
  }

  isSelected(interestId: number): boolean {
    return this.selectedInterests.includes(interestId);
  }

  onSubmit(): void {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    const executeProfileUpdate = (avatarUrl?: string) => {
      const formValues = this.form.getRawValue();
      const payload: UpdateProfileRequest = {
        name: formValues.firstName,
        surname: formValues.lastName,
        bio: formValues.bio,
        avatarUrl: avatarUrl,
        universite: formValues.university ? Number(formValues.university) : undefined,
        departman: formValues.department ? Number(formValues.department) : undefined,
        interests: this.selectedInterests
      };

      this.profileService.updateProfile(payload).subscribe({
        next: (res) => {
          if (res.succeeded) {
            this.isLoading = false;
            this.router.navigate(['/profile']);
          } else {
            this.isLoading = false;
            this.errorMessage = res.message || 'An error occurred during profile update.';
          }
        },
        error: () => {
          this.isLoading = false;
          this.errorMessage = 'Failed to save profile. Please try again.';
        }
      });
    };

    // If there is an avatar selected, upload it first
    if (this.selectedAvatarFile) {
      this.profileService.uploadAvatar(this.selectedAvatarFile).subscribe({
        next: (uploadRes) => {
          if (uploadRes.succeeded) {
            executeProfileUpdate(uploadRes.data);
          } else {
            this.isLoading = false;
            this.errorMessage = uploadRes.message || 'Failed to upload avatar.';
          }
        },
        error: () => {
          this.isLoading = false;
          this.errorMessage = 'Error occurred during avatar upload.';
        }
      });
    } else {
      executeProfileUpdate(this.avatarPreviewUrl || undefined);
    }
  }

  skip(): void {
    this.router.navigate(['/feed']);
  }
}
