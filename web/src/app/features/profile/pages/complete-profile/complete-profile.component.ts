import { Component, OnInit } from '@angular/core';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { ProfileService } from '../../../../core/services/profile.service';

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

  interests = [
    'Mathematics', 'Physics', 'Chemistry', 'Biology', 'Computer Science',
    'Literature', 'History', 'Philosophy', 'Economics', 'Psychology',
    'Engineering', 'Medicine', 'Law', 'Art', 'Music'
  ];
  selectedInterests: string[] = [];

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
      university: [''],
      department: ['']
    });
  }

  toggleInterest(interest: string): void {
    const idx = this.selectedInterests.indexOf(interest);
    if (idx > -1) {
      this.selectedInterests.splice(idx, 1);
    } else {
      this.selectedInterests.push(interest);
    }
  }

  isSelected(interest: string): boolean {
    return this.selectedInterests.includes(interest);
  }

  onSubmit(): void {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    const request = {
      ...this.form.value
    };

    this.profileService.updateProfile(request).subscribe({
      next: (res) => {
        this.isLoading = false;
        if (res.succeeded) {
          this.router.navigate(['/profile']);
        } else {
          this.errorMessage = res.message || 'An error occurred.';
        }
      },
      error: (err) => {
        this.isLoading = false;
        this.errorMessage = 'Failed to save profile. Please try again.';
      }
    });
  }

  skip(): void {
    this.router.navigate(['/feed']);
  }
}
