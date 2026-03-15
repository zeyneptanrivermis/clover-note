import { Component, OnInit } from '@angular/core';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { ProfileService, EnumModel } from '../../../../core/services/profile.service';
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
  availableInterests: EnumModel[] = [
    { id: 0, name: 'Sanat' }, { id: 1, name: 'Yazılım' }, { id: 2, name: 'Futbol' },
    { id: 3, name: 'Basketbol' }, { id: 4, name: 'Tenis' }, { id: 5, name: 'Voleybol' },
    { id: 6, name: 'Müzik' }, { id: 7, name: 'Kitap' }, { id: 8, name: 'Yazarlık' },
    { id: 9, name: 'Seyahat' }, { id: 10, name: 'Yemek' }, { id: 11, name: 'Bahçe' },
    { id: 12, name: 'Fotoğraf' }, { id: 13, name: 'Dans' }, { id: 14, name: 'Balıkçılık' },
    { id: 15, name: 'Oyun' }, { id: 16, name: 'Yoga' }, { id: 17, name: 'Meditasyon' },
    { id: 18, name: 'Spor' }, { id: 19, name: 'Bisiklet' }, { id: 20, name: 'Yüzme' },
    { id: 21, name: 'Koşu' }, { id: 22, name: 'Çizim' }, { id: 23, name: 'Heykel' },
    { id: 24, name: 'Oyunculuk' }, { id: 25, name: 'Şarkılama' }, { id: 26, name: 'Kuş Gözlemi' },
    { id: 27, name: 'Astronomi' }, { id: 28, name: 'Satranç' }, { id: 29, name: 'Bulmaca' },
    { id: 30, name: 'Koleksiyon' }, { id: 31, name: 'Moda' }, { id: 32, name: 'Blog' },
    { id: 33, name: 'Podcast' }, { id: 34, name: 'Gönüllülük' }, { id: 35, name: 'Kendin Yap' },
    { id: 36, name: 'Marangozluk' }, { id: 37, name: 'Örgü' }, { id: 38, name: 'Dikiş' },
    { id: 39, name: 'Pastacı' }, { id: 40, name: 'Sihirbazlık' }, { id: 41, name: 'Fizik' },
    { id: 42, name: 'Mühendislik' }, { id: 43, name: 'Kaykay' }, { id: 44, name: 'Snowboard' },
    { id: 45, name: 'Kayak' }, { id: 46, name: 'Kamp' }, { id: 47, name: 'Yabancı Dil' },
    { id: 48, name: 'Kaligrafi' }, { id: 49, name: 'Şiir' }, { id: 50, name: 'Animasyon' },
    { id: 51, name: 'Tarih' }, { id: 52, name: 'Model Yapımı' }, { id: 53, name: 'Robotik' },
    { id: 54, name: 'Hukuk' }, { id: 55, name: 'Masa Oyunları' }, { id: 56, name: 'Kağıt Oyunları' },
    { id: 57, name: 'Yatırım' }, { id: 58, name: 'Tıp' }, { id: 59, name: 'Ev Birası' },
    { id: 60, name: 'Origami' }, { id: 61, name: 'Matematik' }, { id: 62, name: 'Felsefe' }
  ];
  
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
      firstName: [{value: '', disabled: true}, Validators.required],
      lastName: [{value: '', disabled: true}, Validators.required],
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
  }

  loadInitialProfile(): void {
    this.profileService.getMyProfile().subscribe({
      next: (res) => {
        if (res.succeeded && res.data) {
          this.form.patchValue({
            firstName: res.data.firstName,
            lastName: res.data.lastName
          });
          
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
      const payload = {
        bio: formValues.bio,
        avatarUrl: avatarUrl,
        universite: formValues.university ? Number(formValues.university) : undefined,
        departman: formValues.department ? Number(formValues.department) : undefined
      };

      this.profileService.updateProfile(payload).subscribe({
        next: (res) => {
          if (res.succeeded) {
            // After profile update, update interests
            if (this.selectedInterests.length > 0) {
              this.profileService.updateInterests(this.selectedInterests).subscribe({
                next: () => this.router.navigate(['/profile']),
                error: () => {
                  this.isLoading = false;
                  this.errorMessage = 'Profile saved, but failed to save interests.';
                }
              });
            } else {
              this.isLoading = false;
              this.router.navigate(['/profile']);
            }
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
