# Tasks: pos-mobile-ui-redesign

## Phase 1: Foundation (Infrastructure)

- [x] 1.1 Create `pos_flutter/lib/core/config.dart` with `AppConfig` class handling `apiHost`, `apiPort`, and `baseUrl`.
- [x] 1.2 Refactor `pos_flutter/lib/main.dart` to use `AppConfig.baseUrl` for `SyncService` initialization.
- [ ] 1.3 Update existing tests in `pos_flutter/test/` to align with the new configuration pattern if necessary.

## Phase 2: Components (Mobile UI Elements)

- [x] 2.1 Create `pos_flutter/lib/ui/pos/widgets/mobile_header.dart`.
    - Implement `PreferredSizeWidget` interface.
    - Layout: `Row` with "Ticket (n)" badge, "SAVE" text button, and "CHARGE $total" elevated button.
- [ ] 2.2 Create `pos_flutter/lib/ui/pos/widgets/ticket_overlay.dart`.
    - Implement as a `Positioned` or `SlideTransition` widget to be used within a `Stack`.
    - Display current cart items and a "Close" button.
- [x] 2.3 Modify `pos_flutter/lib/ui/pos/widgets/payment_selector.dart` to support vertical layout.
    - Add an `isVertical` property (default false).
    - Use `Column` instead of `Row` when `isVertical` is true.

## Phase 3: Views (Layout & Navigation)

- [x] 3.1 Create `pos_flutter/lib/ui/pos/layout/checkout_view.dart`.
    - Full-screen `Scaffold` with its own `AppBar` ("Checkout").
    - Vertical list of payment methods using `PaymentMethodSelector(isVertical: true)`.
    - "Confirm Payment" button at the bottom.
- [x] 3.2 Modify `pos_flutter/lib/ui/pos/layout/pos_mobile_view.dart`.
    - Replace standard `Scaffold.appBar` with `MobileHeader`.
    - Wrap the body in a `Stack` to include `TicketOverlay` visibility logic.
- [x] 3.3 Update `pos_flutter/lib/ui/pos/pos_screen.dart`.
    - Add logic to return `CheckoutView` when `state.status == SaleStatus.checkout` and the platform is mobile.

## Phase 4: Logic & Wiring (Events & States)

- [x] 4.1 Add `SaveSale` event to `pos_flutter/lib/logic/sale_event.dart`.
- [x] 4.2 Implement `on<SaveSale>` handler in `pos_flutter/lib/logic/sale_bloc.dart`.
- [x] 4.3 Connect `MobileHeader` buttons to `SaleBloc`:
- [x] 4.4 Create a widget test (pos_mobile_view_test.dart) to verify that 'MobileHeader' is present on mobile devices and absent on tablets.
- [x] 4.5 Verify the full sale flow in mobile view: Add item -> Click Charge -> Finish payment in CheckoutView.

## Phase 5: Testing & Verification

- [x] 5.1 Clean up any hardcoded IPs or debug prints.
- [x] 5.2 Unit Test: Create `pos_flutter/test/core/config_test.dart` to verify `AppConfig` dynamic URL resolution.
- [x] 5.3 Widget Test: Create `pos_flutter/test/ui/pos/widgets/mobile_header_test.dart` to verify item count and total display.
- [x] 5.4 Integration Test: Verify the full flow on mobile (Select product -> Charge -> Select Payment -> Confirm).
- [x] 5.5 Verification: Ensure "SAVE" button persists the sale and clears the current cart.
- [x] 5.6 Ensure the 'CheckoutView' handles the back button correctly (returns to Draft).
