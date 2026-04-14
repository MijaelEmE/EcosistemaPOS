# Tasks: POS Pro Features

## Phase 1: Backend Infrastructure (Go)

- [x] 1.1 Create `backend/internal/domain/aggregate/shift.go` with `Shift` aggregate and validation (one open shift at a time).
- [x] 1.2 Define `ShiftStarted` and `ShiftEnded` events in `backend/internal/domain/event/shift.go`.
- [x] 1.3 Implement `StartShift` and `EndShift` commands in `backend/internal/domain/command/shift.go`.
- [x] 1.4 Update `SaleCreated` event in `backend/internal/domain/event/sale.go` to include `[]Payment` instead of a single method.
- [x] 1.5 Implement `ShiftHandler` in `backend/internal/usecase/command_handler/shift_handler.go`.
- [x] 1.6 Create API endpoints in `backend/internal/infrastructure/api/shift_handlers.go`: `POST /start`, `POST /end`, `GET /current`.

## Phase 2: Frontend Core Logic (Flutter & Drift)

- [x] 2.1 Update `pos_flutter/lib/data/local/db.dart` to include `Shifts` and `Sales` tables (Drift migration v3).
- [x] 2.2 Create `ShiftBloc` in `pos_flutter/lib/logic/shift_bloc.dart` to track `isOpen` state and initial balance.
- [x] 2.3 Modify `SaleBloc` in `pos_flutter/lib/logic/sale_bloc.dart` to manage a `List<Payment>` accumulator.
- [x] 2.4 Implement "Fiado" validation in `SaleBloc`: block `CREDIT` payment if `selectedCustomer` is null.
- [x] 2.5 Add `SaleRepository` logic to project completed sales into the local Drift database.

## Phase 3: UI Redesign (Touch-friendly)

- [ ] 3.1 Define 48px touch-target constants and high-contrast theme in `pos_flutter/lib/ui/style/app_style.dart`.
- [ ] 3.2 Redesign `CheckoutView` in `pos_flutter/lib/ui/pos/checkout_view.dart` to support a scrollable list of payments.
- [ ] 3.3 Implement the "Split Payment" selector UI (Cash, Card, Wallet, Fiado).
- [ ] 3.4 Integrate `CustomerSelector` into the `CheckoutView` specifically for "Fiado" payments.
- [ ] 3.5 Apply the 48x48 rule to all primary action buttons across the POS.

## Phase 4: History & Reprinting

- [x] 4.1 Create `HistoryView` in `pos_flutter/lib/ui/history/history_view.dart` querying local Drift data.
- [x] 4.2 Implement "Sale Detail" modal with "Reprint Receipt" button.
- [x] 4.3 Ensure `HistoryView` works offline by only querying the local projection.

## Phase 5: Testing & Verification

- [x] 5.1 Create unit tests for 'ShiftBloc' and 'HistoryBloc' in 'pos_flutter/test/'.
- [x] 5.2 Implement an integration test (shift_cycle_test.dart) covering: Start Shift -> Multiple sales (Split/Fiado) -> Verify local History -> End Shift.
- [x] 5.3 Verify that 'Fiado' (Credit) correctly requires a Customer ID in the BLoC logic.
- [x] 5.4 Check that the 48dp button rule is applied across all new screens.
