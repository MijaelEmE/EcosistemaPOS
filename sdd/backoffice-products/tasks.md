# Tasks: backoffice-products

## Phase 1: Storage Layer

- [x] 1.1 Modify `backend/init.sql` to add `sequence_id BIGSERIAL` to `events` table.
- [x] 1.2 Create `products` (Read Model) table in `backend/init.sql`.
- [x] 1.3 Create `projection_checkpoints` table in `backend/init.sql`.

## Phase 2: Domain Layer (Write)

- [x] 2.1 Create `backend/internal/domain/command/product.go` (`CreateProduct`, `UpdateProduct`).
- [x] 2.2 Create `backend/internal/domain/event/product.go` (`ProductCreated`, `ProductUpdated`).
- [x] 2.3 Implement `ProductCommandHandler` in `backend/internal/usecase/command_handler/product_handler.go`.
- [x] 2.4 Add validation for SKU uniqueness and required fields.

## Phase 3: Infrastructure (Read Model Sync)

- [x] 3.1 Implement `ProductRepository` (Postgres) in `backend/internal/infrastructure/persistence/postgres_product_repository.go`.
- [x] 3.2 Implement `ProjectionWorker` in `backend/internal/usecase/projection_worker/product_projection.go`.
- [x] 3.3 Register `ProjectionWorker` in `backend/cmd/api/main.go`.

## Phase 4: API

- [x] 4.1 Implement API Handlers in `backend/internal/infrastructure/api/product_handlers.go`.
- [x] 4.2 Add product routes to `backend/internal/infrastructure/api/router.go`.

## Phase 5: Frontend

- [x] 5.1 Initialize Next.js in `/dashboard`.
- [x] 5.2 Implement product listing page. (Moved to Phase 6)
- [x] 5.3 Implement product creation form. (Moved to Phase 6)
- [x] 5.4 Implement product editing form. (Moved to Phase 6)
- [x] 5.5 Define Product interfaces and React Query hooks.

## Phase 6: Frontend Implementation

- [x] 6.1 Create `dashboard/src/components/products/ProductForm.tsx` using `react-hook-form` and Tailwind CSS.
- [x] 6.2 Create `dashboard/src/components/products/ProductList.tsx` table component with search and filters.
- [x] 6.3 Create `dashboard/src/app/(dashboard)/products/page.tsx` main view.
- [x] 6.4 Implement 'Slide-over' panel (side panel) for the product form in the list view.

## Phase 7: Testing & Verification

- [x] 7.1 Write unit tests for `ProductCommandHandler` in `backend/internal/usecase/command_handler/product_handler_test.go`.
- [x] 7.2 Write unit tests for projection logic in `backend/internal/usecase/projection_worker/product_projection_test.go`.
- [x] 7.3 Create a verification script or documentation on how to verify the full flow.

