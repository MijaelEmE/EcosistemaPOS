## Exploration: pos-ui-implementation

### Current State
The `pos_flutter` project has the foundational BLoC and Repository structure for sales but lacks a UI. The `SaleBloc` is currently limited to a single `CreateSaleEvent` and doesn't manage the lifecycle of an active cart. The database schema in Drift includes a `Products` table, but there's no repository to access it from the UI.

### Affected Areas
- `pos_flutter/lib/ui/`: New directory for all screens and widgets.
- `pos_flutter/lib/logic/sale_bloc.dart`: Needs expansion to manage `CartItem`s and `activeSale`.
- `pos_flutter/lib/data/repository/product_repository.dart`: New file to provide product data to the UI.
- `pos_flutter/lib/data/local/db.dart`: Might need helper methods for product queries.

### Approaches for Responsive POS UI

1. **Split-View Master-Detail (Recommended)**
   - **Description**: On tablets, show the Catalog (Grid) and Cart (Sidebar) simultaneously. On mobile, show the Catalog as the main view with a persistent Bottom Bar showing cart summary/button to expand.
   - **Pros**: Optimized for speed; standard in retail/hospitality.
   - **Cons**: Requires more care in layout management (e.g., `LayoutBuilder`).
   - **Effort**: Medium.

2. **Tabbed Navigation**
   - **Description**: Separate tabs for "Catalog", "Cart", and "Orders".
   - **Pros**: Simple mental model; easy to implement.
   - **Cons**: Slower workflow (extra taps to see the cart); poor use of tablet space.
   - **Effort**: Low.

### Handling Partial Payments or Discounts
- **Discounts**: Should be implemented at both item level (percentage/fixed) and sale level. The `SaleBloc` should calculate these in the state.
- **Partial Payments**: The checkout state should track `remainingAmount`. Users can add multiple `Payment` objects until `remainingAmount <= 0`.

### Recommendation
Implement the **Split-View** approach. It leverages tablet screen real estate effectively while remaining functional on mobile. Use `SaleBloc` as the "Source of Truth" for the active session.

### Risks
- **Concurrency**: Multiple UI updates (catalog search + cart add) must be handled gracefully by BLoC.
- **Offline Sync**: Ensure that while the UI is reactive to Drift, the sync service doesn't cause UI flickers during background updates.

### Ready for Proposal
Yes.
