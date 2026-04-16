# Payments Specification

## Purpose
Enable flexible payment options including split payments (multiple methods per sale) and customer credit management (Fiado).

## Requirements

### Requirement: Split Payment Support
The system MUST manage an internal list of payments during the `Checkout` phase and allow a single sale to be covered by multiple entries.

#### State Transitions:
- **Enter Checkout**: Items are locked. `TotalAmount` is fixed. `PendingAmount` initializes to `TotalAmount`.
- **Add Payment**: User selects a method and enters an amount.
    - If `amount <= PendingAmount`, the payment is added to the list.
    - If `amount > PendingAmount`, the system SHALL allow it ONLY for **CASH** (treating it as change/vuelto).
- **Remove Payment**: User can remove any payment from the list.
- **Confirm Sale**: Enabled ONLY when `PendingAmount <= 0`.

#### Scenario: Split payment happy path
- GIVEN a sale with `TotalAmount = 1000`
- WHEN the user adds "CASH" for `400`
- THEN `PendingAmount` MUST be `600`
- AND "Confirmar" button MUST be disabled.
- WHEN the user adds "CARD" for `600`
- THEN `PendingAmount` MUST be `0`
- AND "Confirmar" button MUST be enabled.

#### Scenario: Payment validation
- GIVEN a sale with total $X
- WHEN the sum of payments is LESS than $X
- THEN the system MUST NOT allow the sale to be confirmed.

### Requirement: Payment Data Model & Custom Methods
The system MUST support dynamic payment methods synchronized from the backend.

#### Backend API:
- **Endpoint**: `GET /api/v1/payment-methods`
- **Response**: List of objects with `id` (UUID), `name`, `icon`, and `is_default`.

#### Local Persistence (Drift):
Every payment method MUST be cached locally with:
- `id`: Text (Primary Key)
- `name`: Text (Required)
- `icon`: Text (Optional)
- `is_default`: Boolean

#### Transaction Record:
Every payment entry MUST be recorded with:
- **methodId**: String (MUST match a valid `PaymentMethod.id`)
- **amount**: Integer (Cents, NOT NULL)
- **timestamp**: Timestamp (NOT NULL)
- **metadata**: JSON (Optional)


### Requirement: Fiado (Credit) Logic
The system MUST support "Fiado" as a payment method, requiring customer identification for debt tracking.

#### Scenario: Valid Fiado payment
- GIVEN a sale with an associated `CustomerID`
- WHEN the user selects `CREDIT` as payment type
- THEN the system MUST accept the payment
- AND increase the customer's total debt by the payment amount.

#### Scenario: Fiado without customer
- GIVEN a sale with NO `CustomerID`
- WHEN the user selects `CREDIT` as payment type
- THEN the system MUST reject the payment
- AND prompt the user to select or create a customer.
