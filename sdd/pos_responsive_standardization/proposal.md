# Proposal: pos-responsive-standardization

## Intent
Standardize the responsive behavior of the POS application to ensure a professional and consistent UX across all devices (Mobile, Tablet, Desktop). Currently, the tablet layout lacks critical navigation (Shift Management and History), and the Sale UI buttons are inconsistent between layouts.

## Scope

### In Scope
- Implement a `MainResponsiveWrapper` to handle global navigation.
- Implement a `NavigationSidebar` for large screens (tablets/desktop) with links to POS, History, and Shift Management.
- Standardize the `MobileHeader` to use the same branding and integrated actions.
- Fix missing 'Shift Management' access on tablet/desktop layouts.
- Unify the 'Sale' UI: use consistent button labels ("COBRAR"), colors, and behavior across all layouts.
- Update `PosScreen` and `HistoryScreen` to use the new responsive architecture.

### Out of Scope
- Redesigning the internal logic of the modules (Logic/BLoC).
- Adding new features to the POS or History modules beyond UI standardization.
- Backend changes.

## Approach
Create a unified navigation shell (`MainResponsiveWrapper`) that conditionally renders a Sidebar (Large Screens) or a Bottom/Top Header (Mobile). This wrapper will encapsulate the main content area. Screens like POS and History will be updated to be "body" components within this wrapper.
The Sidebar will provide persistent access to Shift status and Management, resolving the current accessibility bug on large screens.

## Affected Areas

| Area | Impact | Description |
|------|--------|-------------|
| `pos_flutter/lib/ui/widgets/main_responsive_wrapper.dart` | New | Global container for responsive navigation. |
| `pos_flutter/lib/ui/widgets/navigation_sidebar.dart` | New | Sidebar component for desktop/tablet. |
| `pos_flutter/lib/ui/pos/pos_screen.dart` | Modified | Switched to use `MainResponsiveWrapper`. |
| `pos_flutter/lib/ui/history/history_screen.dart` | Modified | Updated to follow responsive shell pattern. |
| `pos_flutter/lib/ui/pos/layout/pos_tablet_view.dart` | Modified | Removed redundant AppBar, adjusted layout for sidebar. |
| `pos_flutter/lib/ui/pos/widgets/total_summary_card.dart` | Modified | Standardized button label ("COBRAR") and style. |
| `pos_flutter/lib/ui/pos/widgets/mobile_header.dart` | Modified/Refactored | Integrated into the common wrapper. |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| Navigation state desync | Low | Use a simple screen index or the existing Navigator state. |
| Header action collision | Medium | Ensure the wrapper allows screens to inject their own AppBar actions (like "Ticket" and "Charge" in POS). |

## Rollback Plan
- Revert changes to `PosScreen` and `HistoryScreen`.
- Restore the `CatalogAppBar` in `pos_tablet_view.dart`.

## Dependencies
- None.

## Success Criteria
- [ ] Shift Management is accessible on screens wider than 800px.
- [ ] Sidebar is visible and functional on large screens.
- [ ] "COBRAR" button is used consistently in both Mobile and Tablet layouts.
- [ ] Navigation to History works from both Sidebar (Desktop) and Header (Mobile).
