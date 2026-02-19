# Usecase: IP

**Date de création**: 2026-02-11

## 📋 Namespaces

- `jnr-ip-workers` - Airflow Workers
- `jnr-ip-streaming` - Flink Jobs
- `jnr-ip-api` - FastAPI

## 🚀 Déploiement

```bash
# Déployer tous les composants
kubectl apply -f 00-namespaces/
kubectl apply -f 01-rbac/
kubectl apply -f 02-network-policies/

# Vérifier le déploiement
kubectl get namespaces -l usecase=ip
kubectl get all -n jnr-ip-workers
kubectl get all -n jnr-ip-streaming
kubectl get all -n jnr-ip-api
```

## 🔐 RBAC

### ServiceAccounts
- `ip-airflow-worker-sa` (jnr-ip-workers)
- `ip-flink-jobmanager-sa` (jnr-ip-streaming)
- `ip-flink-taskmanager-sa` (jnr-ip-streaming)
- `ip-fastapi-sa` (jnr-ip-api)

### Roles
- `ip-airflow-worker-role`
- `ip-flink-role`
- `ip-fastapi-role`

## 🔒 NetworkPolicies

### Flux autorisés

#### Workers
- Airflow Scheduler → Workers (port 8793)
- Workers → ArangoDB (ports 8529, 18529)
- Workers → Flink Streaming (ports 8081, 6123)
- Prometheus → Workers (ports 9102, 8080)

#### Streaming
- Workers → Flink (ports 8081, 6123)
- Traefik → Flink Web UI (port 8081)
- Flink → ArangoDB (ports 8529, 18529)
- Flink internal (ports 6123, 6124, 8081)
- Prometheus → Flink (port 9249)

#### API
- Traefik → FastAPI (port 8000)
- FastAPI → ArangoDB (ports 8529, 18529)
- Prometheus → FastAPI (port 8000)

## 📊 ResourceQuotas

### Workers
- CPU: Request 2 / Limit 4
- Memory: Request 4Gi / Limit 8Gi
- Pods: Max 20

### Streaming
- CPU: Request 4 / Limit 8
- Memory: Request 8Gi / Limit 16Gi
- Pods: Max 15

### API
- CPU: Request 1 / Limit 2
- Memory: Request 2Gi / Limit 4Gi
- Pods: Max 10

## 🔍 Tests de Connectivité

```bash
# Test Workers → ArangoDB
kubectl exec -n jnr-ip-workers <worker-pod> -- \
  nc -zv arangodb-cluster-coordinator.jnr-infra-databases.svc 8529

# Test Flink → ArangoDB
kubectl exec -n jnr-ip-streaming <flink-pod> -- \
  nc -zv arangodb-cluster-coordinator.jnr-infra-databases.svc 8529

# Test API → ArangoDB
kubectl exec -n jnr-ip-api <api-pod> -- \
  curl -v http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529/_api/version
```

## 📝 Configuration

### ConfigMap exemple

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: ip-config
  namespace: jnr-ip-api
data:
  USECASE: "IP"
  ARANGO_ENDPOINT: "http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529"
  AIRFLOW_ENDPOINT: "http://airflow-webserver.jnr-infra-airflow.svc:8080"
  LOG_LEVEL: "INFO"
```

### Airflow Queue

Dans vos DAGs, spécifiez la queue:
```python
default_args = {
    'queue': 'ip'  # Route vers jnr-ip-workers
}
```

## 🔗 Liens Utiles

- [Architecture Multi-Usecase](../USECASE_ARCHITECTURE.md)
- [Script d'onboarding](../scripts/onboard-usecase.sh)
- [Documentation Traefik Ingress](https://doc.traefik.io/traefik/)

---

**Maintenu par**: Équipe Data IP
