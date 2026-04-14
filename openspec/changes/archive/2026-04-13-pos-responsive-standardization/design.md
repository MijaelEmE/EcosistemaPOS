# Design: pos-responsive-standardization

## Technical Approach

We will implement a unified `ResponsiveScaffold` as the root navigation shell of the POS application. This shell will dynamically switch between a `BottomNavigationBar` (Mobile) and a `NavigationRail` (Tablet/Desktop) using a `LayoutBuilder`.

To ensure feature parity and consistency:
- All primary modules (Venta, Caja, Historial, Productos) will be reachable via the global navigation.
- Critical UI components like the `COBRAR` button and the shift status indicator will be extracted into shared widgets.
- The `PosTabletView` will be refactored to integrate with the Sidebar, removing its local `AppBar` in favor of a cleaner dual-pane layout that fits within the global shell.

## Architecture Decisions

### Decision: Adaptive Shell Implementation

**Choice**: Use `ResponsiveScaffold` as the top-level widget.
**Alternatives considered**: Screen-level adaptation (what we have now).
**Rationale**: Screen-level adaptation leads to code duplication and inconsistent header/navigation behavior. A top-level shell ensures that navigation state and common elements (like the shift indicator) are managed once and remain consistent.

### Decision: Unified Action Button

**Choice**: Extract the checkout logic into a `ChargeButton` widget.
**Alternatives considered**: Passing callbacks to various summary cards.
**Rationale**: The "COBRAR" label and its visual style (success green, specific font weight) must be identical across mobile and tablet. A shared widget enforces this consistency ruthlessly.

### Decision: Shift Status in Navigation

**Choice**: Place the `ShiftStatusIndicator` in the `NavigationRail`'s leading section and in the `MobileHeader`.
**Alternatives considered**: Only showing it on the 'Caja' screen.
**Rationale**: The shift status is a "Pro" feature that must be visible at all times to avoid operational errors (e.g., trying to sell with a closed shift).

## Data Flow

The `ResponsiveScaffold` will listen to navigation index changes and render the selected module.

```
ResponsiveScaffold (Root)
├── LayoutBuilder
│   ├── width < 800  => Scaffold(bottomNavigationBar, body: ActivePage)
│   └── width >= 800 => Scaffold(Row(NavigationRail, body: ActivePage))
└── BlocListeners (Shift, Sale)
```

## File Changes

| File | Action | Description |
|------|--------|-------------|
| `pos_flutter/lib/ui/widgets/responsive_scaffold.dart` | Create | Root adaptive shell with Material 3 NavigationRail. |
| `pos_flutter/lib/ui/widgets/charge_button.dart` | Create | Unified "COBRAR" button. |
| `pos_flutter/lib/ui/widgets/shift_status_indicator.dart` | Create | Shared indicator icon for shift status. |
| `pos_flutter/lib/ui/pos/pos_screen.dart` | Modify | Remove `LayoutBuilder` and delegate to `ResponsiveScaffold`. |
| `pos_flutter/lib/ui/pos/layout/pos_tablet_view.dart` | Modify | Refactor to remove redundant `CatalogAppBar` and use `ResponsiveScaffold`. |
| `pos_flutter/lib/ui/pos/widgets/mobile_header.dart` | Modify | Replace inline buttons with `ChargeButton` and `ShiftStatusIndicator`. |
| `pos_flutter/lib/main.dart` | Modify | Update `home` to use `ResponsiveScaffold`. |

## Interfaces / Contracts

```dart
// New ResponsiveScaffold Destination
class NavigationDestinationData {
  final String label;
  final IconData icon;
  final Widget screen;
  
  const NavigationDestinationData({
    required this.label,
    required this.icon,
    required this.screen,
  });
}
```

## Testing Strategy

| Layer | What to Test | Approach |
|-------|-------------|----------|
| Unit | Breakpoint Logic | Test `ResponsiveScaffold` with different `BoxConstraints`. |
| Integration | Navigation Flow | Verify navigation to 'Caja' and 'Historial' from Sidebar. |
| UI | Consistency | Verify `ChargeButton` label is "COBRAR" on both layouts. |

## Migration / Rollout

No data migration required. UI changes will be active immediately upon deployment.

## Open Questions

- [ ] Should 'Productos' link to the local product catalog or just a placeholder for now? (Assuming placeholder/basic list).
- [ ] Do we want the Sidebar to be collapsable or always persistent on Tablet (800-1200)? (Design choice: persistent slim rail).
