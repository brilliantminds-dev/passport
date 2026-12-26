# Passport API — Go REST Service

Passport's public application boundary. Accepts Flutter HTTPS assessment requests, validates targets, orchestrates asynchronous scans, calls the private C++ gRPC service and maps protobuf results into stable REST/JSON responses.

## Tech stack

- Go, net/http, encoding/json, context, gRPC-Go, Protobuf, OpenAPI.
- Table-driven tests, httptest, mocked scanner, goroutines, WaitGroups, bounded worker pools, cancellation/deadlines, dependency injection and adapters.
- OWASP: validate targets and bodies, mitigate SSRF, bound concurrency, preserve backwards compatibility and redact secrets.
- OpenTelemetry HTTP/gRPC instrumentation sends OTLP to the owner's Docker-hosted collector; Prometheus scrapes metrics; logs and traces use separate pipelines.
- Docker, independent Fly.io deployment and custom TLS domain (planned).

## Local quality checks

From the root: `task api:test`, `task api:format`, `task api:lint`, `task api:analysis`. Install Go, Task, gosec and govulncheck. Tests must use mocked scanner or fake HTTP servers, never live SSL Labs.

## TDD learning

Follow the [Passport board](https://github.com/orgs/brilliantminds-dev/projects/2) and [Go Concurrency Mastery](https://github.com/orgs/brilliantminds-dev/projects/8). One story at a time: red, green, refactor. Planned packages: cmd/passport-api, internal/passport, internal/transport/http, internal/scanner, internal/telemetry. Generate Go stubs from [shared contracts](../../proto/README.md). Application code is intentionally left to the owner.

Owner: Javar Harris — The Go Engineer / brilliant-mind. Copyright © 2026 Brilliant Mind Software. [License](../../LICENSE.md) · [Contributions](../../CONTRIBUTING.md).
