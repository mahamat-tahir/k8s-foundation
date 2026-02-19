---
# ============================================================================
# NetworkPolicies pour Usecase {{USECASE_NAME}} - Workers Namespace
# ============================================================================

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: jnr-{{USECASE_LOWER}}-workers
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  - Egress

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-airflow-worker-dns
  namespace: jnr-{{USECASE_LOWER}}-workers
spec:
  podSelector:
    matchLabels:
      app: airflow-worker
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
  name: allow-from-airflow-scheduler
  namespace: jnr-{{USECASE_LOWER}}-workers
spec:
  podSelector:
    matchLabels:
      app: airflow-worker
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          name: jnr-infra-airflow
      podSelector:
        matchLabels:
          component: scheduler
    ports:
    - protocol: TCP
      port: 8793  # Airflow worker port

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-to-arangodb
  namespace: jnr-{{USECASE_LOWER}}-workers
spec:
  podSelector:
    matchLabels:
      app: airflow-worker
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
  name: allow-to-flink-streaming
  namespace: jnr-{{USECASE_LOWER}}-workers
spec:
  podSelector:
    matchLabels:
      app: airflow-worker
  policyTypes:
  - Egress
  egress:
  - to:
    - namespaceSelector:
        matchLabels:
          name: jnr-{{USECASE_LOWER}}-streaming
    ports:
    - protocol: TCP
      port: 8081  # Flink REST API
    - protocol: TCP
      port: 6123  # Flink RPC

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-to-azure-external
  namespace: jnr-{{USECASE_LOWER}}-workers
spec:
  podSelector:
    matchLabels:
      app: airflow-worker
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
  namespace: jnr-{{USECASE_LOWER}}-workers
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
      port: 9102  # StatsD exporter
    - protocol: TCP
      port: 8080  # Airflow worker metrics
