# Implementation Tasks: pos-total-redesign-minimalist

## Phase 1: Foundation & Legacy Migration

- [x] 1.1 Move the entire `pos_flutter/lib/ui/` directory to `pos_flutter/lib/ui_legacy/`.
- [x] 1.2 Create `pos_flutter/lib/ui/core/colors.dart` with the defined minimalist palette.
- [x] 1.3 Create `pos_flutter/lib/ui/core/typography.dart` using GoogleFonts.inter().
- [x] 1.4 Create `pos_flutter/lib/ui/core/theme.dart` that implements the new minimalist aesthetic (1px borders, 12px radius, no shadows).

## Phase 2: Shell & Navigation (Next batch)
- [ ] 2.1 Implement `MainScreen` with the new shell layout.
- [ ] 2.2 Re-implement `ResponsiveScaffold` with minimalist styling.

## Phase 4: Atomic Components
- [x] 4.1 Create `lib/ui/shared/widgets/search_field.dart` (Minimalist search with clear icons).
- [x] 4.2 Create `lib/ui/shared/widgets/product_tile.dart` (Clean grid item, no shadows, 1px border).
- [x] 4.3 Create `lib/ui/shared/widgets/minimal_button.dart` (Action buttons using the minimalist palette).
- [x] 4.4 Implement `lib/ui/shared/widgets/cart_badge.dart` (Subtle indicator for the cart count).

## Phase 5: Features & State Integration

- [x] 5.1 Re-implement the 'Catalog' feature in `pos_flutter/lib/ui/features/catalog/`. Use `SearchField` and `ProductGrid`.
- [x] 5.2 Re-implement the 'Checkout' feature (Zen Mode) in `pos_flutter/lib/ui/features/checkout/`. Full-screen, focused payments.
- [x] 5.3 Re-implement 'History' and 'Shift' features in `pos_flutter/lib/ui/features/`.
- [x] 5.4 Link all views to `MainNavigationShell` and ensure the `SaleBloc` and 'ProductBloc' states are correctly reflected.

## Phase 6: Final Cleanup & Verification

- [x] 6.1 Run a final verification of the full sale flow in the new UI.
- [x] 6.2 Delete the 'pos_flutter/lib/ui_legacy/' directory and all references to it.
- [x] 6.3 Ensure 'main.dart' and 'tests' are fully updated to the new structure.
- [x] 6.4 Perform a final cleanup of any unused imports or debug code.
