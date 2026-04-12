## Exploration: Event Store & Offline-First

### Current State
The project is in its initial phase. Requirements specify a multi-platform POS ecosystem (POS, Back Office, Dashboard) with offline-first capabilities. There is currently no implementation.

### Affected Areas
- `backend/`: New Go service for Event Store and Command API.
- `pos_app/`: New Flutter application with local SQLite/Drift.
- `back_office/`: New React/Next.js application.

### Approaches
1. **Event Sourcing (Recommended)**
   - Backend: Go + PostgreSQL (JSONB) as Event Store.
   - Frontend: Flutter + SQLite (Drift) as Local Event Store.
   - Pros: Auditability, resilient sync, temporal queries.
   - Cons: Higher complexity, eventual consistency.
   - Effort: High.

2. **State-based Synchronization**
   - Backend: Go + CRUD API.
   - Frontend: Flutter + SQLite mirroring remote state.
   - Pros: Simpler mental model, faster initial development.
   - Cons: Hard to handle conflicts, no audit trail of changes.
   - Effort: Medium.

### Recommendation
Option 1: Event Sourcing. The requirements for "Offline-First" and "Multi-platform" with complex business logic (POS) make the auditability and sync-friendly nature of events a massive long-term win.

### Risks
- Complexity of managing projections (Read Models).
- Learning curve for the team on Event Sourcing.
- Data consistency across multiple platforms.

### Ready for Proposal
Yes.
