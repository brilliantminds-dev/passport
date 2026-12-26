# Passport Mobile — Dart / Flutter

A cross-platform client for submitting TLS assessment requests, tracking progress, inspecting certificate chains and expiration, TLS versions, cipher suites and security findings, and caching selected results locally.

## Tech stack

- Dart, Flutter, HTTPS REST/JSON, typed models, repository and HTTP client interfaces, dependency injection, Flutter test and mocked HTTP.
- Planned SQLite caching and expiration; later secure token handling, JWT and OAuth/OIDC as appropriate.
- Android and iOS builds via independent GitHub Actions; future internal beta testing and TestFlight.
- Calls only the Go REST API via HTTPS. No direct SSL Labs or scanner access. Do not store credentials in source code or log sensitive scan results.

## Local quality checks

After the owner initializes Flutter, run from the root: `task mobile:test`, `task mobile:format`, `task mobile:lint`, `task mobile:analysis`. Install Task and Flutter SDK (includes Dart). Planned directories: lib/models, lib/services, lib/repositories, lib/screens, test, integration_test. Use unit/widget tests before implementation; mock the REST API.

Status: documentation scaffold. The owner will create the mobile project board later. No mobile application implementation has been added.

Owner: Javar Harris — The Go Engineer / brilliant-mind. Copyright © 2026 Brilliant Mind Software. [License](../../LICENSE.md) · [Contributions](../../CONTRIBUTING.md).
