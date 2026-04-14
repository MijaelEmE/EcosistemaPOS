# Design: POS Pro Features

## Technical Approach

We are evolving the POS from a simple transaction system to a robust financial tool. This involves:
1.  **Shift Management**: Explicit cash drawer sessions in both Backend (Domain/Persistence) and Frontend (Global Bloc).
2.  **Split Payments**: Transitioning from a single `payment_method` to a `List<Payment>` model.
3.  **Local Persistence**: Implementing Drift-based projections for offline-first sale history and reprinting.
4.  **UI Standards**: Applying a strict 48x48 touch-target rule and a high-contrast theme.

## Architecture Decisions

### Decision: Shift-Locked Sales
**Choice**: Block all sale-related BLoC events (AddItem, StartCheckout) if no shift is open.
**Alternatives considered**: Warn user but allow sale.
**Rationale**: Financial accountability. A sale without an open shift creates "floating money" that is hard to audit.

### Decision: Local-First Projection for History
**Choice**: Use Drift to project `SaleCreated` events into a relational `Sales` table immediately.
**Alternatives considered**: Fetch history from Backend on demand.
**Rationale**: POS must be functional in low-connectivity areas. Offline reprinting is a core requirement.

### Decision: Payment Accumulator Logic
**Choice**: Move the "Charged" state to the `SaleBloc`.
**Alternatives considered**: Separate `PaymentBloc`.
**Rationale**: Payments are inherently tied to a specific Sale transaction. Keeping them in `SaleBloc` simplifies the validation logic (Total vs. Sum of Payments).

## Data Flow

### Shift Life Cycle
```
UI (StartShift) ──→ ShiftBloc ──→ Backend (StartShift Command) ──→ EventStore (ShiftStarted)
                                                                       │
                                                                       └─→ Projection (Active Shift)
```

### Sale with Split Payments
```
SaleBloc (AddPayment) ──→ Validate (Sum >= Total) ──→ ConfirmPayment ──→ SaleRepository
                                                                           │
                                                                           ├─→ Local DB (Sales Projection)
                                                                           └─→ Backend (CreateSale Command)
```

## File Changes

### Backend (Go)
| File | Action | Description |
|------|--------|-------------|
| `backend/internal/domain/aggregate/shift.go` | Create | Shift aggregate with business rules. |
| `backend/internal/domain/event/shift.go` | Create | `ShiftStarted`, `ShiftEnded` events. |
| `backend/internal/domain/command/shift.go` | Create | `StartShift`, `EndShift` commands. |
| `backend/internal/domain/event/sale.go` | Modify | Update `SaleCreated` to include `[]Payment`. |
| `backend/internal/usecase/command_handler/shift_handler.go` | Create | Logic for starting/ending shifts. |
| `backend/internal/infrastructure/api/shift_handlers.go` | Create | HTTP endpoints for shifts. |

### Frontend (Flutter)
| File | Action | Description |
|------|--------|-------------|
| `pos_flutter/lib/data/local/db.dart` | Modify | Add `Shifts`, `Sales`, `SaleItems` tables. Migration v3. |
| `pos_flutter/lib/logic/shift_bloc.dart` | Create | Manages cash drawer session state. |
| `pos_flutter/lib/logic/sale_bloc.dart` | Modify | Implement `List<Payment>` accumulator and validation. |
| `pos_flutter/lib/ui/style/app_style.dart` | Create | Centralized spacing and sizing constants (48px rule). |
| `pos_flutter/lib/ui/pos/checkout_view.dart` | Modify | Add payment list and split payment selector. |

## Interfaces / Contracts

### Backend: Shift JSON
```json
{
  "id": "uuid",
  "user_id": "uuid",
  "initial_balance": 1000,
  "status": "OPEN",
  "start_time": "ISO8601"
}
```

### Sale: Payment Model
```dart
class Payment {
  final String method; // cash, card, wallet, fiado
  final int amountCents;
  final String? customerId; // Required if method == 'fiado'
}
```

## Testing Strategy

| Layer | What to Test | Approach |
|-------|-------------|----------|
| Unit (Go) | Shift aggregate rules | Only one open shift allowed. |
| Unit (Flutter) | SaleBloc validation | Ensure sale can't complete if total > payments. |
| Integration | End-to-end checkout | Open Shift -> Add Items -> Split Payment (Cash + Card) -> Close Shift. |

## Migration / Rollout
- **DB Migration**: Drift `onUpgrade` from v2 to v3.
- **Backend**: Postgres `ALTER TABLE sales` (if needed) or keep EventStore flexible.

## Open Questions
- [ ] Should shift closure be blocked if there are pending local events (offline sales)?
- [ ] Minimum initial balance required? (Currently: any value >= 0).
