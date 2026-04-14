# Shifts Specification

## Purpose
Track cash drawer sessions (shifts) to ensure financial accountability and control over cash flow within the POS.

## Requirements

### Requirement: Shift Lifecycle Management
The system MUST manage the lifecycle of a shift (Caja), tracking who opened it, when, and with how much money.

#### Scenario: Open a new shift
- GIVEN the user has no active OPEN shift
- WHEN the user provides an `initial_balance` (cash in drawer)
- THEN a new `Shift` MUST be created
- AND status MUST be `OPEN`
- AND `start_time` MUST be set to current timestamp.

#### Scenario: Close an active shift
- GIVEN an active `OPEN` shift
- WHEN the user provides a `final_balance` (counted cash)
- THEN the shift status MUST be updated to `CLOSED`
- AND `end_time` MUST be set to current timestamp.

#### Scenario: Prevent concurrent shifts on same device
- GIVEN an active `OPEN` shift on the current device
- WHEN any user attempts to open a new shift
- THEN the system MUST reject the request
- AND inform that a shift is already in progress.

### Requirement: Shift Data Model
The system SHALL persist shift data with the following fields:
- **id**: UUID (Primary Key)
- **user_id**: UUID (Foreign Key to Users)
- **start_time**: Timestamp (NOT NULL)
- **end_time**: Timestamp (Nullable)
- **initial_balance**: Integer (Cents, NOT NULL)
- **final_balance**: Integer (Cents, Nullable)
- **status**: Enum (OPEN, CLOSED)
