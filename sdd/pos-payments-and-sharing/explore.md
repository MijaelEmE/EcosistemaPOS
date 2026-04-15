## Exploration: POS Payments and Sharing

### Current State
The POS system handles payments using a hardcoded `PaymentMethod` enum (cash, card, wallet, credit) in Flutter and strings in the Go backend.
- **Split Payments**: The `CheckoutScreen` allows adding multiple payments, but it currently defaults to the `remainingCents` for each new payment, making it difficult to specify custom amounts for each method (e.g., \$500 cash and \$200 card).
- **PDF/Sharing**: There is currently no PDF generation or sharing functionality.
- **Backend Persistence**: Payments are stored as a slice of `Payment` structs within the `SaleCreated` event. There is no central registry for custom payment methods.

### Affected Areas
- `pos_flutter/lib/logic/models/payment_method.dart` — Change from enum to class to support custom methods.
- `pos_flutter/lib/ui/features/checkout/checkout_screen.dart` — Add amount input for split payments and PDF sharing button.
- `pos_flutter/lib/logic/sale_bloc.dart` — Update to handle dynamic payment methods and new UI flow.
- `backend/internal/domain/event/sale.go` — Update/Verify `Payment` struct compatibility.
- `backend/internal/infrastructure/persistence/` — Add `payment_methods` projection and repository.
- `backend/internal/usecase/projection_worker/` — Add `PaymentMethodProjectionWorker`.

### Approaches

#### 1. PDF Generation Library
- **Approach**: Use `pdf` for generation and `printing` for sharing/preview.
- **Pros**: Offline-ready, industry standard, provides native OS share sheet (WhatsApp/Telegram), high customization.
- **Cons**: PDF layout uses a custom DSL (similar to Flutter but not identical).
- **Effort**: Medium.

#### 2. Custom Payment Methods Storage
- **Approach**: Event-sourced management + PostgreSQL projection.
- **Pros**: Consistent with the existing architecture, allows audit trail of changes, scales well.
- **Cons**: More boilerplate than a simple CRUD.
- **Effort**: Medium.

#### 3. Split Payment UI
- **Approach**: Add a numeric keypad/input to `CheckoutScreen` when a payment method is selected.
- **Pros**: Precise control over amounts, minimalist design.
- **Cons**: Requires more screen space or a modal.
- **Effort**: Low/Medium.

### Recommendation
1.  **PDF**: Use `pdf` package for document construction and `printing` for the native sharing intent. This ensures "offline-ready" and easy "WhatsApp/Telegram" integration without manual API calls.
2.  **Custom Payment Methods**: Implement as a new projection table in the backend. In Flutter, migrate `PaymentMethod` to a class that can be initialized from a JSON response or built-in defaults.
3.  **UI**: Improve `CheckoutScreen` by adding an amount input field (keyboard-like) that defaults to `remainingCents` but allows modification before "Adding" the payment entry.

### Risks
- **Backward Compatibility**: Changing `PaymentMethod` from an enum to a class will require updates across many files and tests.
- **Layout on Small Screens**: The split payment accumulator might take up too much vertical space on smaller mobile devices.

### Ready for Proposal
Yes — the architecture for both backend and frontend is clear, and the library choices are industry standard for Flutter.
