## Exploration: pos-responsive-standardization

### Current State
The application uses a `LayoutBuilder` in `PosScreen` to switch between `PosMobileView` and `PosTabletView` at an 800px threshold. 
- **Mobile**: Uses `MobileHeader` which includes access to `ShiftManagementScreen` (leading icon) and `HistoryScreen` (actions icon). The "Charge" button is integrated into the header.
- **Tablet/Desktop**: Uses `PosTabletView`. It has a custom `CatalogAppBar` that ONLY provides a search icon, completely missing access to Shift Management and History. The "Charge" button is located in a `TotalSummaryCard` on the right panel.
- **Modules**: `HistoryScreen` is a separate `Scaffold` that doesn't share the same navigation structure as POS.
- **UI Inconsistency**: The "Charge" button has different labels ("COBRAR" vs "Checkout") and styles across layouts.

### Affected Areas
- `pos_flutter/lib/ui/pos/pos_screen.dart` — Main entry point that needs to use a common wrapper.
- `pos_flutter/lib/ui/pos/layout/pos_tablet_view.dart` — Needs to remove its own AppBar and integrate with Sidebar.
- `pos_flutter/lib/ui/pos/layout/pos_mobile_view.dart` — Needs to use the common wrapper.
- `pos_flutter/lib/ui/history/history_screen.dart` — Needs to follow the responsive pattern (Sidebar on large screens).
- `pos_flutter/lib/ui/pos/widgets/total_summary_card.dart` — Button label and style unification.
- `pos_flutter/lib/ui/pos/widgets/mobile_header.dart` — Needs to be part of the common wrapper.
- `pos_flutter/lib/ui/widgets/main_responsive_wrapper.dart` (New) — To handle Sidebar vs Mobile toggle.
- `pos_flutter/lib/ui/widgets/navigation_sidebar.dart` (New) — Sidebar for large screens.

### Approaches
1. **Unified Responsive Wrapper** — Create a `MainResponsiveWrapper` that takes a `body` and handles the navigation (Sidebar or MobileHeader) based on screen width.
   - Pros: Maximum code reuse, consistent UX across all modules, single point of truth for navigation logic.
   - Cons: Requires refactoring existing screens to fit into the wrapper.
   - Effort: Medium

2. **Per-Screen Responsive Layouts** — Maintain separate layouts for each screen but ensure they all implement the same Sidebar/Header.
   - Pros: Less refactoring of current screen structures.
   - Cons: Code duplication for navigation logic, harder to maintain consistency.
   - Effort: Medium

### Recommendation
**Approach 1 (Unified Responsive Wrapper)** is highly recommended. It ensures that any new module automatically follows the professional responsive standard and solves the missing access to Shift Management on tablets by providing a global sidebar.

### Risks
- **Navigation State**: Managing the active tab/screen in the sidebar might require a simple router or state management if not using a standard Flutter Router.
- **MobileHeader Complexity**: The `MobileHeader` in POS currently contains POS-specific buttons (Ticket/Charge). The wrapper must allow for screen-specific actions in the header.

### Ready for Proposal
Yes. The exploration confirms the current gaps and provides a clear path for standardization.
