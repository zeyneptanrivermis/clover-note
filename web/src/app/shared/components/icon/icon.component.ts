import { Component, Input } from '@angular/core';
import { CommonModule } from '@angular/common';
import { LucideDynamicIcon } from '@lucide/angular';

@Component({
  selector: 'app-icon',
  standalone: true,
  imports: [CommonModule, LucideDynamicIcon],
  template: `
    <svg
      [lucideIcon]="name"
      [size]="size"
      [strokeWidth]="strokeWidth"
      [class]="class"
      [color]="color">
    </svg>
  `,
  styles: [`
    :host {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      line-height: 0;
      flex-shrink: 0;
    }
  `]
})
export class IconComponent {
  @Input() name: string = '';
  @Input() size: number | string = 20;
  @Input() strokeWidth: number | string = 1.75;
  @Input() class: string = '';
  @Input() color: string = 'currentColor';
}
