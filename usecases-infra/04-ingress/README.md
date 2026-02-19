# Ingress Controller

Ce dossier contient la configuration de l'Ingress Controller.

## Contenu

### Traefik

Traefik déployé comme LoadBalancer dans le namespace `jnr-infra-ingress`.

**Configuration**:
- Mode LoadBalancer (exposition externe)
- TLS/SSL termination
- Routing vers les APIs des usecases
- Middleware (rate limiting, auth, etc.)

**Routes exposées**:
```
ncm.api.jumeau-numerique.com   → jnr-ncm-api/ncm-fastapi:8000
trans.api.jumeau-numerique.com → jnr-trans-api/trans-fastapi:8000
ip.api.jumeau-numerique.com    → jnr-ip-api/ip-fastapi:8000
airflow.jumeau-numerique.com   → jnr-infra-airflow/airflow-webserver:8080
```

**Déploiement**:
```bash
# Via Helm
helm repo add traefik https://traefik.github.io/charts
helm upgrade --install traefik traefik/traefik \
  --namespace jnr-infra-ingress \
  --values traefik/values.yaml

# Ou via manifests
kubectl apply -f traefik/
```

## NetworkPolicies

Traefik peut accéder à:
- Tous les namespaces `jnr-*-api` (port 8000)
- `jnr-infra-airflow` (port 8080 - Airflow)
- Tous les namespaces `jnr-*-streaming` (port 8081 - Flink UI)
