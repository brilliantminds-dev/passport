# OpenTelemetry Collector — local Passport development image.
# Uses the contrib distribution for the full exporter/processor set.
# Build context: testing/local-env/otel-collector/

FROM otel/opentelemetry-collector-contrib:0.127.0

# Copy the local config into the image so the collector is self-contained.
# The compose file also bind-mounts this file so live edits take effect
# after a `docker compose restart collector`.
COPY config.yaml /etc/otelcol-contrib/config.yaml

# OTLP gRPC, OTLP HTTP, Prometheus metrics scrape endpoint.
EXPOSE 4317 4318 8889

CMD ["--config=/etc/otelcol-contrib/config.yaml"]
