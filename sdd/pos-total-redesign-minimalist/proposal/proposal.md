# Change Proposal: pos-total-redesign-minimalist

## Intent
Transform the POS UI into a high-performance, minimalist interface focused on speed and clarity. The goal is to maximize the product catalog's visibility while keeping the checkout process secondary until needed.

## Scope
- **DELETE**: Entire contents of `pos_flutter/lib/ui/`.
- **IMPLEMENT**: New UI architecture based on a "Search-First" minimalist design.
- **PRESERVE**: All logic in `lib/logic/`, `lib/data/`, and `lib/core/` (excluding UI-specific core files).

## 1. Proposed Folder Structure
A feature-first structure that promotes scalability and separation of concerns:

```
pos_flutter/lib/ui/
├── core/               # Design System Foundation
│   ├── theme.dart      # ThemeData definition
│   ├── colors.dart     # Minimalist palette
│   └── typography.dart # Text styles
├── shared/             # Atomic & Molecular Widgets
│   ├── minimalist_button.dart
│   ├── search_bar.dart
│   └── product_tile.dart
├── features/           # Screen-level implementations
│   ├── catalog/        # Main view with Grid/List + Search
│   ├── cart/           # Slide-over cart (right-side)
│   ├── checkout/       # Focused payment screens
│   ├── history/        # Transaction log
│   └── shift/          # Shift management
└── main_screen.dart    # Main layout shell (ShellRoute if using GoRouter)
```

## 2. Minimalist Theme Constants

### Colors
- **Pure Background**: `#FFFFFF`
- **Surface**: `#F5F5F7` (Light gray for subtle separation)
- **Primary Text**: `#1D1D1F` (Near black for readability)
- **Secondary Text**: `#86868B` (Muted gray)
- **Accent**: `#000000` (High contrast actions)
- **Success**: `#24D164` (Clean green)

### Typography (Inter-inspired)
- **Display**: 32px, Bold, -0.5px letter spacing.
- **Header**: 20px, Semi-bold.
- **Body**: 16px, Regular, 1.5 line height.
- **Muted**: 14px, Medium, Secondary color.

### Spacing & Metrics
- **Base Unit**: 8px.
- **Safe Margins**: 24px (Mobile), 40px (Tablet).
- **Radius**: 12px (Soft but not overly round).

## 3. Interaction Flow

### Searching & Adding Items
1. **Entry**: User lands on the Catalog. The cursor is optionally auto-focused on the search bar (desktop/tablet).
2. **Search**: As the user types, the grid filters in real-time.
3. **Selection**: Tapping a product shows a brief ripple effect. The product name/price flashes subtly.
4. **Visual Feedback**: A small badge on a persistent 'Cart' floating action button (FAB) or a slim sidebar updates its count.
5. **Checkout**: A swipe from the right reveals the cart details and the 'Charge' button.

## 4. Preservation Strategy
- **BlocListeners**: Used at the feature level to handle navigation and snackbars.
- **BlocBuilders**: Scoped tightly to specific widgets (e.g., only the Cart count badge) to minimize rebuilds.
- **Repositories**: Injected via `RepositoryProvider` at the root, same as before.

## Next Steps
1. Approve this proposal.
2. Initialize the `lib/ui/core/` design system.
3. Re-implement the `MainScreen` with the new shell layout.
4. Port existing features one by one into the new `features/` directory.
