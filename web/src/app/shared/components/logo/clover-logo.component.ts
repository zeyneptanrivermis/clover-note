import { Component, Input } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  selector: 'app-clover-logo',
  standalone: true,
  imports: [CommonModule],
  template: `
    <svg [attr.width]="size" [attr.height]="size" viewBox="0 0 600 600" fill="none" xmlns="http://www.w3.org/2000/svg" class="inline-block transition-transform duration-200">
      <!-- 4 Static Geometric Clover Lobes (Our Custom Brand Mark) -->
      
      <!-- Top-Right Lobe (45 deg) -->
      <g transform="rotate(45 300 300)">
        <path d="M 300 300 C 365 170, 475 150, 495 255 C 505 345, 420 375, 300 300" fill="url(#logoGrad)" stroke="#19C37D" stroke-width="8" stroke-opacity="0.9"/>
        <path d="M 300 300 Q 410 258 485 300" stroke="#10B981" stroke-width="6" stroke-opacity="0.6"/>
        <circle cx="495" cy="255" r="12" fill="#047857" stroke="#19C37D" stroke-width="5"/>
        <circle cx="495" cy="255" r="5" fill="#ffffff"/>
      </g>

      <!-- Bottom-Right Lobe (135 deg) -->
      <g transform="rotate(135 300 300)">
        <path d="M 300 300 C 365 170, 475 150, 495 255 C 505 345, 420 375, 300 300" fill="url(#logoGrad)" stroke="#19C37D" stroke-width="8" stroke-opacity="0.9"/>
        <path d="M 300 300 Q 410 258 485 300" stroke="#10B981" stroke-width="6" stroke-opacity="0.6"/>
        <circle cx="495" cy="255" r="12" fill="#047857" stroke="#19C37D" stroke-width="5"/>
        <circle cx="495" cy="255" r="5" fill="#ffffff"/>
      </g>

      <!-- Bottom-Left Lobe (225 deg) -->
      <g transform="rotate(225 300 300)">
        <path d="M 300 300 C 365 170, 475 150, 495 255 C 505 345, 420 375, 300 300" fill="url(#logoGrad)" stroke="#19C37D" stroke-width="8" stroke-opacity="0.9"/>
        <path d="M 300 300 Q 410 258 485 300" stroke="#10B981" stroke-width="6" stroke-opacity="0.6"/>
        <circle cx="495" cy="255" r="12" fill="#047857" stroke="#19C37D" stroke-width="5"/>
        <circle cx="495" cy="255" r="5" fill="#ffffff"/>
      </g>

      <!-- Top-Left Lobe (315 deg) -->
      <g transform="rotate(315 300 300)">
        <path d="M 300 300 C 365 170, 475 150, 495 255 C 505 345, 420 375, 300 300" fill="url(#logoGrad)" stroke="#19C37D" stroke-width="8" stroke-opacity="0.9"/>
        <path d="M 300 300 Q 410 258 485 300" stroke="#10B981" stroke-width="6" stroke-opacity="0.6"/>
        <circle cx="495" cy="255" r="12" fill="#047857" stroke="#19C37D" stroke-width="5"/>
        <circle cx="495" cy="255" r="5" fill="#ffffff"/>
      </g>

      <!-- Central Core Hub -->
      <circle cx="300" cy="300" r="32" fill="#ffffff" stroke="#19C37D" stroke-width="8"/>
      <circle cx="300" cy="300" r="18" fill="#10B981"/>
      <circle cx="300" cy="300" r="8" fill="#ffffff"/>

      <defs>
        <radialGradient id="logoGrad" cx="0.5" cy="0.5" r="0.5" fx="0.5" fy="0.5">
          <stop offset="0%" stop-color="#19C37D" stop-opacity="0.25"/>
          <stop offset="100%" stop-color="#10B981" stop-opacity="0.05"/>
        </radialGradient>
      </defs>
    </svg>
  `
})
export class CloverLogoComponent {
  @Input() size: number = 28;
}
