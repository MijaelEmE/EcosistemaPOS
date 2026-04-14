# POS UI Specification

## Purpose
Define the technical requirements, business logic, and reactive behavior for the POS user interface, ensuring a consistent and reliable checkout experience.

## 1. UI Models

### CartItem
The system MUST define a `CartItem` model to represent products in the active sale.
- **productId**: UUID (MUST match `id` in Drift `products` table)
- **name**: String (Snapshot of product name at time of addition)
- **price**: int (Price in cents)
- **quantity**: int (Positive integer)
- **discount**: int (Discount in cents per unit)

### PaymentMethod
The system MUST define a `PaymentMethod` model for processing transactions.
- **type**: Enum (CASH, CARD, WALLET, CREDIT)
- **amount**: int (Amount in cents)
- **timestamp**: Timestamp (NOT NULL)
- **metadata**: JSON (Optional)

## 2. Business Rules

### Requirement: Calculate Cart Financials
The system SHALL automatically calculate the financial state of the cart whenever items or payments change.

#### Scenario: Subtotal calculation
- GIVEN a cart with 2 items: "Soda" ($1.50 x 2) and "Bread" ($2.00 x 1)
- WHEN the subtotal is calculated
- THEN the result MUST be $5.00 (500 cents)

#### Scenario: Taxes calculation
- GIVEN a subtotal of $5.00 and a tax rate of 10%
- WHEN taxes are calculated
- THEN the result MUST be $0.50 (50 cents)

#### Scenario: Total calculation
- GIVEN a subtotal of $5.00, taxes of $0.50, and a discount of $1.00
- WHEN the total is calculated
- THEN the result MUST be $4.50 (450 cents)

#### Scenario: Remaining balance calculation
- GIVEN a total of $10.00 and a payment of $7.00
- WHEN the remaining balance is calculated
- THEN the result MUST be $3.00 (300 cents)

## 3. Sale State Machine

### Requirement: Manage Sale Transitions
The system MUST enforce valid transitions between sale states.

#### Scenario: Draft to Checkout
- GIVEN a sale in `Draft` state with at least one item
- WHEN the user initiates the checkout process
- THEN the sale state MUST transition to `Checkout`
- AND the cart contents MUST become read-only

#### Scenario: Checkout to Processing
- GIVEN a sale in `Checkout` state where `RemainingBalance == 0`
- WHEN the user confirms the sale
- THEN the sale state MUST transition to `Processing`

#### Scenario: Processing to Completed
- GIVEN a sale in `Processing` state
- WHEN the transaction is successfully recorded in the local database
- THEN the sale state MUST transition to `Completed`

## 4. Reactive Behavior

### Requirement: React to Product Database Changes
The system MUST update the active UI based on real-time changes in the Drift `products` table.

#### Scenario: Price update in active cart
- GIVEN an active cart containing "Soda" at $1.50
- WHEN the price of "Soda" is updated to $2.00 in the `products` table
- THEN the UI MUST reflect the new price in the cart automatically
- AND recalculate all totals.

#### Scenario: Stock depletion
- GIVEN a product "Bread" with 0 stock in the `products` table
- WHEN the product catalog is displayed
- THEN the "Add to cart" action for "Bread" MUST be disabled.

## 5. Mobile Experience

### Requirement: Mobile Header Component
The `MobileHeader` MUST integrate with the `ResponsiveScaffold` and use shared components like `ChargeButton` and `ShiftStatusIndicator` instead of local implementations.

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

### Requirement: Checkout View (replacing Dialog)
The system MUST transition from a modal `CheckoutDialog` to a full-screen vertical `CheckoutView` for mobile devices.

#### Scenario: Navigate to Checkout
- GIVEN a sale in `Draft` state with at least one item
- WHEN the user taps the "CHARGE" button in the header
- THEN the system MUST navigate to the full-screen `CheckoutView`
- AND the sale state MUST transition to `Checkout`.

#### Scenario: Vertical Payment Selection & Split Payments
- GIVEN the `CheckoutView` is open
- WHEN the payment methods are displayed
- THEN they MUST be listed in a vertical scrollable list to maximize tap area on mobile.
- AND the UI MUST display a list of all current payments with the ability to remove individual ones.
- AND show the "Remaining Balance" dynamically.

## 6. Accessibility

### Requirement: Accessibility Standards
The system MUST ensure the UI is optimized for fast-paced retail environments with high touch accuracy, and that all critical features (Shift Management, History) are reachable on all screen sizes.

#### Scenario: Large Touch Targets
- GIVEN any primary action button (CHARGE, SAVE, PAY, START SHIFT)
- WHEN rendered on screen
- THEN it MUST have a minimum touch target area of 48x48 logical pixels.

#### Scenario: High-Contrast Visibility
- GIVEN the standard theme
- WHEN text is rendered over background
- THEN it MUST maintain a contrast ratio of at least 4.5:1.

## 7. Responsive Behavior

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
