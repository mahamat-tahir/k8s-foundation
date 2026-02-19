---
# ============================================================================
# NetworkPolicies pour Usecase {{USECASE_NAME}} - API Namespace
# ============================================================================

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: jnr-{{USECASE_LOWER}}-api
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  - Egress

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-fastapi-dns
  namespace: jnr-{{USECASE_LOWER}}-api
spec:
  podSelector:
    matchLabels:
      app: fastapi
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
  name: allow-from-ingress
  namespace: jnr-{{USECASE_LOWER}}-api
spec:
  podSelector:
    matchLabels:
      app: fastapi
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
      port: 8000

---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-to-arangodb
  namespace: jnr-{{USECASE_LOWER}}-api
spec:
  podSelector:
    matchLabels:
      app: fastapi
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
  name: allow-from-observability
  namespace: jnr-{{USECASE_LOWER}}-api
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
      port: 8080  # FastAPI metrics endpoint
