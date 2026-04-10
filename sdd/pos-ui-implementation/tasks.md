# Tasks: POS UI Implementation

## Repository Layer
- [x] 1.1 Create `pos_flutter/lib/data/repository/product_repository.dart` with methods to stream all products and search products from Drift.
- [x] 1.2 Implement `watchProducts()` in `ProductRepository` returning `Stream<List<Product>>`.
- [x] 1.3 Update `pos_flutter/lib/data/repository/sale_repository.dart` to support saving completed sales with their items to the `LocalEvents` table for sync.

## Bloc Logic
- [x] 2.1 Create `pos_flutter/lib/logic/models/cart_item.dart` with `productId`, `name`, `priceCents`, `quantity`, and `discountCents`.
- [x] 2.2 Refactor `pos_flutter/lib/logic/sale_event.dart`: Add `AddItem`, `RemoveItem`, `UpdateQuantity`, `StartCheckout`, `ConfirmPayment`.
- [x] 2.3 Refactor `pos_flutter/lib/logic/sale_state.dart`: Add `List<CartItem>`, `SaleStatus` enum, and getters for subtotal, taxes (10%), and total.
- [x] 2.4 Implement `SaleBloc` logic in `pos_flutter/lib/logic/sale_bloc.dart` to handle cart events and financial calculations.
- [x] 2.5 Implement reactive price updates in `SaleBloc`: Listen to `ProductRepository` streams to update cart item prices if they change in DB.
- [x] 2.6 Create `pos_flutter/lib/logic/product_bloc.dart` to manage catalog state (searching, filtering) using `ProductRepository`.

## UI Components
- [x] 3.1 Create `pos_flutter/lib/ui/pos/widgets/product_card.dart`: Optimized grid item showing product info and stock; handles tap to add.
- [x] 3.2 Create `pos_flutter/lib/ui/pos/widgets/cart_item_tile.dart`: List item with quantity increment/decrement and price details.
- [x] 3.3 Create `pos_flutter/lib/ui/pos/widgets/payment_selector.dart`: Interface for choosing payment method (Cash, Card, Wallet).
- [x] 3.4 Create `pos_flutter/lib/ui/pos/widgets/total_summary_card.dart`: Reactive display of subtotal, taxes, and final total.
- [x] 3.5 Create `pos_flutter/lib/ui/pos/widgets/product_grid.dart`: GridView builder for the product catalog with search integration.

## Views
- [x] 4.1 Implement `pos_flutter/lib/ui/pos/layout/pos_tablet_view.dart`: Split-screen layout (Left: Catalog, Right: Cart Summary).
- [x] 4.2 Implement `pos_flutter/lib/ui/pos/layout/pos_mobile_view.dart`: Single column catalog with a bottom bar for cart summary and sheet.
- [x] 4.3 Create `pos_flutter/lib/ui/pos/pos_screen.dart`: Entry point using `LayoutBuilder` to toggle between Tablet and Mobile views.
- [x] 4.4 Integrate `BlocProvider` and `BlocBuilder` in `PosScreen` to connect `SaleBloc` and `ProductBloc`.


## Testing / Verification
- [ ] 5.1 Unit tests for `SaleBloc`: Verify financial math (Scenario 2.1 - 2.4 in Spec).
- [ ] 5.2 Unit tests for `SaleBloc`: Verify state transitions (Scenario 3.1 - 3.3 in Spec).
- [ ] 5.3 Widget tests for `PosScreen`: Verify responsiveness and layout switching.
- [ ] 5.4 Integration test: Complete a full sale flow from adding item to "Completed" state.
