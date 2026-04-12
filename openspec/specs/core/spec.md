# Core API & Sync Specification

## Purpose
Define the communication protocol between clients and the central server, ensuring data consistency in offline-first scenarios.

## Requirements

### Requirement: Command API
The system MUST provide a central endpoint to receive and validate business commands.

#### Scenario: Submit Valid Command
- GIVEN a `CreateSale` command
- WHEN sent to `POST /api/v1/commands`
- THEN the server MUST return `201 Created` with the resulting event IDs.

### Requirement: Event Synchronization
The system SHALL support bi-directional event synchronization.

#### Scenario: Sync Pending Events
- GIVEN local events with `is_synced = false`
- WHEN the sync engine pushes to `/api/v1/sync/push`
- THEN the server MUST persist events and return an acknowledgement.

### Requirement: Optimistic Concurrency
The system MUST prevent state corruption during concurrent updates.

#### Scenario: Version Conflict
- GIVEN a client pushing version 5 of stream X
- WHEN the server already has version 5 for stream X
- THEN the server MUST return `409 Conflict`.

## API Contracts

### Command API
`POST /api/v1/commands`
Payload: `{ "type": "string", "payload": "object" }`

### Sync API
`POST /api/v1/sync/push`
Payload: `{ "events": [] }`
