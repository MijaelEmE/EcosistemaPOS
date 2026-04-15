# Delta for Products

## MODIFIED Requirements

### Requirement: Product Schema (Read Model)
The system MUST maintain a read model table named `products` in PostgreSQL.

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| id | UUID | No | Primary Key |
| name | VARCHAR(255) | No | Display name |
| sku | VARCHAR(50) | No | Unique Stock Keeping Unit |
| price_cents | INTEGER | No | Price in cents (e.g., 1500 = $15.00) |
| category | VARCHAR(100) | Yes | Product category name |
| stock_quantity | INTEGER | No | Current stock level (default 0) |
| created_at | TIMESTAMP | No | Record creation time |
| updated_at | TIMESTAMP | No | Record last update time |

(Previously: Field was named `price`)

### Requirement: API Contracts
All product-related API endpoints SHALL use `price_cents` instead of `price` in request and response bodies.

#### Scenario: POST /api/v1/products
- GIVEN a valid product payload with `price_cents`
- WHEN the request is sent
- THEN the system SHALL return 201 Created with the full product object using `price_cents`.
