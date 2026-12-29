# Passport — Kubernetes manifests

This directory contains Kubernetes manifests for deploying Passport to a
managed K8s cluster (EKS, GKE, or Fly Kubernetes once it reaches GA).
They are the production migration path from the current Fly.io Machines
(`fly.toml`) deployment.

---

## Two deployment models — understand the difference

| | Fly.io Machines | Kubernetes |
|---|---|---|
| Config file | `services/*/fly.toml` | `k8s/**/*.yaml` |
| Use now | ✅ hobby/staging | — |
| Use for production scale | — | ✅ |
| Rolling deploy | `[deploy] strategy = "rolling"` in toml | `RollingUpdate` in Deployment spec |
| Autoscaling | `auto_stop_machines`, `min_machines_running` | `HorizontalPodAutoscaler` |
| Readiness probe | `[checks]` in toml | `readinessProbe` in container spec |
| Network isolation | Fly.io private networking (WireGuard 6PN) | `NetworkPolicy` resources |
| Secrets | `fly secrets set` | `Secret` manifest + secret manager |
| Port 50051 hidden | No `[[services]]` block in grpc toml | `ClusterIP` Service + `NetworkPolicy` |

---

## Directory structure

```
k8s/
├── base/
│   └── namespace.yaml              # passport namespace
├── passport-api/
│   ├── deployment.yaml             # Go REST API pods
│   ├── service.yaml                # LoadBalancer on 443 (public)
│   ├── hpa.yaml                    # Autoscaling 2–10 replicas
│   ├── network-policy.yaml         # Ingress from LB only; egress to grpc:50051 + DNS
│   └── secret.yaml                 # Secret template — replace placeholders before applying
└── passport-grpc/
    ├── deployment.yaml             # C++ scanner pods
    ├── service.yaml                # ClusterIP on 50051 (internal only)
    ├── hpa.yaml                    # Autoscaling 2–8 replicas
    ├── network-policy.yaml         # Ingress from passport-api only; egress to SSL Labs + DNS
    └── secret.yaml                 # Secret template — replace placeholders before applying
```

---

## Network security model

```
Internet
    │  HTTPS 443
    ▼
[ LoadBalancer Service ]  ← only public entry point
    │  port 3000
    ▼
[ passport-api pods ]  ──── NetworkPolicy: ingress from LB only
    │                                       egress to passport-grpc:50051 only
    │  gRPC 50051 (ClusterIP, internal DNS)
    ▼
[ passport-grpc pods ]  ─── NetworkPolicy: ingress from passport-api only
    │                                       egress to SSL Labs:443 + DNS only
    │  HTTPS 443
    ▼
[ SSL Labs API ]
```

**Rules enforced by NetworkPolicy:**

| Pod | Inbound allowed | Outbound allowed |
|---|---|---|
| `passport-api` | Port 3000 from LoadBalancer | Port 50051 to `passport-grpc` pods only; port 4317 to OTel collector; DNS |
| `passport-grpc` | Port 50051 from `passport-api` pods only | Port 443 to internet (SSL Labs); port 4317 to OTel collector; DNS |

No pod can be reached on port 50051 from the internet or any other pod.
No `passport-grpc` pod can be reached from any source except `passport-api`.

---

## API protection — defense layers

The API is protected from outside abuse and bad actors through multiple
independent layers:

| Layer | Mechanism |
|---|---|
| **TLS only** | `force_https = true` in `fly.toml`; LoadBalancer terminates TLS on 443 in K8s. No plaintext HTTP reachable from mobile clients. |
| **NetworkPolicy** | Only the LoadBalancer can reach `passport-api` on port 3000. No pod-to-pod or namespace-to-namespace traffic bypasses this. |
| **SSRF mitigation** | Go API validates and allowlists scan targets before any outbound gRPC call. Hostnames are normalized, format-checked and checked against a blocklist at the application layer. |
| **Input validation** | Hostname validation at the mobile, API and gRPC layer. Rejects IPs, URLs, empty strings, oversized inputs. |
| **Concurrency limits** | Bounded worker pools prevent resource exhaustion from simultaneous scan requests. |
| **Rate limiting** | Planned at the Go API layer — reject or queue requests above a per-client threshold. |
| **Non-root container** | UID 1000; `readOnlyRootFilesystem: true`; all Linux capabilities dropped. Container compromise does not give the attacker a root shell. |
| **Secret hygiene** | No secrets in images or manifests. `fly secrets set` for Fly.io; K8s `Secret` objects populated at deploy time from a secret manager. |
| **Resource limits** | CPU and memory limits on every container prevent a noisy-neighbour or OOM situation from cascading. |
| **Rolling deploy** | `maxUnavailable: 0` means zero pods are killed before a replacement is healthy. Mobile clients never hit a pod mid-shutdown. |
| **Readiness probe** | Pod only receives traffic after `/readyz` returns 200. A bad deploy never routes traffic. |
| **Private scanner** | `passport-grpc` has no public IP, no LoadBalancer, `ClusterIP` only. 50051 is unreachable from the internet by design. |
| **HPA** | Autoscaling prevents the API from becoming unresponsive under traffic spikes — a natural mitigant against accidental or intentional request floods. |

---

## Secrets — never commit real values

The `secret.yaml` files contain **base64-encoded placeholder values**.
Replace them at deploy time. Never print real secrets in CI logs.

```bash
# Encode a value
echo -n 'your-secret-value' | base64

# Apply secrets
kubectl apply -f k8s/base/namespace.yaml
kubectl apply -f k8s/passport-api/secret.yaml -n passport
kubectl apply -f k8s/passport-grpc/secret.yaml -n passport
```

For production, replace the `Secret` manifest approach with:
- **Sealed Secrets** (Bitnami) — encrypted secrets safe to commit to git
- **External Secrets Operator** — syncs from AWS Secrets Manager, GCP Secret Manager or Vault
- **Vault Agent Injector** — injects secrets as files at pod startup

---

## Deploy order

```bash
# 1. Namespace first
kubectl apply -f k8s/base/namespace.yaml

# 2. Secrets (replace placeholders first)
kubectl apply -f k8s/passport-api/secret.yaml
kubectl apply -f k8s/passport-grpc/secret.yaml

# 3. Network policies
kubectl apply -f k8s/passport-api/network-policy.yaml
kubectl apply -f k8s/passport-grpc/network-policy.yaml

# 4. Services (ClusterIP for grpc before deployment so DNS resolves)
kubectl apply -f k8s/passport-grpc/service.yaml
kubectl apply -f k8s/passport-api/service.yaml

# 5. Deployments
kubectl apply -f k8s/passport-grpc/deployment.yaml
kubectl apply -f k8s/passport-api/deployment.yaml

# 6. HPAs last (target Deployments must exist first)
kubectl apply -f k8s/passport-grpc/hpa.yaml
kubectl apply -f k8s/passport-api/hpa.yaml
```

---

## Notes

- `metrics-server` must be installed on the cluster for HPA to function.
- gRPC readiness probe (`grpc:` type) requires Kubernetes 1.24+.
- `topologySpreadConstraints` spreads pods across nodes; requires at least 2 schedulable nodes.
- Replace `ghcr.io/brilliantminds-dev/passport-api:latest` and `passport-grpc:latest`
  with pinned digest tags in production — never use `:latest` in production.

Copyright © 2026 Brilliant Mind Software.
