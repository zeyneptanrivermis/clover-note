import { Component } from '@angular/core';
import { ToastService, Toast } from '../../../core/services/toast.service';

@Component({
  selector: 'app-toast',
  standalone: false,
  template: `
    <div class="fixed top-6 right-6 z-[9999] flex flex-col gap-3 pointer-events-none">
      <div *ngFor="let t of toasts$ | async" 
        class="pointer-events-auto flex items-center gap-3 px-4 py-3 rounded-2xl shadow-xl border animate-scale bg-white border-slate-100 min-w-[280px] max-w-md">
        
        <div [ngClass]="{
          'text-green-500 bg-green-50': t.type === 'success',
          'text-rose-500 bg-rose-50': t.type === 'error',
          'text-amber-500 bg-amber-50': t.type === 'warning',
          'text-blue-500 bg-blue-50': t.type === 'info'
        }" class="w-8 h-8 rounded-full flex items-center justify-center flex-shrink-0">
          <svg *ngIf="t.type === 'success'" class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M5 13l4 4L19 7" />
          </svg>
          <svg *ngIf="t.type === 'error'" class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M6 18L18 6M6 6l12 12" />
          </svg>
          <svg *ngIf="t.type === 'info' || t.type === 'warning'" class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
          </svg>
        </div>

        <p class="flex-1 text-sm font-bold text-slate-800">{{ t.message }}</p>

        <button (click)="remove(t.id)" class="text-slate-300 hover:text-slate-500 transition-colors">
          <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
          </svg>
        </button>
      </div>
    </div>
  `
})
export class ToastComponent {
  toasts$: any;

  constructor(private toastService: ToastService) {
    this.toasts$ = this.toastService.toasts$;
  }

  remove(id: number): void {
    this.toastService.remove(id);
  }
}
