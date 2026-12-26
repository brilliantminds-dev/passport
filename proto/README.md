# Shared Protocol Buffer Contracts

This directory owns the versioned contract between the Go REST API and private C++ scanner. Flutter consumes the public REST contract, not protobuf.

Planned schema: passport/v1/certificate.proto. Define scan request, status, result and error semantics, including endpoint grades, TLS versions, cipher suites, certificate subject/issuer/SAN/expiration, and the leaf, intermediate/issuing and root CA chain when available.

Install protoc, protoc-gen-go, protoc-gen-go-grpc and grpc_cpp_plugin from official tooling. On macOS, protobuf and gRPC are available via Homebrew. Generate language-specific stubs into the component directories when the schema is designed: never write generated stubs by hand. Reserve removed field numbers and names; test compatibility and serialization. Both backend CI workflows run on contract changes.

No actual protobuf schema or generated code is present yet; the owner will implement these in TDD learning stories. Copyright © 2026 Brilliant Mind Software. [License](../LICENSE.md).
