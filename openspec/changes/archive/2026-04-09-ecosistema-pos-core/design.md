# Design: Ecosistema POS Core Architecture

## Technical Approach

Implement an offline-first POS system using **Event Sourcing (ES)** and **CQRS**. The system focuses on data integrity by treating every state change as an immutable event. Clients (Flutter) maintain a local event log and project state locally for immediate UI response. Synchronization is handled by exchanging event streams between the client and the central Go backend.

## Backend Architecture (Go)

Following **Hexagonal / Clean Architecture** principles to decouple business logic from infrastructure.

### Folder Structure
```text
backend/
├── cmd/
│   └── api/                # Main entry point (HTTP Server)
├── internal/
│   ├── domain/             # Core business logic
│   │   ├── aggregate/      # Aggregates (Sale, Product)
│   │   ├── event/          # Event definitions and schemas
│   │   ├── command/        # Command definitions
│   │   └── repository/     # Interfaces for EventStore and Projections
│   ├── usecase/            # Command Handlers and business flows
│   │   ├── command_handler/
│   │   └── sync_handler/
│   └── infrastructure/     # External implementations
│       ├── persistence/    # PostgreSQL (EventStore, Projections)
│       └── api/            # HTTP Handlers (Gin/Echo)
└── pkg/                    # Shared utilities
```

### Main Interfaces
```go
// EventStore interface for persisting events
type EventStore interface {
    Append(ctx context.Context, streamID uuid.UUID, expectedVersion int, events []domain.Event) error
    Load(ctx context.Context, streamID uuid.UUID) ([]domain.Event, error)
    LoadFrom(ctx context.Context, streamID uuid.UUID, fromVersion int) ([]domain.Event, error)
}

// Projection interface for updating read models
type Projection interface {
    Apply(ctx context.Context, event domain.Event) error
}
```

## Frontend Architecture (Flutter)

Utilizing the **BLoC (Business Logic Component)** pattern for state management and **Drift (SQLite)** for offline-first persistence.

### Layers
1.  **UI (Presentational)**: Flutter widgets consuming BLoC states.
2.  **Logic (BLoC)**: Handles UI events, interacts with repositories, and emits states.
3.  **Repository**: Orchestrates local and remote data sources.
4.  **Data Source**:
    *   **Local**: Drift (SQLite) for `LocalEvents` and `ReadModels`.
    *   **Remote**: HTTP Client for Sync and Command APIs.

### Sync Service Implementation
A dedicated background service or process that:
1.  **Pushes**: Finds events in `LocalEvents` where `is_synced = false`, sends them to `/api/v1/sync/push`.
2.  **Pulls**: Queries the server for new events in streams the client tracks, applies them locally to update read models.
3.  **Conflict Resolution**: If a push returns `409 Conflict`, the service triggers a "rebase" or manual resolution flow.

## Database Design (PostgreSQL)

### Event Store Schema
```sql
CREATE TABLE events (
    id UUID PRIMARY KEY,
    stream_id UUID NOT NULL,
    version INT NOT NULL,
    type VARCHAR(100) NOT NULL,
    payload JSONB NOT NULL,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (stream_id, version) -- Optimistic concurrency control
);

CREATE INDEX idx_events_stream_id ON events(stream_id);
```

### Projections (Example: Products)
```sql
CREATE TABLE products_projection (
    id UUID PRIMARY KEY,
    sku TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    price_cents INT NOT NULL,
    stock_quantity INT NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE
);
```

## Sequence Diagrams

### Command Processing
```mermaid
sequenceDiagram
    participant UI as Flutter UI
    participant Bloc as SaleBloc
    participant Repo as SaleRepository
    participant LocalDB as Drift (SQLite)
    participant API as Go Command API
    participant ES as EventStore (Postgres)

    UI->>Bloc: AddItem(product)
    Bloc->>Repo: CreateSale(cmd)
    Repo->>LocalDB: Insert Event (is_synced: false)
    Repo->>LocalDB: Update Local Projection
    LocalDB-->>UI: Reactive Update (State)
    
    Note over Repo, API: Async or Explicit Sync
    Repo->>API: POST /api/v1/commands
    API->>ES: Append Event (with Version Check)
    ES-->>API: OK
    API-->>Repo: 201 Created
    Repo->>LocalDB: Mark Event as Synced
```

### Sync Flow (Push)
```mermaid
sequenceDiagram
    participant Sync as SyncService
    participant LocalDB as Drift (SQLite)
    participant API as Go Sync API
    participant ES as EventStore (Postgres)

    Sync->>LocalDB: Query unsynced events
    LocalDB-->>Sync: List<Event>
    Sync->>API: POST /api/v1/sync/push {events}
    API->>ES: Transactional Append
    alt Version Conflict
        ES-->>API: Error (Unique Constraint)
        API-->>Sync: 409 Conflict
        Sync->>Sync: Trigger Conflict Resolution
    else Success
        ES-->>API: Success
        API-->>Sync: 200 OK [Acknowledged IDs]
        Sync->>LocalDB: Update is_synced = true
    end
```

## File Changes

| File | Action | Description |
|------|--------|-------------|
| `backend/internal/domain/repository/event_store.go` | Create | EventStore interface definition. |
| `backend/internal/infrastructure/persistence/postgres_event_store.go` | Create | PostgreSQL implementation of ES. |
| `pos_flutter/lib/data/local/db.dart` | Create | Drift database schema for events and projections. |
| `pos_flutter/lib/data/sync/sync_service.dart` | Create | Orchestrator for event synchronization. |

## Testing Strategy

| Layer | What to Test | Approach |
|-------|-------------|----------|
| Backend Unit | Command Handlers | Mock EventStore, verify emitted events. |
| Backend Integration | EventStore | Test against a real Postgres container (Testcontainers). |
| Flutter Unit | BLoC Logic | Use `bloc_test` to verify state transitions. |
| Flutter Integration | Sync Service | Mock API responses, verify local DB updates. |

## Migration / Rollout
No migration required for initial setup. Future schema changes for events will require versioning strategies (Upcasters).
