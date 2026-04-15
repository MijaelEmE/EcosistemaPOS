# Proposal: pos-ui-refinement-and-fixes

## Intent

Improve the POS user experience by simplifying navigation to focus on the Catalog, and resolve critical bugs preventing products from being added to the cart and prices from being saved correctly.

## Scope

### In Scope
- **Side Drawer**: Move 'Caja' and 'Historial' views to a hidden Side Drawer.
- **Cart Sync**: Fix the bug where products cannot be added to the cart by syncing the `shiftId` from `ShiftBloc` to `SaleBloc`.
- **Pricing Standard**: Rename `price` to `price_cents` in the Dashboard to align with Backend and local DB conventions.
- **UI Aesthetic**: Maintain and enhance the minimalist UICore aesthetic.

### Out of Scope
- Redesigning the 'Caja' or 'Historial' screens themselves.
- Changing the backend's pricing logic.

## Approach

1. **Navigation Refactor**:
   - Remove 'Caja' and 'Historial' from the `MainNavigationShell` destinations.
   - Implement a standard Material `Drawer` in `MainNavigationShell`.
   - Add a menu icon to the `CatalogScreen` header to open the drawer.

2. **Cart Bug Fix (Syncing Blocs)**:
   - Add a `BlocListener<ShiftBloc, ShiftState>` in `MainNavigationShell`.
   - When a shift is opened (or loaded), dispatch `UpdateShiftId(state.currentShift.id)` to `SaleBloc`.
   - This ensures `SaleBloc` always has the active `shiftId` required to add items.

3. **Pricing Bug Fix (Standardization)**:
   - Perform a global rename in the Dashboard: `price` -> `price_cents`.
   - Update `Product` interface in `dashboard/src/types/product.ts`.
   - Update `ProductForm` registration and labels.
   - Update `ProductList` display logic.

## Affected Areas

| Area | Impact | Description |
|------|--------|-------------|
| `pos_flutter/lib/main.dart` | Modified | Update `destinations` list for `MainNavigationShell`. |
| `pos_flutter/lib/ui/shell/main_navigation_shell.dart` | Modified | Add `Drawer` and `BlocListener<ShiftBloc, ShiftState>`. |
| `dashboard/src/types/product.ts` | Modified | Rename `price` to `price_cents`. |
| `dashboard/src/components/products/ProductForm.tsx` | Modified | Update form fields to use `price_cents`. |
| `dashboard/src/components/products/ProductList.tsx` | Modified | Update display to use `price_cents`. |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| `shiftId` not syncing on startup | Low | `ShiftBloc` already loads the current shift on creation; the listener will catch the initial state if handled correctly. |
| Navigation discoverability | Medium | Use a clear, standard menu icon. |
| Dashboard field mismatch | Low | Thoroughly update all types and components. |

## Rollback Plan

Revert git changes to previous stable commit.

## Dependencies

- None.

## Success Criteria

- [ ] Products can be successfully added to the cart in the POS.
- [ ] Prices saved in the Dashboard persist correctly and match the POS.
- [ ] 'Caja' and 'Historial' are accessible via a Side Drawer.
- [ ] Main POS view shows only the Catalog.
