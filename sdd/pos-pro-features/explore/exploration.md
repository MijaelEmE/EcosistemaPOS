## Exploration: POS Pro Features (Split Payments, Cash Drawer, Fiado, Receipt History)

### Current State
- **Sales & Payments**: The current `SaleCreated` event and `CreateSale` command do not store payment information. Payments are implicitly handled or ignored.
- **Cash Drawer**: No system exists to track shifts (turnos) or cash balance.
- **UI**: The POS interface uses standard Flutter widgets and a simple `PaymentMethodSelector` that only allows selecting a single method.
- **Data Persistence**: Offline-first via Drift `LocalEvents`. There is no dedicated `Sales` table for history, making it hard to show past receipts without replaying events.

### Affected Areas
- `backend/internal/domain/command/sale.go` & `backend/internal/domain/event/sale.go`: Need to include a `Payments` slice.
- `backend/internal/usecase/command_handler/sale_handler.go`: Must handle the new payment data.
- `pos_flutter/lib/data/local/db.dart`: Needs new tables for `Shifts`, `Sales`, and `SaleItems`.
- `pos_flutter/lib/logic/models/payment_method.dart`: Add `fiado` to the enum.
- `pos_flutter/lib/ui/pos/checkout_view.dart` & `widgets/payment_selector.dart`: Redesign for split payments and customer selection.

### Approaches

#### 1. Split Payments Logic
- **Option A (Atomic)**: A sale is submitted only when the total is covered by one or more payments. The `SaleCreated` event contains all payments.
- **Option B (Incremental)**: `SaleCreated` starts the transaction, and `PaymentAdded` events follow.
- **Recommendation**: **Option A**. It's simpler for the current offline-first sync logic and ensures sales are "closed" before being persisted.

#### 2. Cash Drawer (Shift Management)
- **Design**: Introduce a `Shift` aggregate. 
- **Backend**: `ShiftStarted`, `ShiftTransactionAdded` (sale, cash in/out), and `ShiftEnded` events.
- **Frontend**: A "Caja" screen to start/end shifts and view current balance.

#### 3. 'Fiado' (Credit) Flow
- **Requirement**: Must associate a `CustomerID`.
- **Flow**: User selects 'Fiado' -> System checks for `CustomerID` -> If missing, prompts to select/create customer -> Sale is saved with `PaymentMethod.fiado`.

### Recommendation
- **Data Model**: Update `SaleCreated` to include `[]Payment`.
- **Shift API**: Implement a new `ShiftHandler` in Go and corresponding Drift tables.
- **UI**: Move to a "Card-based" payment list in the checkout screen, allowing multiple entries. Use `ScreenUtil` or similar for large, touch-friendly components.

### Risks
- **Sync Conflicts**: If multiple devices operate on the same Cash Drawer, ending a shift might cause conflicts. 
- **Security**: Ensuring that "Fiado" sales are correctly linked to customers to prevent loss of revenue.

### Ready for Proposal
Yes.
