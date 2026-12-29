# passport-grpc-mockserver

Local gRPC mock for the Passport C++ scanner service. The Go API calls this
during local development and contract testing instead of the real C++ scanner.
All hostnames use the reserved `.test` namespace; all data is fabricated.
Never interpret results as live TLS scan output.

## Stack

[gripmock](https://github.com/tokopedia/gripmock) — a gRPC mock server driven
by a `.proto` file and JSON stub fixtures, no code required.

## Run locally (Docker + Docker Compose)

```bash
cd testing/passport-grpc-mockserver
docker compose up -d
docker compose logs grpc-mockserver
```

Confirm startup by checking logs for `Serving gRPC on port :4770`.
Stop with `docker compose down`.

## Ports

| Port | Purpose |
|------|---------|
| `127.0.0.1:4770` | gRPC endpoint — used by the Go API |
| `127.0.0.1:4771` | gripmock REST admin — add or remove stubs at runtime |

## Contract schema

`passport_scanner.proto` is the proposed contract between the Go API and the
C++ scanner. It defines the `ScannerService.Scan` RPC, all message types and
all enums. This is the single source of truth for local contract testing.

The Go API will generate client stubs from this file:

```bash
protoc --go_out=. --go-grpc_out=. passport_scanner.proto
```

The C++ scanner will generate server stubs using `grpc_cpp_plugin`. Do not
write generated stubs by hand. When a field is removed, reserve its number
and name before tagging a new release.

## Fixtures

Each `.json` file in `fixtures/` maps one `host` input to one stub response.
gripmock loads all stubs from the `/stub` volume on startup.

| Fixture | Host | Expected response |
|---------|------|-------------------|
| `healthy.json` | `healthy.passport.test` | `READY`, grade `A`, TLS 1.2 + 1.3 |
| `expiring.json` | `expiring.passport.test` | `READY`, grade `A`, cert expires within 30 days of frozen demo date |
| `expired.json` | `expired.passport.test` | `READY`, grade `T`, cert expired at frozen demo date |
| `legacy.json` | `legacy.passport.test` | `READY`, grade `F`, TLS 1.0 + 1.2, weak cipher flags |
| `pending.json` | `pending.passport.test` | `IN_PROGRESS`, no grade or cert yet |
| `error.json` | `error.passport.test` | `ERROR`, `SCAN_ERROR_CODE_INTERNAL` |
| `rate-limited.json` | `limited.passport.test` | `ERROR`, `SCAN_ERROR_CODE_RATE_LIMITED` |
| `unknown.json` | `unknown.passport.test` | gRPC status `NOT_FOUND` (code 5) |

Use a frozen demo clock at `2026-12-19 12:00 UTC` for predictable expiry
labels. Switch to real UTC time when integrating with the live scanner.

## Add a stub at runtime (without restarting)

```bash
curl -s -X POST http://127.0.0.1:4771/add \
  -H 'Content-Type: application/json' \
  -d @fixtures/healthy.json
```

## Call the mock from grpcurl

```bash
# Install: brew install grpcurl
grpcurl -plaintext \
  -d '{"host": "healthy.passport.test"}' \
  127.0.0.1:4770 \
  passport.scanner.v1.ScannerService/Scan
```

## Relationship to passport-api-mockserver

| | passport-api-mockserver | passport-grpc-mockserver |
|--|--|--|
| Protocol | HTTP/REST | gRPC |
| Caller | Flutter mobile app | Go Passport API |
| Schema | `openapi.yaml` | `passport_scanner.proto` |
| Mock tool | MockServer 9.4.1 | gripmock |
| Port | 1080 | 4770 |

The two mocks are independent. Run both when testing the full local stack.

## Notes

- The `.proto` schema is proposed and not yet ratified against the C++
  implementation. Align field names and types with the C++ scanner learning
  story before integration.
- gRPC status codes used in stubs follow the
  [gRPC status code spec](https://grpc.github.io/grpc/core/md_doc_statuscodes.html).
  `code: 5` is `NOT_FOUND`; `code: 8` is `RESOURCE_EXHAUSTED`.
- The gripmock admin port (`4771`) must not be exposed outside the host
  loopback interface in any environment.

Copyright © 2026 Brilliant Mind Software. [License](../../LICENSE.md).
