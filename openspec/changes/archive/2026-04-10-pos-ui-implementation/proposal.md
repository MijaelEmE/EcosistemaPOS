# Proposal: pos-ui-implementation

## Intent
Implement a modern, responsive POS interface for the `pos_flutter` application that connects to the Drift-based local database and uses BLoC for state management. This will enable cashiers to perform sales operations efficiently on both tablets and mobile devices.

## Scope

### In Scope
- **Responsive Layout**: Implementation of a Split-View (Tablet) and Stacked (Mobile) layout.
- **Product Catalog**: Reactive grid/list view with search and category filtering.
- **Shopping Cart**: Real-time cart management (Add/Remove/Quantity) with automatic calculation of subtotals and totals.
- **Checkout Flow**: Support for multiple payment methods and sale finalization.
- **Data Integration**: Creation of `ProductRepository` and expansion of `SaleBloc` to manage active sale state.

### Out of Scope
- Receipt printing (Physical/PDF).
- Barcode scanner integration (via Camera/Hardware).
- Refund/Return processing.
- Inventory management (Adding/Editing products from POS).

## Approach
1. **Repository Layer**: Implement `ProductRepository` in `lib/data/repository/` to fetch and stream products from Drift.
2. **State Management**:
   - Refactor `SaleBloc` to handle `CartItem` list and `ActiveSale` state.
   - Implement `ProductBloc` for catalog searching and filtering.
3. **UI Layer**:
   - Use `LayoutBuilder` to toggle between `PosTabletView` and `PosMobileView`.
   - Implement atomic components (ProductCard, CartItemTile, PaymentSummary).
   - Use `BlocBuilder` for reactive UI updates from Drift streams.

## Affected Areas

| Area | Impact | Description |
|------|--------|-------------|
| `pos_flutter/lib/data/repository/product_repository.dart` | New | Abstraction for Drift product table. |
| `pos_flutter/lib/logic/sale_bloc.dart` | Modified | Added cart management logic. |
| `pos_flutter/lib/logic/sale_state.dart` | Modified | Added `ActiveSale` state with items. |
| `pos_flutter/lib/logic/sale_event.dart` | Modified | Added `AddItem`, `RemoveItem`, `UpdateQuantity` events. |
| `pos_flutter/lib/ui/` | New | Directory for all POS screens and components. |
| `pos_flutter/lib/main.dart` | New | App initialization and DI. |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| UI lag with large catalogs | Low | Use pagination or `ListView.builder` / `GridView.builder`. |
| State inconsistency | Medium | Use BLoC as single source of truth; avoid local widget state for cart. |
| Drift stream overhead | Low | Use `distinct()` on streams to avoid unnecessary rebuilds. |

## Rollback Plan
Revert changes to `SaleBloc` and delete the `ui/` directory. Since no database migrations are planned, code-only revert is sufficient.

## Dependencies
- `flutter_bloc` (Already present)
- `drift` (Already present)
- `uuid` (Already present)

## Success Criteria
- [ ] Catalog displays products from database.
- [ ] Tapping a product adds it to the cart correctly.
- [ ] Cart total updates automatically when quantities change.
- [ ] Checkout completes and saves a sale event to the local database.
- [ ] UI layout switches correctly between mobile and tablet widths.
