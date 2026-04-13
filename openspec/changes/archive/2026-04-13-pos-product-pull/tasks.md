# Tasks: pos-product-pull

Incremental synchronization of products between Backend and POS.

## Phase 1: Backend Implementation

- [x] 1.1 Update `ProductRepository` interface in `backend/internal/domain/repository/product_repository.go` to accept `since *time.Time` in `GetAll`.
- [x] 1.2 Implement filtering by `updated_at` in `PostgresProductRepository.GetAll` within `backend/internal/infrastructure/persistence/postgres_product_repository.go`.
- [x] 1.3 Update `GetProductsHandler` in `backend/internal/infrastructure/api/product_handlers.go` to parse the `since` query parameter and pass it to the repository.
- [x] 1.4 Add unit tests for `PostgresProductRepository.GetAll` filtering in `backend/internal/infrastructure/persistence/postgres_product_repository_test.go`.
- [x] 1.5 Add integration tests for `GET /api/v1/products?since=...` in `backend/internal/infrastructure/api/product_handlers_test.go`.

## Phase 2: Frontend Database (Drift)

- [x] 2.1 Add `category` column to `Products` table in `pos_flutter/lib/data/local/db.dart`.
- [x] 2.2 Increment `schemaVersion` to 2 in `pos_flutter/lib/data/local/db.dart`.
- [x] 2.3 Run `flutter pub run build_runner build` to update the generated code in `pos_flutter/`.
- [x] 2.4 Implement `upsertProducts(List<Product> products)` in `pos_flutter/lib/data/repository/product_repository.dart` using a batch operation.
- [x] 2.5 Add unit tests for `upsertProducts` in `pos_flutter/test/data/repository/product_repository_test.dart`.

## Phase 3: Sync Logic

- [x] 3.1 Add `shared_preferences: ^2.2.2` to `pos_flutter/pubspec.yaml` and run `flutter pub get`.
- [x] 3.2 Implement `pullProducts()` in `pos_flutter/lib/data/sync/sync_service.dart`:
    - Fetch `last_product_sync` from `SharedPreferences`.
    - Fetch updated products from backend using the `since` parameter.
    - Upsert products into local DB.
    - Update `last_product_sync` with the current time.
- [x] 3.3 Add unit tests for `SyncService.pullProducts` in `pos_flutter/test/data/sync/sync_service_test.dart` using mocks for the API client and `SharedPreferences`.

## Phase 4: Verification

- [x] 4.1 Perform an end-to-end manual test: create a product in the backend, sync the POS, update the product in the backend, and sync again to verify the update.
- [x] 4.2 Verify that the `category` field is correctly populated in the Flutter app.
