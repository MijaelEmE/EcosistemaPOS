# POS UI Specification

## Purpose
Define the technical requirements, business logic, and reactive behavior for the POS user interface, ensuring a consistent and reliable checkout experience.

## 1. UI Models

### CartItem
The system MUST define a `CartItem` model to represent products in the active sale.
- **productId**: UUID (MUST match `id` in Drift `products` table)
- **name**: String (Snapshot of product name at time of addition)
- **priceCents**: int (Price in cents)
- **quantity**: int (Positive integer)
- **discountCents**: int (Discount in cents per unit)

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

## 5. Design System Spec (Core)

### Requirement: Atomic Color Tokens
The system SHALL strictly adhere to the following color palette to ensure a minimalist and clean aesthetic.

- `bg-pure`: #FFFFFF (Primary background)
- `bg-surface`: #F5F5F7 (Secondary containers, idle search bar)
- `text-primary`: #1D1D1F (High contrast text)
- `text-secondary`: #86868B (Muted labels, placeholders)
- `accent`: #000000 (Primary buttons, focused borders)
- `success`: #24D164 (Success states, paid indicators)
- `error`: #FF3B30 (Error states, deletions)

### Requirement: Typography Scale
The system SHALL use "Inter" or "Geist Sans" as the primary typeface.

- **Display**: 32px, Bold, -0.5px letter spacing (Main headings).
- **Header**: 20px, Semi-bold (Section titles).
- **Body**: 16px, Regular, 1.5 line height (Standard text).
- **Muted**: 14px, Medium, Secondary color (Metadata, labels).

### Requirement: Elevation and Radius Rules
- **Radius**: ALL interactive components SHALL use a 12px corner radius.
- **Elevation**: The system SHALL NOT use traditional Material shadows. Depth MUST be achieved via:
  - Background color shifts (Pure white vs Surface gray).
  - 1px solid borders (#E5E5E7).
  - 30% black backdrop for overlays.

## 6. Search Component Spec

### Requirement: Visual States
The Search Bar MUST implement the following states:
1. **Idle**: Background `#F5F5F7`, no border, placeholder "Search products...".
2. **Focused**: Background `#FFFFFF`, 1.5px solid `#000000` border, elevation overlay visible.
3. **Active**: Same as focused, but shows a 'clear' (X) icon if characters > 0.

#### Scenario: Visual feedback on focus
- GIVEN the user taps the search bar
- WHEN the component receives focus
- THEN the background SHALL transition from `#F5F5F7` to `#FFFFFF`
- AND a `#000000` border SHALL appear.

### Requirement: Real-time Filtering
The system MUST filter the product catalog in real-time as the user types.

#### Scenario: Search results update
- GIVEN the catalog contains "Coca Cola" and "Pepsi"
- WHEN the user types "Co"
- THEN only "Coca Cola" SHALL remain visible in the grid.

## 7. Catalog Grid Spec

### Requirement: Responsive Grid
The Catalog Grid MUST adjust columns based on available width:
- **Mobile**: 2 columns.
- **Tablet**: 4 columns.
- **Desktop**: 6 columns.

### Requirement: Empty States
The grid MUST show a minimalist empty state when no products match the filter.

#### Scenario: No results found
- GIVEN a search query with no matches
- WHEN the grid tries to render
- THEN it SHALL display a centered text "No products found" in `muted` style.

### Requirement: Interaction Feedback
Product tiles MUST provide immediate visual feedback upon selection.

#### Scenario: Product selection
- GIVEN the user taps a product tile
- WHEN the tap is detected
- THEN the tile SHALL show a brief ripple effect
- AND the tile background SHALL flash white if on surface, or surface if on white.

## 8. Cart & Checkout Spec

### Requirement: Slide-over Mechanics
The Cart SHALL reside in a right-side panel that slides over the main content.

#### Scenario: Cart expansion
- GIVEN the user is on the Catalog
- WHEN the user swipes from the right edge
- THEN the Cart panel SHALL slide in (300ms duration)
- AND the main catalog SHALL be partially obscured by a light dim layer.

### Requirement: Focused Payment View
When entering the payment flow, the UI MUST enter a "Zen Mode" (minimalist focus).

#### Scenario: Checkout focus
- GIVEN the user taps "Charge"
- WHEN the payment screen appears
- THEN all navigation elements (Sidebar/Bottom-nav) SHALL be hidden.

### Requirement: Minimalist Receipt Preview & PDF Generation
The system MUST generate a minimalist PDF receipt (supporting both 80mm Thermal and Standard A4) after a successful sale.

#### Structure:
- **Header**: Business Logo (optional), Business Name (Large, Bold), Date/Time, and Ticket ID.
- **Items**: Table with [Item Name], [Qty], [Price], and [Subtotal].
- **Totals**: Big and Bold Total Amount.
- **Payments**: Breakdown of all payment entries (Method and Amount).
- **Footer**: "Gracias por su compra".

#### Scenario: PDF Generation
- GIVEN a confirmed sale with multiple items and payments
- WHEN the user requests the receipt
- THEN the system MUST produce a PDF file containing the full transaction detail.

### Requirement: Native Receipt Sharing
The system MUST allow sharing the generated PDF receipt using the device's native sharing dialog (e.g., WhatsApp, Telegram).

#### Logic Flow:
1. User taps "Compartir Comprobante".
2. System generates the PDF via `ReceiptService`.
3. System saves the PDF to a temporary directory.
4. System invokes the native share sheet with the file.

#### Scenario: Sharing to messaging app
- GIVEN a generated PDF receipt
- WHEN the user selects a messaging app from the share sheet
- THEN the PDF file MUST be successfully attached to the message.

## 9. Navigation Spec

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

## 10. Accessibility

### Requirement: Accessibility Standards
The system MUST ensure the UI is optimized for fast-paced retail environments with high touch accuracy, and that all critical features (Shift Management, History) are reachable on all screen sizes.

#### Scenario: Large Touch Targets
- GIVEN any primary action button (CHARGE, SAVE, PAY, START SHIFT)
- WHEN rendered on screen
- THEN it MUST have a minimum touch target area of 48x48 logical pixels.

#### Scenario: High-Contrast Visibility
- GIVEN the standard theme
- WHEN text is rendered over background
-     THEN it MUST maintain a contrast ratio of at least 4.5:1.

## 11. POS Synchronization & Feedback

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
