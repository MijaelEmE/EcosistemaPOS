# Local Storage Specification (Flutter)

## Purpose
Define the local data structure for the Flutter application to support offline operation and fast UI rendering.

## Requirements

### Requirement: Local Event Log
The client MUST maintain an append-only local log of events that haven't been synced.

#### Scenario: Persist Local Sale
- GIVEN a new sale performed offline
- WHEN the sale is saved
- THEN an event MUST be inserted into the `LocalEvents` table with `is_synced = false`.

### Requirement: Reactive Read Models
The local database SHOULD provide reactive streams for UI updates.

#### Scenario: Update Stock Projection
- GIVEN a new `StockAdjusted` event
- WHEN the event is persisted
- THEN the `Products` table projection MUST be updated immediately.

### Requirement: Local Receipt History (Sales Projection)
The system MUST maintain a local, read-only projection of past sales to allow instant lookup and reprinting without network dependency.

#### Scenario: Update history on sale completion
- GIVEN a new sale is successfully committed as a `SaleCreated` event
- WHEN the event processor receives it
- THEN a row MUST be inserted into the local `Sales` table.

#### Scenario: Fast lookup of past sales
- GIVEN the user navigates to "Receipt History"
- WHEN the system queries the local `Sales` table
- THEN it MUST return results sorted by `timestamp` DESC
- AND provide details including total, payment methods used, and items.

### Requirement: Sales History Model
The local `Sales` table SHALL include:
- **sale_id**: UUID (Primary Key)
- **timestamp**: Timestamp (Index)
- **total**: Integer (Cents)
- **customer_name**: String (Nullable, for display)
- **payments_summary**: String/JSON (Flattened summary of methods used)
- **items_summary**: String/JSON (Flattened list of item names/qty)

## Schema (Drift)

### LocalEvents
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | PK |
| stream_id | UUID | Aggregate ID |
| version | INT | Version in stream |
| type | TEXT | Event type |
| payload | TEXT | JSON data |
| is_synced | BOOL | Sync status |

### Products (Read Model)
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | PK |
| sku | TEXT | |
| name | TEXT | |
| price | INT | |
| stock | INT | |
