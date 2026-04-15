# Proposal: POS Payments and Sharing

## Intent
Improve the checkout experience by allowing flexible split payments, supporting custom payment methods, and providing a professional PDF receipt that can be shared via popular messaging apps. This addresses the need for businesses to handle complex transactions and provide digital proof of purchase.

## Scope

### In Scope
- **Split Payments UI**: Redesign the `CheckoutScreen` to include an amount input for each payment entry.
- **Custom Payment Methods**: Implement a backend system to manage payment methods and a frontend mechanism to consume them.
- **PDF Receipt Generation**: Create a minimalist receipt layout using the `pdf` package in Flutter.
- **Native Sharing**: Integrate sharing functionality (WhatsApp/Telegram) using the `printing` package.
- **Backend Persistence**: Store custom payment methods in a dedicated PostgreSQL table via a projection worker.

### Out of Scope
- **Payment Gateway Integration**: No actual credit card processing or external API integrations for payments.
- **Email Receipts**: Only sharing via native system apps (messaging).
- **Physical Printing**: Only digital PDF generation and sharing (though the `printing` package supports it).

## Approach
- **Backend**: Implement `PaymentMethod` as an event-sourced entity with a projection for fast reads. This allows the user to define their own methods (e.g., "Transferencia", "QR Pay").
- **Frontend Models**: Refactor `PaymentMethod` from an `enum` to a `class` to support dynamic data from the backend while maintaining local defaults for common methods.
- **Frontend UI**: Update `CheckoutScreen` to use a numeric keyboard for amount entry when a method is selected. Show a clear summary of "Total", "Paid", and "Remaining".
- **Receipts**: Use a `ReceiptService` in Flutter that takes a `Sale` object and returns PDF bytes. This service will run offline.

## Affected Areas

| Area | Impact | Description |
|------|--------|-------------|
| `pos_flutter/lib/logic/models/payment_method.dart` | Modified | Enum to Class refactor. |
| `pos_flutter/lib/ui/features/checkout/checkout_screen.dart` | Modified | UI for split payments and PDF button. |
| `pos_flutter/lib/logic/sale_bloc.dart` | Modified | Updated flow for payments and confirmations. |
| `backend/internal/domain/repository/payment_method_repository.go` | New | Repository interface. |
| `backend/internal/infrastructure/persistence/postgres_payment_method_repository.go` | New | PostgreSQL implementation. |
| `backend/internal/usecase/projection_worker/payment_method_projection.go` | New | Event handler for payment methods. |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| Breaking changes in `PaymentMethod` enum | High | Perform a thorough refactor and update all tests to use the new class structure. |
| PDF generation performance | Low | Generate PDFs asynchronously and keep the layout minimalist. |
| Large number of payment methods | Low | Use a scrollable list or grid for method selection. |

## Rollback Plan
- Revert changes to `PaymentMethod` enum.
- Keep the `Payment` struct in `SaleCreated` event as it is (it's already a string-based method field, so it's compatible).

## Dependencies
- `pdf`: ^3.10.x (Flutter)
- `printing`: ^5.11.x (Flutter)
- `postgres`: Backend database

## Success Criteria
- [ ] User can add \$100 cash and \$200 card to a \$300 sale.
- [ ] Custom payment methods can be fetched from the backend and displayed in the UI.
- [ ] A PDF receipt is generated after the sale.
- [ ] The PDF can be shared to WhatsApp/Telegram from the app.
