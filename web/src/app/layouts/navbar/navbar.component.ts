import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

@Component({
  selector: 'app-navbar',
  standalone: false,
  templateUrl: './navbar.component.html',
  styleUrl: './navbar.component.css'
})
export class NavbarComponent implements OnInit {
  searchQuery: string = '';
  currentDate: Date = new Date();
  showNotifications: boolean = false;
  showProfileMenu: boolean = false;
  notifications: Array<{id: number, message: string, time: string, read: boolean}> = [];
  profile: {name: string, email: string, avatar: string} = {
    name: 'User Name',
    email: 'user@example.com',
    avatar: 'https://via.placeholder.com/40'
  };

  ngOnInit(): void {
    this.initializeNotifications();
  }

  initializeNotifications(): void {
    this.notifications = [
      {id: 1, message: 'Yeni not oluşturuldu', time: '5 dakika önce', read: false},
      {id: 2, message: 'Bir kategori paylaşıldı', time: '30 dakika önce', read: false},
      {id: 3, message: 'Sistem güncellemesi tamamlandı', time: '2 saat önce', read: true}
    ];
  }

  onSearch($event: Event): void {
    const event = $event as KeyboardEvent;
    if (event.key === 'Enter') {
      console.log('Search for:', this.searchQuery);
      // İmlıy etmek için search logic burada çağrılabilir
    }
  }

  toggleNotifications(): void {
    this.showNotifications = !this.showNotifications;
    this.showProfileMenu = false;
  }

  toggleProfileMenu(): void {
    this.showProfileMenu = !this.showProfileMenu;
    this.showNotifications = false;
  }

  markNotificationAsRead(id: number): void {
    const notification = this.notifications.find(n => n.id === id);
    if (notification) {
      notification.read = true;
    }
  }

  clearNotifications(): void {
    this.notifications = [];
    this.showNotifications = false;
  }

  logout(): void {
    console.log('Logging out...');
    // localStorage'dan token temizle ve login sayfasına yönlendir
    this.showProfileMenu = false;
  }
}
