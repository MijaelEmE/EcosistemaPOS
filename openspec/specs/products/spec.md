# Product Specification: backoffice-products

## Purpose
Define the technical requirements for the product management domain in the backoffice, following CQRS and Event Sourcing patterns.

## 1. Product Schema (Read Model)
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

## 2. Event Schemas

### Event: ProductCreated
Represented in the `events` table with type `ProductCreated`.
- **Payload**:
  ```json
  {
    "id": "uuid",
    "name": "string",
    "sku": "string",
    "price_cents": "int",
    "category": "string",
    "stock_quantity": "int"
  }
  ```

### Event: ProductUpdated
Represented in the `events` table with type `ProductUpdated`.
- **Payload**:
  ```json
  {
    "id": "uuid",
    "name": "string",
    "sku": "string",
    "price_cents": "int",
    "category": "string",
    "stock_quantity": "int"
  }
  ```

### Requirement: API Contracts
All product-related API endpoints SHALL use `price_cents` instead of `price` in request and response bodies.

#### Scenario: POST /api/v1/products
- GIVEN a valid product payload with `price_cents`
- WHEN the request is sent
- THEN the system SHALL return 201 Created with the full product object using `price_cents`.

### POST /api/v1/products
Creates a new product by emitting a `CreateProduct` command and resulting `ProductCreated` event.
- **Request Body**:
  ```json
  {
    "name": "string",
    "sku": "string",
    "price_cents": 1000,
    "category": "string",
    "stock_quantity": 50
  }
  ```
- **Response**: `201 Created`
  ```json
  {
    "id": "uuid",
    "name": "string",
    "sku": "string",
    "price_cents": 1000,
    "category": "string",
    "stock_quantity": 50,
    "created_at": "timestamp",
    "updated_at": "timestamp"
  }
  ```

### GET /api/v1/products
Retrieves a list of products from the `products` read model, with optional incremental filtering.
- **Query Parameters**:
  - `since` (optional): RFC3339 timestamp. If provided, only products updated AFTER this time are returned.
- **Response**: `200 OK` (Array of products)

### GET /api/v1/products/:id
Retrieves a single product by its UUID.
- **Response**: `200 OK` or `404 Not Found`.

### PUT /api/v1/products/:id
Updates an existing product.
- **Request Body**: (Same as POST)
- **Response**: `200 OK` (Updated product).

## 4. Projection Logic
The projection worker MUST ensure the `products` table stays synchronized with the `events` table.

### Requirement: Update Projection on ProductCreated
The system SHALL insert a new record when a `ProductCreated` event is processed.

#### Scenario: New Product Insertion
- GIVEN a `ProductCreated` event with ID `123`
- WHEN the projection worker processes the event
- THEN it MUST INSERT a record into `products` with `id=123`
- AND set `created_at` and `updated_at` to the event's timestamp.

### Requirement: Update Projection on ProductUpdated
The system SHALL update existing records when a `ProductUpdated` event is processed.

#### Scenario: Product Details Modification
- GIVEN a `ProductUpdated` event for product ID `123`
- WHEN the projection worker processes the event
- THEN it MUST UPDATE the record in `products` where `id=123`
- AND set `updated_at` to the event's timestamp.

## 5. Synchronization (POS Pull)

### Requirement: Incremental Catalog Pull
The POS system SHALL keep its local catalog updated by periodically pulling changes from the backend.

#### Scenario: First Time Sync
- GIVEN a POS app with no `last_product_sync` timestamp
- WHEN the synchronization process starts
- THEN it MUST call `GET /api/v1/products` without a `since` parameter
- AND upsert all received products into the local database
- AND store the current timestamp as `last_product_sync`.

#### Scenario: Incremental Sync
- GIVEN a POS app with `last_product_sync` set to `2026-04-10T10:00:00Z`
- WHEN the synchronization process starts
- THEN it MUST call `GET /api/v1/products?since=2026-04-10T10:00:00Z`
- AND upsert only the modified products into the local database
- AND update `last_product_sync` to the current time.
