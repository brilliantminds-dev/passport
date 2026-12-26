# Passport | TLS & Certificate Intelligence

**Owner:** Javar Harris (aka The Go Engineer, aka brilliant-mind) · **Brilliant Mind Software**

Passport is a private, multi-language cybersecurity application for examining the TLS posture of internet-facing domains. It will let users request and track asynchronous SSL Labs assessments and view normalized, actionable findings: certificate subject/issuer, expiration, full certificate chain (leaf, issuing/intermediate CA and root CA when available), protocol versions, cipher suites, trust and security findings, and endpoint grades. It is a learning-driven project under active development; features below describe the target architecture, not a deployed product.

## Architecture

```mermaid
flowchart LR
  M[Flutter mobile app] -->|HTTPS / REST JSON| A[Go Passport API]
  A -->|Private gRPC / Protobuf| G[C++ Passport scanner]
  G -->|HTTPS| S[SSL Labs API]
  A -. OTLP .-> O[Self-hosted OTel Collector in Docker]
  G -. OTLP .-> O
  O -->|Metrics endpoint| P[Prometheus]
  O -->|Logs| L[Log backend / Docker logs]
  O -->|Traces| T[Tracing backend - planned]
```

The mobile client never calls the scanner or SSL Labs directly. The Go API owns the public contract, validation, orchestration, cancellation, concurrency limits and stable error responses. The private C++ gRPC service isolates the upstream SSL Labs workflow and maps its results into the shared protobuf contract. Each backend will be independently containerized and deployed to Fly.io; the scanner will remain private. The public API will use a custom DNS name and TLS certificate once provisioning is complete.

## Monorepo structure

```text
passport/
├── .github/workflows/         # Independent CI workflows
├── services/
│   ├── passport-api/         # Go REST service
│   └── passport-grpc/        # C++ gRPC scanner
├── mobile/passport-mobile/    # Dart / Flutter client
├── proto/                     # Shared protobuf contracts
├── Taskfile.yml               # Component-scoped development tasks
├── README.md
├── LICENSE.md
└── CONTRIBUTING.md
```

| Component | Technology and purpose |
| --- | --- |
| [Passport API](services/passport-api/README.md) | Go, net/http, JSON, context, gRPC-Go, table-driven tests, httptest, mocks, OpenAPI |
| [Passport gRPC scanner](services/passport-grpc/README.md) | C++17+, gRPC C++, Protocol Buffers, CMake, libcurl, GoogleTest/GoogleMock, Clang tooling |
| [Passport Mobile](mobile/passport-mobile/README.md) | Dart, Flutter, HTTPS REST, SQLite (planned local caching), Flutter test, platform-specific builds |
| [Shared contracts](proto/README.md) | protoc, versioned protobuf definitions, generated Go and C++ stubs |
| Delivery | Docker, Fly.io, GitHub Actions, Task (go-task) |
| Observability | OpenTelemetry SDKs and OTLP, owner's Docker-hosted OpenTelemetry Collector, Prometheus for metrics; Docker logs or a dedicated log backend for logs; traces routed separately |

## Observability and security

Instrument HTTP and gRPC calls with OpenTelemetry traces, counters and latency histograms, propagate correlation context, and export OTLP to the owner's self-hosted Docker-based collector. Prometheus scrapes the collector's metrics endpoint; it is not a general-purpose log store. Structured application logs will be routed through the collector to Docker logs or a dedicated logging backend, with trace IDs for correlation. Collector access, TLS and credentials must be configured securely; no secrets belong in the repository. Protect the scanner with private networking and authenticated service-to-service calls, validate and constrain targets to mitigate SSRF, bound upstream retries and concurrency, honor rate limits, avoid logging sensitive data, and test failure paths.

## Development

Install [Task](https://taskfile.dev), Go, CMake/Clang and Flutter as needed. From the root run `task --list-all` and the relevant component commands:

| Component | Test | Format | Lint | Analysis |
| --- | --- | --- | --- | --- |
| Go API | `task api:test` | `task api:format` | `task api:lint` | `task api:analysis` |
| C++ scanner | `task grpc:test` | `task grpc:format` | `task grpc:lint` | `task grpc:analysis` |
| Flutter | `task mobile:test` | `task mobile:format` | `task mobile:lint` | `task mobile:analysis` |

Start one story at a time (WIP = 1). Study the lesson and UML, sketch pseudocode, write a failing unit test and mocks, implement only the behavior required, refactor, and run the quality gates. Unit tests must not call real SSL Labs or require credentials. Bouncer remains a separate Java repository.

## Project boards

- [Passport — Go TLS Assessment API](https://github.com/orgs/brilliantminds-dev/projects/2): ordered curriculum, design diagrams, TDD, acceptance criteria and OWASP secure coding.
- [Go Concurrency Mastery — Learning & TDD](https://github.com/orgs/brilliantminds-dev/projects/8): focused Go concurrency practice.
- Mobile development board: to be created by the owner later.

## Owner & contributions

Javar Harris — The Go Engineer / brilliant-mind

- [Portfolio](https://javar-harris.carrd.co)
- [LinkedIn](https://www.linkedin.com/in/brilliant-mind)
- [Email](mailto:brilliantmindsdev@gmail.com)
- [Contribution policy](CONTRIBUTING.md)

Copyright © 2026 Brilliant Mind Software. All rights reserved. Private and proprietary; see [LICENSE.md](LICENSE.md). No unauthorized cloning, forking, copying or redistribution.
