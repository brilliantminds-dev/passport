# Passport Scanner — C++ gRPC Service

The private scanner is called by the Go API. It owns SSL Labs HTTPS requests, asynchronous polling, timeout/retry handling and translation into versioned protobuf results: TLS versions, cipher suites, endpoint grades, certificate subject/issuer/SAN/expiration and leaf, issuing/intermediate and root CA chain when available.

## Tech stack

- C++17+, RAII, smart pointers, interfaces, explicit lifetimes, lambdas and threading.
- gRPC C++, Protocol Buffers, protoc and grpc_cpp_plugin, CMake, libcurl, GoogleTest/GoogleMock, clang-format, clang-tidy, cppcheck.
- macOS development: install protobuf, gRPC and build tools using Homebrew; generate stubs from [shared contracts](../../proto/README.md).
- Mock the upstream SSL Labs client, propagate deadlines, respect rate limits, validate targets and normalize errors. Never connect to SSL Labs in unit tests.
- OpenTelemetry C++ SDK/OTLP sends telemetry to the owner's Docker collector; Prometheus metrics and separate log/trace pipelines.
- Independent Docker deployment to Fly.io private networking; no public scanner endpoint.

## Local quality checks

From root after initializing CMake: `task grpc:test`, `task grpc:format`, `task grpc:lint`, `task grpc:analysis`. Install Task, CMake, compiler, clang-format, clang-tidy, cppcheck and dependencies. Planned layout: include/, src/, tests/, build/; register GoogleTest tests with CTest and export compile_commands.json.

Work one story at a time from the [Passport board](https://github.com/orgs/brilliantminds-dev/projects/2). No implementation code yet.

Owner: Javar Harris — The Go Engineer / brilliant-mind. Copyright © 2026 Brilliant Mind Software. [License](../../LICENSE.md) · [Contributions](../../CONTRIBUTING.md).
