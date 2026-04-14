# Core API & Sync Specification

## Purpose
Define the communication protocol between clients and the central server, ensuring data consistency in offline-first scenarios.

## Requirements

### Requirement: Centralized Application Configuration

The system MUST implement a centralized configuration mechanism to manage environment-specific parameters, specifically the backend host address.

#### Scenario: Backend IP Configuration
- GIVEN the `AppConfig` class
- WHEN the `API_HOST` constant is modified
- THEN all network requests MUST automatically use the new host address for the `baseUrl`.

#### Scenario: Default Port
- GIVEN no explicit port is provided in `AppConfig`
- WHEN the app initializes the network layer
- THEN it SHOULD fallback to port `8080` by default.

### Requirement: API Base URL Construction

The system SHALL construct the API `baseUrl` dynamically using the configured `API_HOST` and `PORT`.

#### Scenario: Dynamic URL resolution
- GIVEN `API_HOST` set to "10.0.0.15"
- WHEN the `ApiClient` is instantiated
- THEN the resulting `baseUrl` MUST be "http://10.0.0.15:8080/api/v1".

### Requirement: Command API
The system MUST provide a central endpoint to receive and validate business commands.

#### Scenario: Submit Valid Command
- GIVEN a `CreateSale` command
- WHEN sent to `POST /api/v1/commands`
- THEN the server MUST return `201 Created` with the resulting event IDs.

### Requirement: Command API for Shifts
The system MUST provide endpoints for shift management.

#### Scenario: Shift Command Endpoints
- **POST /api/v1/commands/shifts/start**: Validates and creates an OPEN shift.
- **POST /api/v1/commands/shifts/end**: Validates and closes an active shift.
- **GET /api/v1/shifts/current**: Returns the active shift for the device/user.

### Requirement: Sale Event Structure
Update the `SaleCreated` event to support multi-payment architecture.

#### Scenario: SaleCreated with Multiple Payments
- GIVEN a `CreateSale` command
- WHEN the event is generated
- THEN the `payload` MUST include a `payments` list containing `Payment` objects (method, amount, metadata).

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
