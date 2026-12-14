# Passport — Go TLS Assessment API

Passport is a Go REST API for submitting TLS and certificate assessments to the SSL Labs API, tracking asynchronous scans, and returning stable, safe results.

**Implementation language: Go.** This repository is the Go implementation of the Passport project. Bouncer remains a separate Java project.

## Learning and development approach

This project is also a focused Go learning path. Implement one backlog story at a time and write the tests before the implementation. Use a small design sketch and pseudocode before coding. You write the implementation yourself.

Prefer the Go standard library where practical:

- `net/http` for the REST API and SSL Labs client
- `context` for request cancellation and deadlines
- `encoding/json` for API payloads
- `httptest` for isolated HTTP tests
- table-driven tests for input, error, and response cases

Keep the SSL Labs client behind a testable boundary. Unit tests must not call the live service or require real credentials. Validate inputs, bound upstream time and concurrency, avoid logging secrets, and return stable error responses.

## Current repository contents

The repository contains a Go module, an initial `internal/passport` package boundary, and Go-oriented ignore rules. The application implementation will be added through the ordered Passport project stories.

## Development checks

```sh
gofmt -w .
go test ./...
go test -race ./...
```

Run checks relevant to the change before marking a story done. Add security and static-analysis checks as the application structure is established.

## Project tracking

Use the [Passport — Go TLS Assessment API project](https://github.com/orgs/brilliantminds-dev/projects/2) for the learning curriculum, design notes, acceptance criteria, and TDD scenarios.
