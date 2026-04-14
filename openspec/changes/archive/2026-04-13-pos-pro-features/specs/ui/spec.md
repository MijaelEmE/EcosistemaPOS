# Delta for POS UI

## ADDED Requirements

### Requirement: Accessibility Standards
The system MUST ensure the UI is optimized for fast-paced retail environments with high touch accuracy.

#### Scenario: Large Touch Targets
- GIVEN any primary action button (CHARGE, SAVE, PAY, START SHIFT)
- WHEN rendered on screen
- THEN it MUST have a minimum touch target area of 48x48 logical pixels.

#### Scenario: High-Contrast Visibility
- GIVEN the standard theme
- WHEN text is rendered over background
- THEN it MUST maintain a contrast ratio of at least 4.5:1.

## MODIFIED Requirements

### Requirement: Payment Selection
(Previously: Managed in `CheckoutDialog`)
The system MUST support split payments in a vertical scrollable list in the full-screen `CheckoutView`.

#### Scenario: Displaying Multiple Payments
- GIVEN the `CheckoutView`
- WHEN payments are added to the sale
- THEN the UI MUST display a list of all current payments with the ability to remove individual ones.
- AND show the "Remaining Balance" dynamically.
