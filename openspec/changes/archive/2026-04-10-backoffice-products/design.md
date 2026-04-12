# Design: backoffice-products

## Technical Approach

The 'backoffice-products' feature implements a product management system using a **CQRS (Command Query Responsibility Segregation)** and **Event Sourcing** approach. 

- **Commands**: Handled by a `ProductCommandHandler` that validates inputs and emits events (`ProductCreated`, `ProductUpdated`) to an immutable event store.
- **Events**: Persisted in the `events` table with a global `sequence_id` for ordered processing.
- **Projections**: A background `ProjectionWorker` asynchronously consumes events and updates a flattened `products` table (Read Model) in PostgreSQL.
- **Frontend**: A Next.js (App Router) dashboard providing a clean administrative interface for CRUD operations, using React Query for server-state synchronization.

## Architecture Decisions

### Decision: Event Ordering for Projections
**Choice**: Add a `sequence_id BIGSERIAL` column to the `events` table.
**Alternatives considered**: Using `created_at` or `id` (UUID).
**Rationale**: `created_at` is not guaranteed to be unique or monotonic across high-concurrency environments. A `BIGSERIAL` provides a reliable, monotonic sequence for the `ProjectionWorker` to track its progress (checkpoints) without missing events.

### Decision: Checkpoint Persistence
**Choice**: Dedicated `projection_checkpoints` table.
**Alternatives considered**: Local file, Redis.
**Rationale**: Storing checkpoints in PostgreSQL ensures ACID consistency when processing events in the same transaction (if using the same database). It simplifies the architecture by reusing existing infrastructure.

### Decision: State Management
**Choice**: TanStack Query (React Query).
**Alternatives considered**: Redux, SWR, simple `useEffect`.
**Rationale**: The backoffice is data-heavy and requires efficient caching, re-fetching on focus, and optimistic updates. React Query provides these out-of-the-box with minimal boilerplate compared to Redux.

## Data Flow

### Command Path (Write)
1.  **UI**: User submits a "Create Product" form.
2.  **API**: Frontend sends POST `/api/v1/products`.
3.  **Handler**: `ProductCommandHandler` receives the command, validates (e.g., SKU uniqueness), and prepares a `ProductCreated` event.
4.  **Store**: Event is appended to the `events` table with version 1.

### Projection Path (Sync)
1.  **Worker**: `ProjectionWorker` wakes up (ticker-based or long-polling).
2.  **Read**: Fetches events where `sequence_id > last_checkpoint`.
3.  **Process**: For each `ProductCreated/Updated`, it executes an UPSERT on the `products` table.
4.  **Checkpoint**: Updates `projection_checkpoints` with the latest `sequence_id`.

### Query Path (Read)
1.  **API**: Frontend sends GET `/api/v1/products`.
2.  **Handler**: Directly queries the `products` read model table.
3.  **UI**: Displays the up-to-date product list.

## Database Design

### `products` (Read Model)
| Field | Type | Description |
|-------|------|-------------|
| id | UUID (PK) | Product ID |
| name | VARCHAR(255) | Product name |
| sku | VARCHAR(50) (Unique) | Stock Keeping Unit |
| price | INTEGER | Price in cents |
| category | VARCHAR(100) | Category name |
| stock_quantity | INTEGER | Current stock |
| created_at | TIMESTAMPTZ | Creation time |
| updated_at | TIMESTAMPTZ | Last update |

### `projection_checkpoints`
| Field | Type | Description |
|-------|------|-------------|
| worker_name | VARCHAR(100) (PK) | ID of the projection (e.g., "product_projection") |
| last_sequence_id | BIGINT | Last processed sequence ID |

## File Changes

| File | Action | Description |
|------|--------|-------------|
| `backend/init.sql` | Modify | Add `sequence_id` to `events`, create `products` and `projection_checkpoints`. |
| `backend/internal/domain/command/product.go` | Create | Define `CreateProduct` and `UpdateProduct` command structs. |
| `backend/internal/domain/event/product.go` | Create | Define `ProductCreated` and `ProductUpdated` event types and payloads. |
| `backend/internal/usecase/command_handler/product_handler.go` | Create | Logic to translate product commands into events. |
| `backend/internal/usecase/projection_worker/product_projection.go` | Create | Background worker logic for updating the read model. |
| `backend/internal/infrastructure/api/product_handlers.go` | Create | API endpoints for listing and creating products. |
| `backend/cmd/api/main.go` | Modify | Initialize product handlers and start the projection worker. |
| `dashboard/src/app/(dashboard)/products/page.tsx` | Create | Product list view. |
| `dashboard/src/components/products/ProductForm.tsx` | Create | Form component for products. |

## Interfaces / Contracts

### Command Handler Interface
```go
type ProductCommandHandler interface {
    HandleCreateProduct(ctx context.Context, cmd CreateProduct) error
    HandleUpdateProduct(ctx context.Context, cmd UpdateProduct) error
}
```

### Projection Worker Checkpoint
```sql
-- Fetching next batch
SELECT * FROM events 
WHERE sequence_id > (SELECT last_sequence_id FROM projection_checkpoints WHERE worker_name = 'product_projection')
ORDER BY sequence_id ASC 
LIMIT 100;
```

## UI/UX

- **Layout**: Dashboard with a sidebar for navigation (Products, Sales, Settings) and a top bar with user profile.
- **Product List Component (`ProductList.tsx`)**: 
    - Full-width table with sticky headers.
    - Columns: SKU (bold), Name, Category (tag), Price (formatted), Stock (color-coded), Actions.
    - Empty state message with a CTA to create the first product.
    - Sorting by name, SKU, or stock levels.
- **Product Form Component (`ProductForm.tsx`)**: 
    - Slide-over panel (right side) to maintain list context.
    - Form groups: General Info (Name/SKU), Pricing (Price/Tax), Inventory (Stock).
    - Validation: SKU pattern, required fields, non-negative price/stock.
- **Visual Style**: 
    - Tailwind CSS `slate-900` for sidebar, `indigo-600` for primary actions.
    - `Inter` or `Geist` font for clarity.
    - Consistent spacing using `px-6 py-4` for table cells and form inputs.

## State Management (Frontend)

- **React Query Hooks**:
    - `useProducts()`: Fetches `/api/v1/products` and caches the list.
    - `useCreateProduct()`: Mutation that sends POST, then calls `invalidateQueries(['products'])`.
    - `useUpdateProduct()`: Mutation that sends PUT, then updates the local cache optimistically or invalidates.
- **Form State**: `react-hook-form` for efficient, uncontrolled input management with validation.

## Testing Strategy

| Layer | What to Test | Approach |
|-------|-------------|----------|
| Unit | Command Handlers | Mock EventStore and verify correct events are emitted for valid/invalid commands. |
| Unit | Projection logic | Test individual event processing to ensure `products` table is updated correctly. |
| Integration | API Endpoints | Test full flow from POST to event storage. |
| Integration | Projection Worker | Verify events flow from store to read model after processing. |

## Migration / Rollout

1.  **Migration**: Update `events` table to add `sequence_id` (requires filling for existing rows if any).
2.  **Schema**: Create `products` and `projection_checkpoints` tables.
3.  **Deployment**: Deploy backend first (worker will catch up), then frontend.

## Open Questions

- [ ] Should SKU uniqueness be checked at the command level (requires read model check) or enforced only at the event store?
- [ ] Do we need soft deletes for products (e.g., `ProductDeleted` event)?
