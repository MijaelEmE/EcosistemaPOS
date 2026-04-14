# Delta for UI: pos-responsive-standardization

## ADDED Requirements

### Requirement: Responsive Shell (Navigation)
The system MUST implement an adaptive `ResponsiveScaffold` as the root navigation container to ensure consistent access to all modules across different device sizes.
- **Mobile (< 800px)**: MUST use a `BottomNavigationBar` and a `MobileHeader`.
- **Tablet/Desktop (>= 800px)**: MUST use a persistent `NavigationRail` (Sidebar).

#### Scenario: Mobile Layout
- GIVEN a screen width of 375px
- WHEN the application is rendered
- THEN the system SHALL display the `BottomNavigationBar`
- AND the `MobileHeader` MUST be visible.

#### Scenario: Tablet Layout
- GIVEN a screen width of 1024px
- WHEN the application is rendered
- THEN the system SHALL display the `NavigationRail` (Sidebar)
- AND the `BottomNavigationBar` MUST NOT be visible.

### Requirement: Unified Action Components
The system MUST use standardized, shared widgets for critical actions to ensure visual and functional parity.
- **ChargeButton**: MUST display the label "COBRAR" and maintain consistent styling across all layouts.
- **ShiftStatusIndicator**: MUST be visible in all navigation modes (Mobile Header and Tablet Sidebar).

#### Scenario: Consistent Labeling
- GIVEN any screen size
- WHEN the checkout button is rendered
- THEN it MUST display the text "COBRAR".

## MODIFIED Requirements

### Requirement: Mobile Header Component
The `MobileHeader` MUST integrate with the `ResponsiveScaffold` and use shared components like `ChargeButton` and `ShiftStatusIndicator` instead of local implementations.
(Updated to use unified shared widgets for consistent UX).

### Requirement: Accessibility Standards
The system MUST ensure that "Shift Management" and "History" are reachable on all screen sizes.
(Previously: inaccessible or inconsistent on tablet layouts).
