# Design: pos-product-pull

## Technical Approach
The goal is to implement an incremental synchronization mechanism for products between the Backend (Go) and the POS (Flutter). This is achieved by tracking the last synchronization time on the client and filtering updated products on the server using the `updated_at` column.

## Architecture Decisions

### Decision: Incremental Pull via Query Parameter
**Choice**: Use a `since` query parameter in the `GET /api/v1/products` endpoint.
**Alternatives considered**: Full pull (not scalable), WebSockets (too complex).
**Rationale**: It is the simplest and most standard way to implement incremental fetching. The backend already has an `updated_at` column in the `products` table, making it easy to filter records.

### Decision: Client-Side Sync Tracking
**Choice**: Use `SharedPreferences` to persist the `last_product_sync` timestamp.
**Alternatives considered**: SQLite table (too much boilerplate for a single value).
**Rationale**: `SharedPreferences` is ideal for storing simple key-value pairs like a synchronization timestamp. It persists across app restarts and is lightweight.

### Decision: Batch Upsert in Drift
**Choice**: Implement `upsertProducts` using `db.batch` and `InsertMode.insertOrReplace`.
**Alternatives considered**: Individual inserts (slow), Delete-then-Insert (unsafe).
**Rationale**: Batching multiple operations into a single transaction improves performance and ensures atomicity. `insertOrReplace` automatically handles both creation and updates based on the primary key (`id`).

## Data Flow

```mermaid
sequenceDiagram
    participant App as Flutter App
    participant Sync as SyncService
    participant SP as SharedPreferences
    participant Repo as ProductRepository (Flutter)
    participant API as Backend API
    participant BE_Repo as ProductRepository (Go)

    App->>Sync: pullProducts()
    Sync->>SP: get "last_product_sync"
    SP-->>Sync: lastSync (ISO string or null)
    
    Sync->>API: GET /api/v1/products?since=lastSync
    API->>BE_Repo: GetAll(ctx, since)
    BE_Repo-->>API: List<ProductReadModel>
    API-->>Sync: 200 OK (JSON array)
    
    alt list not empty
        Sync->>Repo: upsertProducts(products)
        Repo-->>Sync: success
    end
    
    Sync->>SP: set "last_product_sync" = currentUTC()
    Sync-->>App: pull completed
```

## File Changes

| File | Action | Description |
|------|--------|-------------|
| `backend/internal/domain/repository/product_repository.go` | Modify | Update `GetAll` signature to accept `since *time.Time`. |
| `backend/internal/infrastructure/persistence/postgres_product_repository.go` | Modify | Implement filtering by `updated_at` in `GetAll`. |
| `backend/internal/infrastructure/api/product_handlers.go` | Modify | Update `GetProductsHandler` to parse `since` query param. |
| `pos_flutter/pubspec.yaml` | Modify | Add `shared_preferences: ^2.2.2`. |
| `pos_flutter/lib/data/repository/product_repository.dart` | Modify | Add `upsertProducts(List<Product> products)` using `db.batch`. |
| `pos_flutter/lib/data/sync/sync_service.dart` | Modify | Add `pullProducts()` logic and `SharedPreferences` integration. |

## Interfaces / Contracts

### Backend Update (Go)
```go
// backend/internal/domain/repository/product_repository.go
type ProductRepository interface {
    // ...
    GetAll(ctx context.Context, since *time.Time) ([]*ProductReadModel, error)
}
```

### Flutter Update (Dart/Drift)
```dart
// pos_flutter/lib/data/repository/product_repository.dart
Future<void> upsertProducts(List<Product> products) async {
  await db.batch((batch) {
    batch.insertAll(
      db.products,
      products,
      mode: InsertMode.insertOrReplace,
    );
  });
}
```

## Testing Strategy

| Layer | What to Test | Approach |
|-------|-------------|----------|
| Backend Unit | `PostgresProductRepository.GetAll` | Test with and without `since` parameter against a test DB. |
| Backend API | `GetProductsHandler` | Test query param parsing and error handling for invalid dates. |
| Flutter Unit | `ProductRepository.upsertProducts` | Verify that existing products are updated and new ones added. |
| Flutter Unit | `SyncService.pullProducts` | Mock HTTP client and SharedPreferences to verify sync flow. |

## Migration / Rollout
- Backend: Requires updating the `ProductRepository` interface and all its implementations (Postgres and potentially Mocks).
- Flutter: Adding `shared_preferences` dependency and running `flutter pub get`.

## Open Questions
- [ ] Should we also sync product categories? (Currently missing in Flutter `Products` table).
- [ ] What is the desired frequency for the pull? (Specs suggest adding it to the sync cycle).
