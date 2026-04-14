# Delta for Core API & Sync

## MODIFIED Requirements

### Requirement: Sale Event Structure
Update the `SaleCreated` event to support multi-payment architecture.
(Previously: Sale total was implicitly paid via a single method)

#### Scenario: SaleCreated with Multiple Payments
- GIVEN a `CreateSale` command
- WHEN the event is generated
- THEN the `payload` MUST include a `payments` list containing `Payment` objects (method, amount, metadata).

### Requirement: Command API for Shifts
The system MUST provide endpoints for shift management.

#### Scenario: Shift Command Endpoints
- **POST /api/v1/commands/shifts/start**: Validates and creates an OPEN shift.
- **POST /api/v1/commands/shifts/end**: Validates and closes an active shift.
- **GET /api/v1/shifts/current**: Returns the active shift for the device/user.
