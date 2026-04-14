# Delta for Core

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: API Base URL Construction

The system SHALL construct the API `baseUrl` dynamically using the configured `API_HOST` and `PORT`.
(Previously: The baseUrl was hardcoded in multiple locations or passed as a build-time argument).

#### Scenario: Dynamic URL resolution
- GIVEN `API_HOST` set to "10.0.0.15"
- WHEN the `ApiClient` is instantiated
- THEN the resulting `baseUrl` MUST be "http://10.0.0.15:8080/api/v1".
