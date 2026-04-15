## Exploration: pos-ui-refinement-and-fixes

### Current State
1. **Navigation**: Uses a `NavigationRail` (desktop) and `NavigationBar` (mobile) with three fixed destinations: Venta, Caja, and Historial.
2. **Cart Bug**: Products are not added to the cart when tapped. Analysis reveals two issues:
   - `SaleBloc` requires a `shiftId` to allow adding items, but `SaleBloc` is never updated with the current `shiftId` from `ShiftBloc`. The `UpdateShiftId` event is only used in tests.
   - `CatalogScreen` doesn't observe `SaleState` for errors, so if `AddItem` fails (due to null `shiftId`), the user gets no feedback.
3. **Pricing Bug**: Prices saved in the Dashboard are not reflected correctly. Audit reveals a naming mismatch: Dashboard sends/expects `price` while Backend sends/expects `price_cents`. Since the backend uses `price_cents`, the `price` field from the dashboard is ignored, defaulting to 0.

### Affected Areas
- `pos_flutter/lib/ui/shell/main_navigation_shell.dart`: Needs a `Drawer` for secondary actions and a `BlocListener<ShiftBloc, ShiftState>` to sync the active `shiftId` to `SaleBloc`.
- `pos_flutter/lib/main.dart`: Needs to remove 'Caja' and 'Historial' from the main `destinations` list.
- `pos_flutter/lib/logic/sale_bloc.dart`: Needs to handle adding items more gracefully or ensure `shiftId` is always present when a shift is active.
- `dashboard/src/types/product.ts` & `dashboard/src/components/products/ProductForm.tsx`: Need to rename `price` to `price_cents` to match the backend.
- `dashboard/src/components/products/ProductList.tsx`: Needs to update field reference for display.

### Approaches
1. **Sync Shift to Sale Bloc** — Use `BlocListener` in `MainNavigationShell` to dispatch `UpdateShiftId` to `SaleBloc` whenever `ShiftState.currentShift` changes.
   - Pros: Fixes the root cause of the cart bug.
   - Cons: None.
   - Effort: Low

2. **Standardize Pricing Naming** — Rename all `price` references in the Dashboard to `price_cents`.
   - Pros: Full alignment with Backend and local DB convention.
   - Cons: Requires multi-file update in the dashboard.
   - Effort: Low

3. **Side Drawer for Navigation** — Move secondary views to a Material `Drawer`.
   - Pros: Minimalist UI, focuses on the Catalog.
   - Cons: Adds one extra tap for shift management.
   - Effort: Medium

### Recommendation
Fix the cart bug by syncing `shiftId` via `BlocListener`. Fix the pricing bug by renaming `price` to `price_cents` in the Dashboard. Refactor navigation to use a `Drawer` for 'Caja' and 'Historial'.

### Risks
- If `ShiftBloc` fails to load the current shift on startup, `SaleBloc` will remain locked.
- UI consistency in the Dashboard needs to be checked after renaming the price field.

### Ready for Proposal
Yes.
