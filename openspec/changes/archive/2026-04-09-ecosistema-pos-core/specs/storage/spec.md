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
