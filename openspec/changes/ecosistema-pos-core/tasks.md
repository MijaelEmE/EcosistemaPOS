# Tasks: Ecosistema POS Core Implementation

## Phase 2: Backend Core & Sync

- [x] 2.1 Implement `EventStore` interface and `PostgresEventStore` implementation.
    - [x] Define `EventStore` interface in `backend/internal/domain/repository/event_store.go`.
    - [x] Implement `PostgresEventStore` in `backend/internal/infrastructure/persistence/postgres_event_store.go`.
    - [x] Implement Optimistic Concurrency Control (OCC) logic.
- [x] 2.2 Create `CreateSale` command handler in `backend/internal/usecase/command_handler/sale_handler.go`.
- [x] 2.3 Implement Sync Push handler in `backend/internal/usecase/sync_handler/push_handler.go` with transaction support.
- [x] 2.4 Setup HTTP router (using Gin) in `backend/internal/infrastructure/api/router.go`.

## Phase 3: Flutter Client Implementation

- [x] 3.1 Implement Drift database schema in `pos_flutter/lib/data/local/db.dart` for `LocalEvents` and `Products` projection.
- [x] 3.2 Create `SaleRepository` to handle local event persistence and reactive projection updates.
- [x] 3.3 Implement `SaleBloc` using `flutter_bloc` to manage UI state and trigger local persistence.
- [x] 3.4 Create `SyncService` in `pos_flutter/lib/data/sync/sync_service.dart` to identify unsynced events and push them to the backend.
