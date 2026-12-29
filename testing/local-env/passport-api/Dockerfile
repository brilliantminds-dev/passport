# Passport Go API — local development container.
# Multi-stage: builder compiles the binary, runner is a minimal image.
# No implementation code exists yet; this Dockerfile is a placeholder
# that will build once cmd/passport-api is implemented.
# Build context: repo root (so the full module is in scope).

# ── Stage 1: builder ────────────────────────────────────────────────
FROM golang:1.26-alpine AS builder

WORKDIR /src

# Cache dependencies before copying source.
COPY services/passport-api/go.mod services/passport-api/go.sum* ./
RUN go mod download

COPY services/passport-api/ .

# CGO disabled for a fully static binary.
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -trimpath -ldflags="-s -w" \
    -o /bin/passport-api ./cmd/passport-api

# ── Stage 2: runner ─────────────────────────────────────────────────
FROM gcr.io/distroless/static-debian12:nonroot AS runner

COPY --from=builder /bin/passport-api /passport-api

# REST API port.
EXPOSE 8080

ENTRYPOINT ["/passport-api"]
