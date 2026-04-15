# Tasks: pos-ui-refinement-and-fixes

## Phase 1: Navigation Refactor (DONE)
- [x] 1.1 Remove 'Caja' and 'Historial' from `MainNavigationShell` destinations.
- [x] 1.2 Implement `AppDrawer` in `MainNavigationShell`.
- [x] 1.3 Add menu icon to `CatalogScreen` to open the drawer.

## Phase 2: Cart Sync Fix (DONE)
- [x] 2.1 Add `BlocListener<ShiftBloc, ShiftState>` in `MainNavigationShell`.
- [x] 2.2 Dispatch `UpdateShiftId` to `SaleBloc` when shift changes.
- [x] 2.3 Update `SaleBloc` to handle `UpdateShiftId` and store `shiftId`.
- [x] 2.4 Add `BlocListener<SaleBloc, SaleState>` in `CatalogScreen` for error feedback.

## Phase 3: Pricing Standardization (DONE)
- [x] 3.1 Rename `price` to `price_cents` in `dashboard/src/types/product.ts`.
- [x] 3.2 Update `ProductForm.tsx` to use `price_cents`.
- [x] 3.3 Update `ProductList.tsx` to use `price_cents`.
- [x] 3.4 Update `postgres_product_repository.go` to use `price_cents` column.

## Phase 4: Verification
- [x] 4.1 Create a verification script (`verify-fixes.sh`) that tests the end-to-end price flow: Dashboard-like POST -> Backend DB check -> POS API check.
- [x] 4.2 Run a widget test in Flutter (`bloc_sync_test.dart`) to verify that `SaleBloc` receives the `shiftId` from `ShiftBloc` correctly.
- [x] 4.3 Manually verify that the Side Drawer opens and correctly navigates to Shift and History.
