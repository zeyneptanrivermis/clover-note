import { Component, Input } from '@angular/core';
import { LanguageService } from '../../../../core/services/language.service';

@Component({
  selector: 'app-auth-layout',
  standalone: false,
  templateUrl: './auth-layout.component.html',
  styleUrls: ['./auth-layout.component.css']
})
export class AuthLayoutComponent {
  @Input() badgeTitleKey: string = 'AUTH.STUDENT_BADGE';
  @Input() badgeDescKey: string = 'AUTH.STUDENT_BADGE_DESC';
  @Input() heroTitleKey: string = 'AUTH.HERO_TITLE';
  @Input() heroDescKey: string = 'AUTH.HERO_DESC';

  constructor(public langService: LanguageService) {}
}
