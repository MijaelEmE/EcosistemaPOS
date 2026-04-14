# Tasks: pos-responsive-standardization

## Phase 1: Foundation (Done)
- [x] 1.1 Create `ResponsiveScaffold` adaptive shell.
- [x] 1.2 Create `ChargeButton` unified checkout component.
- [x] 1.3 Create `ShiftStatusIndicator` shared widget.

## Phase 2: Integration (Done)
- [x] 2.1 Update `PosScreen` and `PosTabletView` to use `ResponsiveScaffold`.
- [x] 2.2 Update `main.dart` to use the new shell.

## Phase 3: Visual Polish
- [x] 3.1 Ensure visual consistency between `NavigationRail` and `MobileHeader` themes.

## Phase 4: Verification
- [x] 4.1 Create a responsive widget test (`responsive_flow_test.dart`) that checks:
    - Sidebar visibility when width > 800px.
    - BottomNav visibility when width < 800px.
    - Shift Management accessibility in both layouts.
- [x] 4.2 Verify that the `COBRAR` button behaves identically in Tablet and Mobile.
