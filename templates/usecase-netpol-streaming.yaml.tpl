---
# ============================================================================
# NetworkPolicies pour Usecase {{USECASE_NAME}} - Streaming Namespace
# ============================================================================

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  - Egress

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-flink-dns
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  podSelector:
    matchLabels:
      app: flink
  policyTypes:
  - Egress
  egress:
  - to:
    - namespaceSelector:
        matchLabels:
          name: kube-system
    ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-flink-internal
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  podSelector:
    matchLabels:
      app: flink
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: flink
    ports:
    - protocol: TCP
      port: 6123  # Flink RPC
    - protocol: TCP
      port: 6124  # Flink Blob Server
    - protocol: TCP
      port: 8081  # Flink REST API
  egress:
  - to:
    - podSelector:
        matchLabels:
          app: flink
    ports:
    - protocol: TCP
      port: 6123
    - protocol: TCP
      port: 6124
    - protocol: TCP
      port: 8081

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-workers
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  podSelector:
    matchLabels:
      app: flink
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          name: jnr-{{USECASE_LOWER}}-workers
    ports:
    - protocol: TCP
      port: 8081  # Flink REST API
    - protocol: TCP
      port: 6123  # Flink RPC

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-ingress
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  podSelector:
    matchLabels:
      app: flink
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          name: jnr-infra-ingress
      podSelector:
        matchLabels:
          app: traefik
    ports:
    - protocol: TCP
      port: 8081  # Flink Web UI

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-to-arangodb
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  podSelector:
    matchLabels:
      app: flink
  policyTypes:
  - Egress
  egress:
  - to:
    - namespaceSelector:
        matchLabels:
          name: jnr-infra-databases
      podSelector:
        matchLabels:
          app.kubernetes.io/name: arangodb
    ports:
    - protocol: TCP
      port: 8529
    - protocol: TCP
      port: 18529

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-to-azure-external
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  podSelector:
    matchLabels:
      app: flink
  policyTypes:
  - Egress
  egress:
  - ports:
    - protocol: TCP
      port: 443  # HTTPS vers Azure EventHub, StorageAccount

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-observability
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          name: jnr-infra-observability
      podSelector:
        matchLabels:
          app: prometheus
    ports:
    - protocol: TCP
      port: 9249  # Flink metrics
