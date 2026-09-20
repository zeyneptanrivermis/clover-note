import {
  Component,
  Input,
  Output,
  EventEmitter,
  ElementRef,
  HostListener,
  OnInit,
  OnChanges,
  SimpleChanges
} from '@angular/core';

export interface MultiSelectItem {
  id: number | string;
  name: string;
}

@Component({
  selector: 'app-searchable-multiselect',
  standalone: false,
  templateUrl: './searchable-multiselect.component.html',
  styleUrl: './searchable-multiselect.component.css'
})
export class SearchableMultiSelectComponent implements OnInit, OnChanges {
  @Input() items: MultiSelectItem[] = [];
  @Input() selectedIds: (number | string)[] = [];
  @Input() placeholder = 'Select options...';
  @Input() searchPlaceholder = 'Search...';
  @Input() label?: string;
  @Input() hint?: string;

  @Output() selectedIdsChange = new EventEmitter<(number | string)[]>();
  @Output() itemToggled = new EventEmitter<{ id: number | string; selected: boolean }>();

  isOpen = false;
  searchQuery = '';

  constructor(private elementRef: ElementRef) {}

  ngOnInit(): void {}

  ngOnChanges(changes: SimpleChanges): void {}

  get filteredItems(): MultiSelectItem[] {
    if (!this.searchQuery.trim()) {
      return this.items;
    }
    const q = this.searchQuery.toLowerCase().trim();
    return this.items.filter(item => item.name.toLowerCase().includes(q));
  }

  get selectedItems(): MultiSelectItem[] {
    const set = new Set(this.selectedIds);
    return this.items.filter(item => set.has(item.id));
  }

  get selectedCount(): number {
    return this.selectedIds?.length || 0;
  }

  toggleDropdown(): void {
    this.isOpen = !this.isOpen;
    if (this.isOpen) {
      this.searchQuery = '';
    }
  }

  closeDropdown(): void {
    this.isOpen = false;
    this.searchQuery = '';
  }

  isSelected(id: number | string): boolean {
    return this.selectedIds.includes(id);
  }

  toggleItem(id: number | string, event?: Event): void {
    if (event) {
      event.stopPropagation();
    }
    const set = new Set(this.selectedIds);
    const wasSelected = set.has(id);
    if (wasSelected) {
      set.delete(id);
    } else {
      set.add(id);
    }
    const updated = Array.from(set);
    this.selectedIds = updated;
    this.selectedIdsChange.emit(updated);
    this.itemToggled.emit({ id, selected: !wasSelected });
  }

  removeItem(id: number | string, event: Event): void {
    event.stopPropagation();
    this.toggleItem(id);
  }

  clearAll(event?: Event): void {
    if (event) {
      event.stopPropagation();
    }
    this.selectedIds = [];
    this.selectedIdsChange.emit([]);
  }

  @HostListener('document:click', ['$event'])
  onDocumentClick(event: MouseEvent): void {
    if (!this.elementRef.nativeElement.contains(event.target)) {
      this.closeDropdown();
    }
  }

  @HostListener('keydown.escape')
  onEscape(): void {
    this.closeDropdown();
  }
}
