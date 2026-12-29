# Passport Mobile — local MockServer starter

This is a local-only simulation and a **proposed** Passport API contract, not the actual Passport Go API and not a complete copy of SSL Labs. All hostnames use the reserved .test namespace, IPs are documentation addresses, and all certificates, grades and events are fabricated. Never interpret them as live TLS results. No requests are forwarded to SSL Labs or any assessed host. The mock is bound to the host loopback interface.

## Run locally (Docker + Docker Compose)

```bash
cd Passport_Mobile_MockServer
docker compose up -d
docker compose logs mockserver
curl -i 'http://127.0.0.1:1080/api/v1/assessments?host=healthy.passport.test'
```

Allow startup time. Confirm HTTP 200 and READY. Stop with `docker compose down`. After editing expectations.json, restart the service to reload expectations.

The `fixtures/` folder contains separate human-readable sample responses. MockServer loads only `expectations.json`; if you edit a fixture, also update its corresponding response-body string in expectations.json. The malformed file is intentionally invalid JSON.

| host | Expected response |
| --- | --- |
| healthy.passport.test | 200 READY, grade A, TLS 1.2/1.3 and corresponding cipher suites |
| expiring.passport.test | 200 READY, grade A, expiration within 30 days of the frozen demo date |
| expired.passport.test | 200 READY, grade T, certificate expired at frozen demo date |
| multiple.passport.test | 200 READY, endpoint grades A and B; different cipher sets; no certificate array entries |
| legacy.passport.test | 200 READY, synthetic grade F; TLS 1.0/1.2, weak and insecure cipher flags |
| pending.passport.test | 200 IN_PROGRESS, no grade/cert yet; always pending |
| error.passport.test | 200 ERROR, logical assessment failure |
| limited.passport.test | 429 + Retry-After: 30 |
| malformed.passport.test | 200 with invalid JSON |
| bad-request.passport.test | 400 JSON error |
| unknown.passport.test | 404 JSON report-not-found error |
| unavailable.passport.test | 503 JSON service-unavailable error |

Use a frozen demo clock at 2026-12-19 12:00 UTC to demonstrate expiry labels predictably; use the actual current UTC time after switching to the real API. Display “Simulated” and recorded timestamp prominently. Always display grades and supported cipher suites per endpoint; certificates are host-level reported objects in these fixtures, not directly assigned to endpoints.

### Inspect cipher suites

Response path: `endpoints[].details.suites[].list[]`, grouped by numerical protocol ID matching `endpoints[].details.protocols[].id`. TLS 1.0 = 769, TLS 1.2 = 771, TLS 1.3 = 772. Each suite has a decimal IANA ID, cipher suite name, symmetric algorithm strength in bits and optional key-exchange/group details. The SSL Labs-style quality flag q=0 indicates insecure, q=1 weak; missing/null indicates no reported flag, not guaranteed security. These are **supported suites**, not a record of a single negotiated handshake. The legacy flags/grades are synthetic; the mock never negotiates or scans.

```bash
curl -s 'http://127.0.0.1:1080/api/v1/assessments?host=legacy.passport.test'
# Optional, if jq is installed:
curl -s 'http://127.0.0.1:1080/api/v1/assessments?host=healthy.passport.test' | jq '.endpoints[].details.suites'
```

## Device addresses

- Host terminal / iOS simulator or macOS app: start with http://127.0.0.1:1080
- Android Studio emulator: http://10.0.2.2:1080 (host loopback alias)
- Android USB device: optionally use adb reverse tcp:1080 tcp:1080 and http://127.0.0.1:1080; revoke the reverse when finished. A physical iPhone normally needs a separate local-network setup; prefer simulator for this mock rather than exposing MockServer's administrative endpoints to the LAN.
- HTTP is only for debug simulations. Use HTTPS with normal certificate validation for deployed Passport. Never globally disable certificate checks or send real secrets through the mock.

## Contract

HTTP GET /api/v1/assessments?host=<hostname>. No auth required for mock. See openapi.yaml (proposed v0.2.0) for the typed request and response definitions, including ProtocolSuites and CipherSuite. Mock behavior is intentionally limited to fixture hosts; unmatched paths or hostnames may return MockServer’s generic 404. Response subset is SSL Labs v4-style Host / Endpoint / Cert data; timestamps in this **mock contract** are epoch milliseconds. Field names are based on documented SSL Labs response structures. Your Passport API may choose a normalized response or asynchronous jobs; reconcile it deliberately before integration.

See [SSL Labs API v4 reference](https://github.com/ssllabs/ssllabs-scan/blob/master/ssllabs-api-docs-v4.md), [MockServer initialization](https://www.mock-server.com/mock_server/running_mock_server.html), and [Android emulator address space](https://developer.android.com/studio/run/emulator-networking-address).

The configuration and JSON fixtures were checked structurally but not executed against Docker in the assistant's environment. Use curl and compose logs to verify locally.
