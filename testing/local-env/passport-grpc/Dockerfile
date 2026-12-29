# Passport gRPC Scanner — local development container.
# Multi-stage: builder compiles with CMake, runner copies the binary.
# No implementation code exists yet; this Dockerfile is a placeholder
# that will build once the C++ learning story is implemented.
# Build context: repo root (so proto/ and services/passport-grpc/ are in scope).

# ── Stage 1: builder ────────────────────────────────────────────────
FROM ubuntu:24.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    ninja-build \
    clang \
    clang-tidy \
    clang-format \
    libgrpc++-dev \
    libprotobuf-dev \
    protobuf-compiler \
    protobuf-compiler-grpc \
    libcurl4-openssl-dev \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src

COPY proto/ /src/proto/
COPY services/passport-grpc/ /src/services/passport-grpc/

WORKDIR /src/services/passport-grpc

RUN cmake -S . -B build \
      -G Ninja \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
      -DBUILD_TESTING=OFF \
    && cmake --build build --parallel

# ── Stage 2: runner ─────────────────────────────────────────────────
FROM ubuntu:24.04 AS runner

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    libgrpc++1 \
    libprotobuf32 \
    libcurl4 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /src/services/passport-grpc/build/passport-grpc /passport-grpc

# gRPC server port.
EXPOSE 50051

ENTRYPOINT ["/passport-grpc"]
