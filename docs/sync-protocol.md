# Sync Protocol & Event Sourcing

## Overview

The Ecosistema POS uses **Event Sourcing (ES)** as its primary data persistence pattern. Instead of storing the current state of an entity, we store a sequence of immutable facts (events) that represent changes to the state.

This approach enables:
- **Offline-First Capabilities**: Clients can record events locally while offline and synchronize them later.
- **Auditability**: A complete history of every change is preserved.
- **Data Integrity**: State is reconstructed by replaying events, ensuring consistency across distributed clients.

## Event Envelope

Every event in the system is wrapped in a standard envelope to facilitate routing, storage, and synchronization.

### Envelope Structure (JSON)

```json
{
  "id": "uuid",
  "stream_id": "uuid",
  "version": 1,
  "type": "SaleCreated",
  "payload": {
    "sale_id": "uuid",
    "items": [...],
    "total": 3000
  },
  "metadata": {
    "user_id": "uuid",
    "device_id": "uuid"
  },
  "created_at": "2026-04-09T12:00:00Z"
}
```

- `id`: Unique identifier for the event instance.
- `stream_id`: Identifier for the aggregate (e.g., a specific Sale or Product).
- `version`: The sequence number of the event within its stream.
- `type`: The name of the event (e.g., `SaleCreated`, `StockAdjusted`).
- `payload`: The event-specific data.
- `metadata`: Contextual data not part of the domain state (e.g., who performed the action).
- `created_at`: RFC3339 timestamp.

## Synchronization Protocol

The synchronization between the Flutter POS and the Go Backend follows a **Push-then-Pull** strategy.

### 1. Push Phase (Client -> Server)

Clients track unsynced events in their local database.

1.  **Query**: The client finds events where `is_synced = false`.
2.  **Request**: The client sends a POST request to `/api/v1/sync/push` with a list of event envelopes.
3.  **Processing**: The server validates the events and appends them to the central Event Store.
4.  **Acknowledgement**: 
    - `200 OK` or `204 No Content`: Events successfully persisted. The client marks them as `is_synced = true`.
    - `409 Conflict`: A version mismatch occurred (see OCC below).

### 2. Pull Phase (Server -> Client)

Clients periodically poll or use WebSockets (planned) to receive new events from other sources.

1.  **Query**: The client requests events for specific streams or global changes since its last known version.
2.  **Request**: GET `/api/v1/sync/pull?since={version}`.
3.  **Application**: The client applies these events to its local read models (projections).

## Optimistic Concurrency Control (OCC)

To ensure data consistency in a distributed environment, we use **Versioned Streams**.

### Logic

1.  When a client wants to append events to a stream, it must provide the `expectedVersion` (the version it last saw).
2.  The server checks if `currentVersion == expectedVersion`.
3.  If they match, the new events are appended, and the version increments.
4.  If they don't match, the server returns a `409 Conflict`.

### Conflict Resolution

If a `409 Conflict` occurs:
- **Rebase**: The client pulls the latest events from the server, applies them to its local state, and re-attempts the command if still valid.
- **Manual Intervention**: In complex scenarios, the user may be asked to resolve the conflict.

## Event Examples

### SaleCreated

```json
{
  "sale_id": "550e8400-e29b-41d4-a716-446655440000",
  "items": [
    {
      "product_id": "770e8400-e29b-41d4-a716-446655440111",
      "quantity": 2,
      "unit_price": 1500
    }
  ],
  "total": 3000,
  "payment_method": "cash"
}
```

### ProductCreated

```json
{
  "product_id": "770e8400-e29b-41d4-a716-446655440111",
  "sku": "PROD-001",
  "name": "Widget A",
  "price": 1500
}
```
