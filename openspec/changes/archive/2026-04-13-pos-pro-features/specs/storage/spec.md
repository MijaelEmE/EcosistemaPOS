# Delta for Storage

## ADDED Requirements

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
