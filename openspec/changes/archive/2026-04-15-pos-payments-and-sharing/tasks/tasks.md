# Tasks: pos-payments-and-sharing

## Phase 1: Backend & Infrastructure (Foundation)

- [x] 1.1 `backend/internal/domain/model/payment_method.go`: Define `PaymentMethod` struct with ID, Name, Icon, and IsDefault.
- [x] 1.2 `backend/internal/domain/repository/payment_method_repository.go`: Create `PaymentMethodRepository` interface.
- [x] 1.3 `backend/internal/infrastructure/persistence/postgres_payment_method_repository.go`: Implement `PostgresPaymentMethodRepository`.
- [x] 1.4 `backend/internal/infrastructure/api/handlers.go`: Implement `GetPaymentMethodsHandler` and register it in `router.go` at `/api/v1/payment-methods`.
- [x] 1.5 `backend/internal/usecase/projection_worker/payment_method_projection.go`: Implement projection worker to populate the `payment_methods` table from events.
- [x] 1.6 `pos_flutter/pubspec.yaml`: Add `pdf`, `printing`, `share_plus`, and `path_provider` dependencies.
- [x] 1.7 `pos_flutter/lib/data/local/db.dart`: Define `PaymentMethods` table and implement migration v4 (Drift).

## Phase 2: Flutter Core & Logic (Migration & Services)

- [x] 2.1 `pos_flutter/lib/logic/models/payment_method.dart`: Refactor `enum PaymentMethod` to `class PaymentMethod` with JSON serialization.
- [x] 2.2 `pos_flutter/lib/logic/models/payment_method.dart`: Add static constants for default methods (Cash, Card, Transfer) and a `fromEnum` helper for backward compatibility during refactor.
- [x] 2.3 `pos_flutter/lib/data/repository/payment_method_repository.dart`: Create `PaymentMethodRepository` for Drift persistence and API sync.
- [x] 2.4 `pos_flutter/lib/core/services/pdf_service.dart`: Create `PDFService` to generate receipt PDFs (Thermal 80mm and Standard A4).
- [x] 2.5 `pos_flutter/lib/core/services/share_service.dart`: Create `ShareService` using `share_plus` and `printing` for native sharing and printing.
- [x] 2.6 `pos_flutter/lib/logic/sale_bloc.dart`: Update `SaleState` to include `List<PaymentEntry>` and refactor `addPayment` to handle custom amounts.

## Phase 3: UI Implementation (Split Payments & Sharing)

- [x] 3.1 `pos_flutter/lib/ui/features/checkout/widgets/amount_entry_dialog.dart`: Implement a numeric keypad dialog for entering specific payment amounts.
- [x] 3.2 `pos_flutter/lib/ui/features/checkout/widgets/payment_list.dart`: Create a widget to show the current payment breakdown and remaining balance.
- [x] 3.3 `pos_flutter/lib/ui/features/checkout/checkout_screen.dart`: Update UI to integrate `PaymentList` and the `AmountEntryDialog`.
- [x] 3.4 `pos_flutter/lib/ui/features/checkout/checkout_screen.dart`: Add a "Share Receipt" button that triggers `PDFService` and `ShareService` after a successful sale.

## Phase 4: Testing & Verification

- [x] 4.1 `pos_flutter/test/logic/sale_bloc_test.dart`: Add unit tests for split payments (multiple methods, total validation).
- [x] 4.2 `pos_flutter/test/logic/payment_method_test.dart`: Add unit tests for `PaymentMethod` class and its JSON serialization.
- [x] 4.3 `pos_flutter/test/data/payment_method_repository_test.dart`: Add integration tests for Drift database and sync logic.
- [x] 4.4 `pos_flutter/test/ui/checkout_screen_test.dart`: Add widget tests for the new checkout flow and sharing buttons.
- [x] 4.5 Verify `PDFService` output structure and `ShareService` native intent invocation.
