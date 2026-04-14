# Proposal: POS Pro Features

## Intent
Transform the existing POS into a production-grade retail solution by adding critical financial controls (Cash Drawer), flexible payment options (Split Payments), and customer credit management (Fiado). This upgrade focuses on operational reliability and accessibility for high-volume environments.

## Scope

### In Scope
- **UI Accessibility**: Redesign key components with larger touch targets (min 48x48dp), high-contrast text, and a clean professional aesthetic.
- **Cash Drawer (Shifts)**:
    - API to open/close "Caja" (Shift).
    - Track initial balance, cash sales, and final balance.
    - Secure shift closure report.
- **Split Payments**:
    - Support for multiple payment methods in a single transaction (e.g., Cash + Card).
    - Validation that total payments meet or exceed the sale total.
- **Fiado (Credit)**:
    - Integration of 'Fiado' as a payment status.
    - Mandatory customer association for credit sales.
- **Receipt History**:
    - Local `Sales` table in Drift for instant access to past tickets.
    - Reprinting capability.

### Out of Scope
- Integration with physical credit card terminals (POS devices).
- Partial payments for 'Fiado' (debt collection) - this will be a separate feature.

## Approach

### Data Model Evolution
The core change is moving from a single implicit payment to an explicit list of payments:
```go
type Payment struct {
    Method     string // cash, card, wallet, fiado
    AmountCents int
    Reference  string // optional (e.g., last 4 digits of card)
}
```

### Cash Drawer API (Go)
```go
// Proposed Endpoints
POST /api/v1/commands/shifts/start { initial_balance }
POST /api/v1/commands/shifts/end   { final_balance }
GET  /api/v1/shifts/current        // Returns current shift or 404
```

### Reactive UI (Flutter)
- **BLoC**: `SaleBloc` will now maintain a `List<Payment>` in its state.
- **Drift**: We will introduce a "Local Projection" for Sales. When a `SaleCreated` event occurs, the `SaleRepository` will not only store the event but also populate a `Sales` table for history view.

## Affected Areas

| Area | Impact | Description |
|------|--------|-------------|
| `backend/internal/domain/event/` | Modified | Update `SaleCreated` to include `Payments`. |
| `backend/internal/domain/aggregate/` | New | Add `Shift` aggregate and events. |
| `pos_flutter/lib/data/local/db.dart` | Modified | Schema update (v3) to add `Shifts`, `Sales`, `SaleItems`. |
| `pos_flutter/lib/logic/sale_bloc.dart` | Modified | Add events: `AddPayment`, `RemovePayment`, `ClearPayments`. |
| `pos_flutter/lib/ui/pos/layout/` | Modified | Update padding, font sizes, and button styles. |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| Offline Shift Conflict | Medium | Ensure only one open shift can exist per device/user. Backend validates ShiftID. |
| Memory Leak in History | Low | Implement pagination for the local `Sales` table. |

## Rollback Plan
- Revert Drift schema version (requires migration script to drop tables).
- Revert Go domain models to previous `SaleCreated` structure (keeping it backward compatible by making `Payments` optional).

## Success Criteria
- [ ] User can complete a sale using two different payment methods.
- [ ] A shift cannot be ended if there are unsynced sales (optional, but recommended).
- [ ] Past receipts are viewable while offline.
- [ ] All buttons in the checkout flow meet the 48x48dp accessibility standard.
