# Payments Specification

## Purpose
Enable flexible payment options including split payments (multiple methods per sale) and customer credit management (Fiado).

## Requirements

### Requirement: Split Payment Support
The system MUST allow a single sale to be covered by multiple payment entries of different types.

#### Scenario: Add multiple payments to a sale
- GIVEN a sale with a total of $50.00
- WHEN the user adds a "CASH" payment of $20.00
- AND a "CARD" payment of $30.00
- THEN the "Remaining Balance" MUST be $0.00
- AND the sale SHALL be eligible for completion.

#### Scenario: Payment validation
- GIVEN a sale with total $X
- WHEN the sum of payments is LESS than $X
- THEN the system MUST NOT allow the sale to be confirmed.

### Requirement: Payment Data Model
Every payment MUST be recorded with:
- **type**: Enum (CASH, CARD, WALLET, CREDIT)
- **amount**: Integer (Cents, NOT NULL)
- **timestamp**: Timestamp (NOT NULL)
- **metadata**: JSON (Optional, e.g., card_last_4, transaction_id)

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
