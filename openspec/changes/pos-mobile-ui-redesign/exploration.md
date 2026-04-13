## Exploration: pos-mobile-ui-redesign

### Current State
- `PosMobileView`: Uses a standard `AppBar` and a `bottomNavigationBar` for summary and cart access. The layout is optimized for viewing products, but the cart interaction is hidden behind a button.
- `CheckoutDialog`: A popup `Dialog` with horizontal payment selection. Not ideal for one-handed vertical mobile use.
- `main.dart`: API host is hardcoded with platform-specific logic (`localhost` vs `10.0.2.2`), making it difficult to point to a physical server IP.

### Affected Areas
- `pos_flutter/lib/ui/pos/layout/pos_mobile_view.dart`: Needs complete restructuring of the top bar and removal of bottom bar.
- `pos_flutter/lib/ui/pos/widgets/checkout_dialog.dart`: Needs to be transformed into a full-screen vertical checkout view.
- `pos_flutter/lib/ui/pos/pos_screen.dart`: Needs to handle the transition to the new checkout view.
- `pos_flutter/lib/main.dart`: Needs a cleaner way to configure the API host.
- `pos_flutter/lib/ui/pos/widgets/payment_selector.dart`: Needs a vertical layout option.

### Approaches
1. **Loyverse-style Header** — Replace `AppBar` with a custom widget containing Ticket info and action buttons (SAVE/CHARGE).
   - Pros: Faster access to checkout, better visibility of current sale state.
   - Cons: Takes up more vertical space at the top.
   - Effort: Medium

2. **Vertical Checkout View** — Replace the `Dialog` with a full-screen `Scaffold` or a full-height `BottomSheet`.
   - Pros: Better for mobile ergonomics, more space for payment details.
   - Cons: Requires changing navigation/dialog logic in `PosScreen`.
   - Effort: Medium

3. **Configurable Host IP** — Introduce a top-level constant and optional environment variable support.
   - Pros: Easy deployment to physical devices.
   - Cons: None.
   - Effort: Low

### Recommendation
Implement the Loyverse-style header in `PosMobileView` and convert the `CheckoutDialog` into a vertical `CheckoutView`. The "CHARGE" button in the header will be the primary driver for the checkout flow. For `main.dart`, a simple `API_HOST` constant at the top of the file will suffice for now, with logic to use it in `baseUrl`.

### Risks
- Vertical space: The new header might push the product grid too far down on small screens.
- Navigation: Switching from a `Dialog` to a full-screen view in `PosScreen` needs to be handled carefully with `Navigator`.

### Ready for Proposal
Yes
