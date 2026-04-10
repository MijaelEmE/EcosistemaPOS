# Proposal: Ecosistema POS Core Architecture

## Intent
Establish a robust, offline-first foundation for the POS ecosystem using Event Sourcing to ensure data integrity and seamless synchronization across platforms.

## Scope
### In Scope
- Core Backend in Go (Event Store, Command API).
- Flutter POS boilerplate with Local SQLite (Drift).
- React/Next.js Back Office skeleton.
- Synchronization protocol definition.

### Out of Scope
- KDS/CDS (deferred).
- Advanced Inventory Management.
- Payment gateway integrations (mocked for now).

## Approach
Implement a **Command Query Responsibility Segregation (CQRS)** pattern with **Event Sourcing**.
- **Commands**: Dispatched by clients, validated by the server.
- **Events**: Persistent facts stored in an append-only log.
- **Projections**: Read-optimized views built from the event log.
- **Offline Sync**: Clients maintain a local event log and sync with the central store via versioned streams.

## System Architecture & Data Flow

### Components
1. **Event Store (Go)**: PostgreSQL backend with a table for events (`id`, `stream_id`, `version`, `type`, `payload`, `metadata`, `created_at`).
2. **Command Handler (Go)**: Receives commands, loads current state by replaying events, validates, and emits new events.
3. **Local Persistence (Flutter)**: SQLite using `drift`. Tables for `pending_events` and projected `read_models`.
4. **Sync Engine**: Bi-directional event synchronization.

### Data Flow
1. **UI** -> `Command` -> **Local Store** -> `Local Event` -> **Local Projection** -> **UI (Updated)**.
2. **Sync Service** -> `Local Events` -> **Backend API** -> **Global Event Store**.
3. **Global Projections** update asynchronously.
4. **Other Clients** pull `New Events` -> Update their local state.

## Affected Areas
| Area | Impact | Description |
|------|--------|-------------|
| `backend/` | New | Go Event Store and API. |
| `pos_flutter/` | New | Flutter app with offline support. |
| `backoffice_web/` | New | React dashboard. |

## Risks
| Risk | Likelihood | Mitigation |
|------|------------|------------|
| Sync Conflicts | Medium | Use versioning/vector clocks per stream. |
| Complexity | High | Start with simple aggregates; use proven ES libraries. |

## Rollback Plan
Since this is the initial architecture, "rollback" means reverting to a traditional CRUD approach if ES proves too cumbersome in the first iteration.

## Success Criteria
- [ ] Successful sync of a "Sale" event from POS to Backend.
- [ ] Ability to work offline and sync when connection returns.
- [ ] Back Office displays data from the synced events.
