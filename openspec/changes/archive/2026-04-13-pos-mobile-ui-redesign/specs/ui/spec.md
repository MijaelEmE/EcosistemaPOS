# Delta for UI

## ADDED Requirements

### Requirement: Mobile Header Component

The system MUST implement a top-mounted `MobileHeader` widget in `PosMobileView`, replacing the standard `AppBar` on mobile devices.

#### Scenario: Display item count and total
- GIVEN an active sale with 5 items and a total of $25.50
- WHEN the mobile view is rendered
- THEN the "Ticket" button SHALL display "Ticket (5)"
- AND the "CHARGE" button SHALL display "CHARGE $25.50"

### Requirement: Ticket List Interaction

The "Ticket" button MUST provide access to the detailed list of items in the current sale.

#### Scenario: Toggle ticket details
- GIVEN the mobile view is active
- WHEN the user taps the "Ticket" button
- THEN the system SHALL display the item list (overlay or slide-down)
- AND the background product grid SHALL be dimmed or hidden.

### Requirement: Save Action

The "SAVE" button MUST allow the user to persist the current sale as a draft for later retrieval.

#### Scenario: Save draft
- GIVEN a sale with items
- WHEN the user taps the "SAVE" button
- THEN the system MUST save the sale to the local database as `Draft`
- AND the current sale state MUST be cleared for a new transaction.

## MODIFIED Requirements

### Requirement: Checkout View (replacing Dialog)

The system MUST transition from a modal `CheckoutDialog` to a full-screen vertical `CheckoutView` for mobile devices.
(Previously: The checkout was handled via a centered popup dialog).

#### Scenario: Navigate to Checkout
- GIVEN a sale in `Draft` state with at least one item
- WHEN the user taps the "CHARGE" button in the header
- THEN the system MUST navigate to the full-screen `CheckoutView`
- AND the sale state MUST transition to `Checkout`.

#### Scenario: Vertical Payment Selection
- GIVEN the `CheckoutView` is open
- WHEN the payment methods are displayed
- THEN they MUST be listed in a vertical scrollable list to maximize tap area on mobile.
