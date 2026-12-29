# MR: feature/develop → main

## Summary

This branch builds the full local development and testing infrastructure for the Passport monorepo. It covers three areas: the Flutter mobile domain utilities that are the first implemented code in the project, the localhost testing stack that lets the Go API and scanner be developed against realistic contract mocks, and the observability stack that lets telemetry be inspected locally before any cloud deployment.

---

## What was added

### 1. Flutter mobile domain utilities (`mobile/passport-mobile/`)

The first implemented code in the project — four pure Dart functions and their unit tests.

| File | Purpose |
|---|---|
| `lib/expiry.dart` | `classifyExpiry()` — maps a nullable `DateTime` to `expired / expiring / valid / unknown` using a 30-day warning window |
| `lib/grade_counts.dart` | `gradeCounts()` — tallies a list of nullable grade strings into a frequency map, bucketing nulls as `"unknown"` |
| `lib/host_filter.dart` | `selectHosts()` — filters a nullable host list by a caller-supplied predicate; returns empty on nil input |
| `lib/hostname.dart` | `normalizeHost()` — trims, lowercases and validates a hostname against RFC regex; throws structured `FormatException` on null, empty or malformed input |
| `pubspec.yaml` | Package manifest; `path`, `lints`, `test` dependencies |
| `analysis_options.yaml` | `package:lints/recommended` rule set |

**Tests** — 16 tests across 4 files, covering happy paths, boundary values, null inputs and error paths:

- `test/expiry_test.dart` — 4 tests
- `test/grade_counts_test.dart` — 4 tests
- `test/host_filter_test.dart` — 5 tests
- `test/hostname_test.dart` — 4 tests (includes RFC hostname format rejection, URL rejection, raw IP rejection)

---

### 2. Testing infrastructure — `testing/`

All localhost tooling lives under `testing/` for a consistent layout.

#### `testing/passport-api-mockserver/` (relocated from repo root)

REST mock for the Flutter mobile client. No change to content — moved to `testing/` to sit alongside the gRPC mock.

| File | Purpose |
|---|---|
| `compose.yaml` | MockServer 9.4.1, bound to `127.0.0.1:1080` |
| `expectations.json` | 12 fixture expectations (healthy, expiring, expired, multiple, legacy, pending, error, limited, malformed, bad-request, unknown, unavailable) |
| `openapi.yaml` | Proposed REST contract schema (OpenAPI 3.0, v0.2.0) |
| `fixtures/` | 12 human-readable JSON/text fixture files |

#### `testing/passport-grpc-mockserver/` (new)

gRPC mock for the Go Passport API. The Go API calls this during local development instead of the real C++ scanner.

| File | Purpose |
|---|---|
| `passport_scanner.proto` | **Contract schema** — `ScannerService.Scan` RPC, all message types (`ScanRequest`, `ScanResponse`, `Endpoint`, `EndpointDetails`, `Protocol`, `ProtocolSuites`, `CipherSuite`, `Certificate`) and all enums (`AssessmentStatus`, `CertificateType`, `ScanErrorCode`) |
| `compose.yaml` | gripmock, gRPC on `127.0.0.1:4770`, admin REST on `127.0.0.1:4771` |
| `fixtures/` | 8 stub files: `healthy`, `expiring`, `expired`, `legacy`, `pending`, `error`, `rate-limited`, `unknown` |

#### `testing/local-env/` (new)

Single Docker Compose file that starts the full local stack with one command.

| File | Purpose |
|---|---|
| `compose.yaml` | Orchestrates: REST mock, gRPC mock, OTel Desktop Viewer, OTel Collector. Go API and C++ scanner containers are present but commented as placeholders until their implementation stories are complete. |
| `otel-collector/Dockerfile` | OTel Collector Contrib `0.127.0` image with local config baked in |
| `otel-collector/config.yaml` | Receives OTLP over gRPC (4317) and HTTP (4318); fans out traces + metrics to the desktop viewer via OTLP; exposes Prometheus scrape endpoint on 8889; prints basic telemetry to stdout via the debug exporter |
| `passport-api/Dockerfile` | Multi-stage Go build placeholder targeting `cmd/passport-api` |
| `passport-grpc/Dockerfile` | Multi-stage CMake/Ninja C++ build placeholder for the scanner binary |

**Service dependency chain:**

```
otel-desktop-viewer (healthy)
  └── collector (waits for viewer)
passport-api-mockserver   (independent)
passport-grpc-mockserver  (independent)
```

---

### 3. Taskfile — new tasks

Six new tasks added to `Taskfile.yml`:

| Task | What it does |
|---|---|
| `task local:start` | Brings up all four services, prints port table |
| `task local:stop` | Tears down all containers |
| `task mock:api` | Starts + tails REST mock only |
| `task mock:grpc` | Starts + tails gRPC mock only |
| `task otel:collector` | Builds + starts OTel Collector only |
| `task otel:viewer` | Starts OTel Desktop Viewer only |

Also added four Dart task targets (`dart:deps`, `dart:analyze`, `dart:format`, `dart:lint`) targeting `services/passport-api`.

---

### 4. Build hygiene

| Change | Reason |
|---|---|
| `.gitignore` — `.kiro/settings/mcp.json` | Prevents Kiro MCP config (contains PAT) from being committed |
| `.gitignore` — `.idea/*`, `.idea` | Covers all JetBrains IDE artifact path variants |
| `.gitignore` — Docker build cache path | Keeps `testing/local-env/otel-collector/.docker-cache/` out of the index |

---

### 5. Root README

Full rewrite — see `README.md`. Additions:

- Mermaid architecture diagram covering all components, data flow, local test env and observability stack
- Request lifecycle flow description (Flutter → Go API → C++ scanner → SSL Labs → OTel)
- Full tech stack tables: languages, protocols, observability, infrastructure, Go patterns, C++ patterns, cybersecurity practices
- Local environment quickstart — `task local:start`, smoke-test commands for REST and gRPC mocks, OTel viewer instructions
- ShieldLens browser extension roadmap (companion product, Manifest V3, Chrome + Firefox)
- Updated monorepo structure tree

---

## Local environment — ports at a glance

| Service | URL / address |
|---|---|
| REST mock (MockServer) | `http://127.0.0.1:1080` |
| gRPC mock (gripmock) | `127.0.0.1:4770` |
| gRPC mock admin | `http://127.0.0.1:4771` |
| OTel Desktop Viewer | `http://127.0.0.1:8000` |
| OTel Collector OTLP HTTP | `http://127.0.0.1:4318` |
| OTel Collector OTLP gRPC | `127.0.0.1:4319` |
| Prometheus metrics | `http://127.0.0.1:8889/metrics` |

---

## How to verify

```bash
# Start everything
task local:start

# Smoke-test REST mock
curl -i 'http://127.0.0.1:1080/api/v1/assessments?host=healthy.passport.test'
curl -i 'http://127.0.0.1:1080/api/v1/assessments?host=expired.passport.test'

# Smoke-test gRPC mock
grpcurl -plaintext \
  -d '{"host": "healthy.passport.test"}' \
  127.0.0.1:4770 \
  passport.scanner.v1.ScannerService/Scan

# View traces
open http://localhost:8000

# Flutter domain utilities
cd mobile/passport-mobile && dart pub get && dart test

# Stop
task local:stop
```

---

## About Passport

Passport is a TDD learning project built in spare time by Javar Harris (brilliant-mind · The Go Engineer). It is a personal cybersecurity and networking platform that covers Go concurrency, C++ systems programming, mobile development with Flutter, distributed observability with OpenTelemetry, gRPC contract design, Docker and Kubernetes, and network security engineering — all inside a single monorepo with independent CI per component and a strict one-story-at-a-time WIP discipline.

No implementation code for the Go API or C++ scanner exists yet. The project advances story by story, test-first. The infrastructure scaffold in this branch gives the full local contract testing and observability environment needed to develop those services correctly from the first line of implementation code.
