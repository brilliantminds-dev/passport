# Passport — TLS & Certificate Intelligence Platform

**Owner:** Javar Harris (aka brilliant-mind · aka The Go Engineer) · **Brilliant Mind Software**
**Status:** Active hobby project — TDD learning-driven development in progress

---

Passport is a personal cybersecurity and networking platform built in spare time to sharpen full-stack engineering skills across multiple languages and disciplines simultaneously. It inspects the TLS posture of internet-facing domains: certificate chains, expiration windows, protocol versions, cipher suite quality, endpoint grades and security findings — surfaced through a cross-platform mobile app and backed by a privately deployed multi-language service mesh.

This is not a deployed product. It is a deliberate, story-by-story TDD curriculum designed by the owner to master Go concurrency, C++ systems programming, mobile development, distributed systems observability, and cybersecurity engineering at depth.

---

## Architecture

```mermaid
flowchart TD
    subgraph Client["📱 Mobile Client"]
        MOB["Flutter App\n(Dart)"]
    end

    subgraph API["🌐 Go Passport API"]
        direction TB
        HTTP["REST Handler\nnet/http · OpenAPI"]
        ORCH["Orchestrator\ngoroutines · WaitGroups\nbounded worker pools\ncancellation · deadlines"]
        SCAN_CLIENT["gRPC Scanner Client\ngRPC-Go · Protobuf"]
        OTEL_API["OTel SDK\ntraces · metrics · logs"]
        HTTP --> ORCH --> SCAN_CLIENT
        HTTP --- OTEL_API
        ORCH --- OTEL_API
    end

    subgraph GRPC["🔒 C++ Scanner (private)"]
        direction TB
        GRPC_SVC["gRPC Server\ngRPC C++ · Protobuf"]
        POLLER["Async Poller\nlibcurl · threading\ntimeout · retry · rate-limit"]
        OTEL_GRPC["OTel C++ SDK\ntraces · metrics"]
        GRPC_SVC --> POLLER
        GRPC_SVC --- OTEL_GRPC
    end

    subgraph UPSTREAM["☁️ Upstream"]
        SSL["SSL Labs API v4\n(HTTPS)"]
    end

    subgraph OBS["📊 Observability Stack"]
        direction TB
        COLL["OTel Collector\n(Contribs · Docker)"]
        PROM["Prometheus\nmetrics scrape :8889"]
        VIEWER["OTel Desktop Viewer\ntraces · spans :8000"]
        LOGS["Docker logs\nstructured log sink"]
        COLL --> PROM
        COLL --> VIEWER
        COLL --> LOGS
    end

    subgraph DEPLOY["🚀 Deployment"]
        FLY["Fly.io\nindependent containers\nprivate networking"]
        K8S["Kubernetes\nplanned migration path"]
    end

    subgraph LOCAL["🧪 Local Test Env"]
        AMOCK["REST MockServer\nport 1080"]
        GMOCK["gRPC gripmock\nport 4770"]
        LVIEWER["OTel Desktop Viewer\nport 8000"]
        LCOLL["OTel Collector\nport 4318/4319"]
    end

    MOB -->|"HTTPS · REST/JSON"| HTTP
    SCAN_CLIENT -->|"Private gRPC · Protobuf"| GRPC_SVC
    POLLER -->|"HTTPS"| SSL
    OTEL_API -->|"OTLP gRPC"| COLL
    OTEL_GRPC -->|"OTLP gRPC"| COLL
    API -.->|"containerized"| FLY
    GRPC -.->|"private network"| FLY
    FLY -.->|"future"| K8S

    MOB -.->|"local dev"| AMOCK
    SCAN_CLIENT -.->|"local dev"| GMOCK
    OTEL_API -.->|"local dev"| LCOLL
    OTEL_GRPC -.->|"local dev"| LCOLL
    LCOLL --> LVIEWER
```

**Data flow — request lifecycle:**

```
Flutter app
  → HTTPS GET /api/v1/assessments?host=<hostname>
    → Go API validates target, checks SSRF rules
      → gRPC ScanRequest to C++ scanner (private network)
        → C++ polls SSL Labs HTTPS, retries, respects rate limits
          → returns ScanResponse (Protobuf)
        → Go API maps Protobuf → REST/JSON
      → Go API returns JSON response to mobile client
  → OTel spans + metrics emitted at every boundary
    → OTel Collector fans out to Prometheus + Viewer + logs
```

---

## Tech stack

### Languages & runtimes

| | Technology | Use |
|---|---|---|
| Go | `1.26` | REST API, orchestration, gRPC client |
| C++ | `C++17` | Private scanner, async polling |
| Dart / Flutter | `SDK ^3.14` | Cross-platform mobile client |

### Protocols & contracts

| Technology | Role |
|---|---|
| REST / JSON (HTTPS) | Public mobile↔API boundary |
| gRPC | Private API↔scanner boundary |
| Protocol Buffers | Versioned API↔scanner contract schema (`passport_scanner.proto`) |
| OpenAPI 3.0 | Public REST contract schema (`openapi.yaml`) |
| OTLP | Telemetry transport (traces, metrics, logs) |

### Observability

| Technology | Role |
|---|---|
| OpenTelemetry SDK (Go) | HTTP + gRPC instrumentation, OTLP export |
| OpenTelemetry C++ SDK | Scanner instrumentation, OTLP export |
| OTel Collector (Contrib) | Fan-out: Prometheus, desktop viewer, logs |
| Prometheus | Metrics scrape and storage |
| OTel Desktop Viewer (Kamterra) | Local trace and span inspection |

### Infrastructure & delivery

| Technology | Role |
|---|---|
| Docker + Docker Compose | Local environment, container builds |
| Fly.io | Independent service deployment, private networking |
| Kubernetes | Planned migration and production orchestration path |
| GitHub Actions | Independent CI per component (Go, C++, Flutter) |
| Task (go-task) | Monorepo development task runner |

### Go API — patterns & techniques

| Category | Details |
|---|---|
| Concurrency | Goroutines, `sync.WaitGroup`, bounded worker pools, `context` cancellation and deadlines, `select`, channel fan-out |
| Design patterns | Adapter, Repository, Dependency Injection, Strategy, Circuit Breaker (planned) |
| Algorithms | Bounded retry with exponential back-off and jitter, concurrent fan-out/collect, deadline propagation |
| Testing | Table-driven tests, `httptest`, interface mocking, test doubles |

### C++ scanner — patterns & techniques

| Category | Details |
|---|---|
| Memory & ownership | RAII, smart pointers (`unique_ptr`, `shared_ptr`), explicit lifetimes |
| Concurrency | `std::thread`, lambdas, async task coordination |
| Design patterns | Interface segregation, adapter over `libcurl`, mock injection for GoogleTest |
| Build | CMake, Ninja, GoogleTest/GoogleMock, CTest |
| Static analysis | `clang-tidy`, `clang-format`, `cppcheck` |

### Cybersecurity & network defense

| Area | Applied practice |
|---|---|
| SSRF mitigation | Validate and allowlist scan targets before any outbound request |
| Input validation | Hostname format enforcement at API, gRPC and mobile layers |
| Concurrency limits | Bounded worker pools prevent resource exhaustion |
| Rate limit respect | C++ scanner honors upstream `Retry-After` headers |
| Secrets hygiene | No credentials in source; `.gitignore` guards MCP config and env files |
| Private networking | Scanner has no public endpoint; API↔scanner traffic on Fly.io private network |
| TLS enforcement | HTTPS-only public API; plain HTTP is local mock only |
| Dependency scanning | `govulncheck` in Go CI; planned equivalent for C++ |
| SAST | `gosec` in Go CI; `cppcheck` + `clang-tidy` for C++ |
| Certificate intelligence | Expiry windows, chain validation, trust anchors, weak/insecure cipher flagging |

---

## ShieldLens — Browser Extension (roadmap)

ShieldLens is the planned browser extension companion to Passport, bringing real-time TLS intelligence directly into the browser. It will inspect the active site's certificate, TLS version and cipher suite on every page load and surface a grade, expiry warning and security findings without leaving the browser.

**Scope**

- Reads the active tab's TLS handshake metadata via browser extension APIs
- Calls the Passport API to fetch a full SSL Labs assessment for the domain
- Displays grade badge, certificate subject/expiry, protocol version and cipher suite quality in a compact popup
- Flags expired, expiring or weak certificates with color-coded severity indicators

**Benefit & value**

ShieldLens removes friction for developers, security engineers and technically aware users who want to audit the TLS posture of any domain they visit without leaving the browser or running CLI tools. Combined with Passport's backend, it becomes a persistent, session-aware security lens on every site.

**Roadmap**

| Milestone | Description |
|---|---|
| v0.1 | Manifest V3 extension scaffold, popup UI, read active tab hostname |
| v0.2 | Call Passport API, display grade + expiry badge |
| v0.3 | Certificate chain detail view, cipher suite breakdown |
| v0.4 | Offline cache of recent results, expiry notifications |
| v1.0 | Firefox + Chrome release, Passport account integration |

ShieldLens is not yet started. It is scoped as a future learning story after the core Passport platform reaches its first deployed milestone.

---

## Deployment

### Fly.io

Each backend service deploys independently to [Fly.io](https://fly.io) using its own `fly.toml` scaffold. The scanner has no public endpoint — it runs on Fly.io private networking and is only reachable from the Go API via the internal DNS name `passport-grpc.internal:50051`.

| Service | Config | App name | Public |
|---|---|---|---|
| Go REST API | `services/passport-api/fly.toml` | `passport-api` | Yes — HTTPS on custom domain |
| C++ scanner | `services/passport-grpc/fly.toml` | `passport-grpc` | No — private network only |

Both configs are scaffolds. They activate when implementation code is complete.

**Deploy the API:**
```bash
fly deploy --config services/passport-api/fly.toml
fly secrets set --config services/passport-api/fly.toml \
  GRPC_TARGET=passport-grpc.internal:50051 \
  OTEL_EXPORTER_OTLP_ENDPOINT=<collector-address>
```

**Deploy the scanner:**
```bash
fly deploy --config services/passport-grpc/fly.toml
fly secrets set --config services/passport-grpc/fly.toml \
  OTEL_EXPORTER_OTLP_ENDPOINT=<collector-address>
```

Both services run in the same Fly.io region (`iad`) so private networking latency is minimal. The scanner `fly.toml` uses a raw TCP service on port 50051 (gRPC); the API `fly.toml` uses an HTTP service with `force_https = true`. Neither config commits secrets — all sensitive values go through `fly secrets set`.

### Kubernetes (planned)

Kubernetes is the planned production path after Fly.io proves the architecture. Each service gets its own Deployment, Service and HorizontalPodAutoscaler. The scanner Service will be `ClusterIP`-only (no external exposure). Config maps and Secrets will replace the Fly.io env/secrets model. The OTel Collector will deploy as a DaemonSet or sidecar depending on the cluster topology.

---

## GitHub Actions workflows

| Workflow | File | Trigger |
|---|---|---|
| Go API CI | `.github/workflows/go-api.yml` | Push/PR touching `services/passport-api/` |
| C++ gRPC CI | `.github/workflows/cpp-grpc.yml` | Push/PR touching `services/passport-grpc/` |
| Flutter Mobile CI | `.github/workflows/flutter-mobile.yml` | Push/PR touching `mobile/passport-mobile/` |
| Build failure notification | `.github/workflows/notify-on-failure.yml` | Any CI workflow completes with `failure` |
| PAT rotation reminder | `.github/workflows/token-rotation-reminder.yml` | Daily schedule (09:00 UTC) |

### Build failure notifications

When any CI workflow fails, `notify-on-failure.yml` opens a GitHub issue labelled `build-failure` with a direct link to the failed run, the branch, commit SHA and suggested fix steps. GitHub delivers an email to `brilliantmindsdev@gmail.com` for every new issue — ensure issue notifications are enabled at [github.com/settings/notifications](https://github.com/settings/notifications).

### PAT rotation reminder

`token-rotation-reminder.yml` runs daily and opens a `pat-rotation` issue on day 85 from the token creation date, giving a 5-day window before the 90-day expiry. To reset the clock after rotating the token, update `TOKEN_CREATED_DATE` in that workflow file, commit and push.

---

## Running locally

### Prerequisites

- Docker Desktop (or Docker Engine + Compose plugin)
- [Task](https://taskfile.dev) (`brew install go-task`)

### Start the full local environment

```bash
task local:start
```

This brings up all four services and prints the access URLs:

| Service | URL |
|---|---|
| REST mock (MockServer) | `http://127.0.0.1:1080` |
| gRPC mock admin (gripmock) | `http://127.0.0.1:4771` |
| OTel Desktop Viewer | `http://127.0.0.1:8000` |
| OTel Collector OTLP HTTP | `http://127.0.0.1:4318` |
| OTel Collector OTLP gRPC | `127.0.0.1:4319` |
| Prometheus metrics | `http://127.0.0.1:8889/metrics` |

Stop everything:

```bash
task local:stop
```

### Run individual services

```bash
task mock:api         # REST MockServer only
task mock:grpc        # gRPC gripmock only
task otel:collector   # OTel Collector only
task otel:viewer      # OTel Desktop Viewer only
```

### Smoke-test the REST mock

```bash
curl -i 'http://127.0.0.1:1080/api/v1/assessments?host=healthy.passport.test'
curl -i 'http://127.0.0.1:1080/api/v1/assessments?host=expired.passport.test'
```

### Smoke-test the gRPC mock

```bash
# brew install grpcurl
grpcurl -plaintext \
  -d '{"host": "healthy.passport.test"}' \
  127.0.0.1:4770 \
  passport.scanner.v1.ScannerService/Scan
```

### View traces

Open `http://localhost:8000` after starting the environment. Any service that sends OTLP to `127.0.0.1:4318` (HTTP) or `127.0.0.1:4319` (gRPC) will appear in the desktop viewer.

### Local environment layout

```
testing/
├── local-env/
│   ├── compose.yaml                    ← orchestrates all services
│   ├── otel-collector/
│   │   ├── Dockerfile
│   │   └── config.yaml
│   ├── passport-api/
│   │   └── Dockerfile                  (placeholder)
│   └── passport-grpc/
│       └── Dockerfile                  (placeholder)
├── passport-api-mockserver/
│   ├── expectations.json
│   ├── openapi.yaml
│   └── fixtures/
└── passport-grpc-mockserver/
    ├── passport_scanner.proto          ← gRPC contract schema
    ├── compose.yaml
    └── fixtures/
```

---

## Monorepo structure

```
passport/
├── .github/workflows/           # Independent CI per component
├── services/
│   ├── passport-api/            # Go REST service
│   └── passport-grpc/           # C++ gRPC scanner
├── mobile/
│   └── passport-mobile/         # Dart / Flutter client
├── proto/                       # Shared protobuf contracts
├── testing/
│   ├── local-env/               # Docker Compose local environment
│   ├── passport-api-mockserver/ # REST mock (MockServer)
│   └── passport-grpc-mockserver/# gRPC mock (gripmock) + proto schema
├── Taskfile.yml
├── README.md
├── LICENSE.md
└── CONTRIBUTING.md
```

| Component | Technology |
|---|---|
| [Go API](services/passport-api/README.md) | Go, net/http, gRPC-Go, OpenTelemetry, OpenAPI |
| [C++ scanner](services/passport-grpc/README.md) | C++17, gRPC C++, Protobuf, CMake, libcurl, OTel C++ SDK |
| [Flutter client](mobile/passport-mobile/README.md) | Dart, Flutter, HTTPS REST, SQLite (planned) |
| [Shared contracts](proto/README.md) | protoc, versioned Protobuf |
| [Local env](testing/local-env/) | Docker Compose, MockServer, gripmock, OTel Collector, OTel Desktop Viewer |

---

## Development workflow

Install [Task](https://taskfile.dev), Go, CMake/Clang and Flutter as needed. Run `task --list-all` from the repo root.

| Component | Test | Format | Lint | Analysis |
|---|---|---|---|---|
| Go API | `task api:test` | `task api:format` | `task api:lint` | `task api:analysis` |
| C++ scanner | `task grpc:test` | `task grpc:format` | `task grpc:lint` | `task grpc:analysis` |
| Flutter | `task mobile:test` | `task mobile:format` | `task mobile:lint` | `task mobile:analysis` |

**TDD discipline:** one story at a time, WIP = 1. Study the design, sketch pseudocode, write a failing test, implement the minimum behavior, refactor, run quality gates. Unit tests never call SSL Labs or require credentials.

---

## Project boards

- [Passport — Go TLS Assessment API](https://github.com/orgs/brilliantminds-dev/projects/2)
- [Go Concurrency Mastery](https://github.com/orgs/brilliantminds-dev/projects/8)

---

## Owner

Javar Harris — The Go Engineer / brilliant-mind

- [Portfolio](https://javar-harris.carrd.co)
- [LinkedIn](https://www.linkedin.com/in/brilliant-mind)
- [Email](mailto:brilliantmindsdev@gmail.com)

Copyright © 2026 Brilliant Mind Software. All rights reserved. Private and proprietary — see [LICENSE.md](LICENSE.md). No unauthorized cloning, forking, copying or redistribution.
