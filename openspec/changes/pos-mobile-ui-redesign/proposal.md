# Proposal: pos-mobile-ui-redesign

## Intent

Redesign the mobile POS interface to align with the Loyverse vertical style, improving ergonomics and speed of service for smartphone users. Also, simplify the configuration of the backend API host for easier deployment on physical devices.

## Scope

### In Scope
- Redesign `PosMobileView` with a top-mounted "Ticket Header" (Items count, SAVE button, CHARGE button with total).
- Remove `bottomNavigationBar` in mobile view.
- Update `main.dart` to use a configurable `API_HOST` constant.
- Redesign `CheckoutDialog` into a vertical `CheckoutView` (full-screen or full-height sheet).
- Update `PaymentMethodSelector` to support a vertical list layout.
- Ensure the "CHARGE" button in the header triggers the checkout flow.

### Out of Scope
- Redesigning the tablet layout (`PosTabletView`).
- Adding new payment methods.
- Modifying the backend API.

## Approach

1. **Custom Ticket Header**: Create a new widget in `ui/pos/widgets/` to serve as the top bar for mobile, replacing the standard `AppBar`. This header will display the current ticket state and primary actions.
2. **Vertical Checkout**: Transform the existing `CheckoutDialog` into a dedicated screen-like widget that occupies the full screen. This will follow a top-to-bottom flow: Total -> Payment Method List -> Confirm Button.
3. **State Management**: Utilize the existing `SaleBloc` and `SaleStatus.checkout` to drive the UI transitions.
4. **Environment Config**: Refactor `main.dart` to centralize the `baseUrl` construction based on a new `kApiHost` constant.

## Affected Areas

| Area | Impact | Description |
|------|--------|-------------|
| `pos_flutter/lib/ui/pos/layout/pos_mobile_view.dart` | Modified | Complete restructuring of the top and bottom sections. |
| `pos_flutter/lib/ui/pos/widgets/checkout_dialog.dart` | Modified/Renamed | Transformation from dialog to full-screen vertical view. |
| `pos_flutter/lib/ui/pos/pos_screen.dart` | Modified | Update navigation logic for checkout. |
| `pos_flutter/lib/main.dart` | Modified | Implementation of configurable host IP. |
| `pos_flutter/lib/ui/pos/widgets/payment_selector.dart` | Modified | Addition of vertical layout support. |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| Small screen overflow | Medium | Use `SingleChildScrollView` in the ticket header and checkout view. |
| Navigation complexity | Low | Use standard `Navigator.push` or `showModalBottomSheet`. |
| Breaking Tablet view | Low | Ensure changes are isolated to mobile-specific widgets or guarded by layout checks. |

## Rollback Plan

Revert to the previous git commit. The changes are strictly UI-related and don't involve database migrations or permanent data changes.

## Dependencies

- None.

## Success Criteria

- [ ] `PosMobileView` header shows "Ticket (N items)", "SAVE", and "CHARGE $XX.XX".
- [ ] Tapping "CHARGE" opens the vertical checkout view.
- [ ] Checkout view shows payment methods in a vertical list.
- [ ] API host can be changed by editing a single constant in `main.dart`.
- [ ] App remains fully functional on both mobile and tablet widths.
