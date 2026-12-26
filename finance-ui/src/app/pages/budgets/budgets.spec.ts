import { ComponentFixture, TestBed } from '@angular/core/testing';

import { Budgets } from './budgets';
import { AuthService } from '../../core/services/auth.service';
import { BudgetsService } from '../../core/services/budgets.service';
import { of } from 'rxjs';

describe('Budgets', () => {
  let component: Budgets;
  let fixture: ComponentFixture<Budgets>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [Budgets],
      providers: [
        { provide: AuthService, useValue: { isDemo: () => false } },
        { provide: BudgetsService, useValue: { getBudgets: () => of([]) } },
      ],
    }).compileComponents();

    fixture = TestBed.createComponent(Budgets);
    component = fixture.componentInstance;
    await fixture.whenStable();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
