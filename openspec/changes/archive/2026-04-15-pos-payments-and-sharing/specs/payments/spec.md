# Specification: pos-payments-and-sharing (Payments Delta)

## 1. Payment Accumulator Spec

### Requirement: Checkout State Machine
The system MUST manage an internal list of payments during the `SaleStatus.checkout` phase.

#### State Transitions:
- **Enter Checkout**: Items are locked. `total_amount` is fixed. `pending_amount` initializes to `total_amount`.
- **Add Payment**: User selects a method and enters an amount.
    - If `amount <= pending_amount`, the payment is added to the list.
    - If `amount > pending_amount`, the system SHOULD allow it but treat it as "change" (vuelto) if it's the last payment, or cap it. *Decision: Allow overpayment only for CASH.*
- **Remove Payment**: User can remove any payment from the list.
- **Confirm Sale**: Enabled ONLY when `pending_amount <= 0`.

#### Scenario: Split payment happy path
- GIVEN a sale with `total_amount = 1000`
- WHEN the user adds "Efectivo" for `400`
- THEN `pending_amount` MUST be `600`
- AND "Confirmar" button MUST be disabled.
- WHEN the user adds "Tarjeta" for `600`
- THEN `pending_amount` MUST be `0`
- AND "Confirmar" button MUST be enabled.

---

## 2. Custom Methods Spec

### Requirement: Backend API for Payment Methods
The backend MUST provide an endpoint to retrieve available payment methods.

- **Endpoint**: `GET /api/v1/payment-methods`
- **Response Format**:
  ```json
  [
    { "id": "uuid", "name": "Efectivo", "icon": "money", "is_default": true },
    { "id": "uuid", "name": "Transferencia", "icon": "account_balance", "is_default": false }
  ]
  ```

### Requirement: Local Persistence (Drift)
The Flutter app MUST maintain a local cache of payment methods in a Drift table.

- **Table**: `payment_methods`
- **Fields**:
    - `id`: Text (Primary Key)
    - `name`: Text (Required)
    - `icon`: Text (Optional)
    - `is_default`: Boolean (Default false)
