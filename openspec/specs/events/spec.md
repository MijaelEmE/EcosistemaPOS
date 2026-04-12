# Event Schemas Specification

## Purpose
Define the structure of facts (events) that represent state changes in the POS ecosystem.

## Requirements

### Requirement: Event Envelope
Every event MUST follow a standard JSON envelope to ensure consistency in the Event Store and Sync Engine.

#### Scenario: Valid Event Envelope
- GIVEN a new state change
- WHEN an event is generated
- THEN it MUST include `id`, `stream_id`, `version`, `type`, `timestamp`, and `payload`.

### Requirement: SaleCreated Event
The system MUST record all data necessary to reconstruct a sale.

#### Scenario: Create Sale Event
- GIVEN a completed transaction in the UI
- WHEN the "Finish Sale" action is triggered
- THEN a `SaleCreated` event MUST be emitted with items, total, and payment method.

### Requirement: StockAdjusted Event
The system MUST track inventory changes linked to sales or manual adjustments.

#### Scenario: Stock Deduction on Sale
- GIVEN a `SaleCreated` event
- WHEN the projection is updated
- THEN a `StockAdjusted` event SHOULD be emitted (or the stock projection updated accordingly) to reflect the new inventory level.

## Event Definitions (JSON)

### SaleCreated
```json
{
  "sale_id": "uuid",
  "items": [
    {
      "product_id": "uuid",
      "quantity": 2,
      "unit_price": 1500
    }
  ],
  "total": 3000,
  "payment_method": "cash"
}
```

### ProductCreated
```json
{
  "id": "uuid",
  "name": "string",
  "sku": "string",
  "price": "int",
  "category": "string",
  "stock_quantity": "int"
}
```

### ProductUpdated
```json
{
  "id": "uuid",
  "name": "string",
  "sku": "string",
  "price": "int",
  "category": "string",
  "stock_quantity": "int"
}
```
