# Design: POS UI Refinement and Fixes

## Technical Approach

The design focuses on improving the POS user experience by simplifying navigation and resolving critical synchronization and pricing bugs.

1.  **Navigation Refactoring**: Transition from a persistent Navigation Rail/Bar to a hidden `AppDrawer`. This maximizes screen real estate for the `CatalogScreen`.
2.  **Bloc Synchronization**: Implement a `BlocListener` in the `MainNavigationShell` to bridge the `ShiftBloc` and `SaleBloc`. This ensures that `SaleBloc` always has the necessary `shiftId` to allow product additions.
3.  **Pricing Standardization**: Rename `price` to `price_cents` throughout the Dashboard and Backend Read Model (Postgres) to maintain consistency with the Core domain and prevent precision errors.
4.  **UI Feedback**: Implement a centralized listener in `CatalogScreen` for `SaleBloc` failures to provide immediate user feedback via Snackbars.

## Architecture Decisions

### Decision: Bloc-to-Bloc Communication via Shell Listener

**Choice**: Use `BlocListener<ShiftBloc, ShiftState>` in `MainNavigationShell` to dispatch `UpdateShiftId` to `SaleBloc`.
**Alternatives considered**:
*   **Direct Dependency**: Injecting `ShiftBloc` into `SaleBloc`. (Rejected: Increases coupling and complexity).
*   **Global Event Bus**: (Rejected: Harder to track and maintain).
**Rationale**: The `MainNavigationShell` is the parent of both screens and persists throughout the session. It is the natural place to coordinate cross-feature state updates without coupling the business logic of individual Blocs.

### Decision: Side Drawer for Secondary Navigation

**Choice**: Move 'Caja' (Shift), 'Historial' (History), and 'Configuración' (Settings) to an `AppDrawer`.
**Alternatives considered**:
*   **Persistent Sidebar**: (Rejected: Consumes too much space on small tablets/mobile).
*   **Bottom Navigation**: (Rejected: Less focus on the primary sales task).
**Rationale**: Standard Material Design pattern that keeps the UI clean and focused on the Catalog while keeping secondary tools easily accessible via the `AppBar`.

## Data Flow

### Shift Synchronization Flow

```
ShiftBloc (State Change)
    │
    ▼
MainNavigationShell (BlocListener)
    │
    ▼ (Dispatch UpdateShiftId)
SaleBloc (on<UpdateShiftId>)
    │
    ▼
SaleState (shiftId updated)
    │
    ▼
CatalogScreen (AddItem now succeeds)
```

### UI Feedback Flow

```
User -> CatalogScreen -> AddItem (SaleBloc)
                            │
                            ▼ (Shift is NULL)
                        SaleState (Status.failure, error: "Debe abrir caja...")
                            │
                            ▼
                        CatalogScreen (BlocListener)
                            │
                            ▼
                        Show Snackbar
```

## File Changes

### POS (Flutter)

| File | Action | Description |
|------|--------|-------------|
| `pos_flutter/lib/ui/shell/main_navigation_shell.dart` | Modify | Implement `AppDrawer`, `AppBar` with menu toggle, and `BlocListener<ShiftBloc, ShiftState>`. |
| `pos_flutter/lib/main.dart` | Modify | Update `destinations` list to include only 'Venta' (Catalog). |
| `pos_flutter/lib/ui/features/catalog/catalog_screen.dart` | Modify | Add `BlocListener<SaleBloc, SaleState>` to handle failures and show Snackbars. Add `AppBar` toggle if needed. |
| `pos_flutter/lib/logic/sale_bloc.dart` | Modify | Update error message to: "Debe abrir caja para iniciar una venta". |

### Dashboard (React)

| File | Action | Description |
|------|--------|-------------|
| `dashboard/src/types/product.ts` | Modify | Rename `price` field to `price_cents` in `Product` and `CreateProductInput`. |
| `dashboard/src/components/products/ProductList.tsx` | Modify | Update table rendering to use `product.price_cents`. |
| `dashboard/src/components/products/ProductForm.tsx` | Modify | Update `react-hook-form` registration and default values to use `price_cents`. |
| `dashboard/src/app/(dashboard)/products/page.tsx` | Modify | Update descriptive text. |

### Backend (Go)

| File | Action | Description |
|------|--------|-------------|
| `backend/internal/infrastructure/persistence/postgres_product_repository.go` | Modify | Update all SQL strings (`SELECT`, `INSERT`, `UPDATE`) to use `price_cents` column instead of `price`. |

## Interfaces / Contracts

### Updated Product Type (Dashboard)
```typescript
export interface Product {
  id: string;
  name: string;
  sku: string;
  price_cents: number; // Renamed from price
  category?: string;
  stock_quantity: number;
  created_at: string;
  updated_at: string;
}
```

### SaleBloc Event Dispatch
```dart
// Inside MainNavigationShell BlocListener
if (state.status == ShiftStatus.open && state.currentShift != null) {
  context.read<SaleBloc>().add(UpdateShiftId(state.currentShift!.id));
}
```

## Testing Strategy

| Layer | What to Test | Approach |
|-------|-------------|----------|
| Unit (Flutter) | `SaleBloc` Sync | Verify `UpdateShiftId` correctly updates the state. |
| Widget (Flutter) | `MainNavigationShell` Drawer | Verify drawer opens and contains the correct items. |
| Integration (Dashboard) | Product Form | Mock API call and verify `price_cents` is sent in the body. |
| Integration (Backend) | Postgres Repository | Run test suite against actual DB to verify `price_cents` column works. |

## Migration / Rollout

1.  **Database Migration**: Run a SQL migration to rename the `price` column to `price_cents` in the `products` table.
    ```sql
    ALTER TABLE products RENAME COLUMN price TO price_cents;
    ```
2.  **Deployment Order**:
    - Apply DB Migration.
    - Deploy Backend with updated repository logic.
    - Deploy Dashboard and POS.

## Open Questions

- [ ] Does the `SyncService` in Flutter need any updates for `price_cents`? (Investigate `pos_flutter/lib/data/local/db.dart`).
