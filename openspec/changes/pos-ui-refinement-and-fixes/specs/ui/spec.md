# Delta for UI

## ADDED Requirements

### Requirement: Bloc-to-Bloc Shift Sync
The system MUST ensure that the `SaleBloc` is updated with the current `shiftId` from `ShiftBloc` to allow adding items to a sale.

#### Scenario: Sync shiftId on navigation shell
- GIVEN the `MainNavigationShell` is active
- WHEN the `ShiftBloc` state changes to a state with a `currentShift`
- THEN the system MUST dispatch `UpdateShiftId(state.currentShift.id)` to `SaleBloc`.

### Requirement: Feedback for Missing Shift
The system MUST provide visual feedback when a user attempts to add an item to the cart without an active open shift.

#### Scenario: Add item without shift
- GIVEN there is no active open shift
- WHEN the user taps on a product tile to add it to the cart
- THEN the system SHALL display a Snackbar with the message "Debe abrir caja para iniciar una venta".

## MODIFIED Requirements

### Requirement: Navigation Structure
The system SHALL use a Side Drawer for secondary navigation items and keep the main view focused on the Catalog.

#### Scenario: Open App Drawer
- GIVEN the user is on the Catalog screen
- WHEN the user taps the menu icon in the top-left corner
- THEN the `AppDrawer` SHALL slide in from the left.

### Requirement: AppDrawer Items
The `AppDrawer` MUST contain the following navigation destinations:
1. **Catalog**: Main grid view.
2. **Shift (Caja)**: Shift management.
3. **History (Historial)**: Past transactions.
4. **Settings (Configuración)**: App settings.

(Previously: These items were in a fixed Sidebar or Bottom Navigation bar)
