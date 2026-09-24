import { Component, OnInit } from '@angular/core';
import { AuthService } from '../../../features/auth/auth.service';

@Component({
  selector: 'app-admin-layout',
  standalone: false,
  templateUrl: './admin-layout.component.html',
  styleUrls: ['./admin-layout.component.css']
})
export class AdminLayoutComponent implements OnInit {
  userRoles: string[] = [];

  constructor(private authService: AuthService) {}

  ngOnInit(): void {
    this.userRoles = this.authService.getUserRoles();
  }

  isSuperAdmin(): boolean {
    return this.authService.hasRole('SuperAdmin');
  }

  isAdmin(): boolean {
    return this.authService.hasRole('Admin') || this.isSuperAdmin();
  }
}
