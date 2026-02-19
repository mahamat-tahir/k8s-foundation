# Usecase: TRANS

**Date de création**: 2026-02-11

## 📋 Namespaces

- `jnr-trans-workers` - Airflow Workers
- `jnr-trans-streaming` - Flink Jobs
- `jnr-trans-api` - FastAPI

## 🚀 Déploiement

```bash
# Déployer tous les composants
kubectl apply -f 00-namespaces/
kubectl apply -f 01-rbac/
kubectl apply -f 02-network-policies/

# Vérifier le déploiement
kubectl get namespaces -l usecase=trans
kubectl get all -n jnr-trans-workers
kubectl get all -n jnr-trans-streaming
kubectl get all -n jnr-trans-api
```

## 🔐 RBAC

### ServiceAccounts
- `trans-airflow-worker-sa` (jnr-trans-workers)
- `trans-flink-jobmanager-sa` (jnr-trans-streaming)
- `trans-flink-taskmanager-sa` (jnr-trans-streaming)
- `trans-fastapi-sa` (jnr-trans-api)

### Roles
- `trans-airflow-worker-role`
- `trans-flink-role`
- `trans-fastapi-role`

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
- CPU: Request 3 / Limit 6
- Memory: Request 6Gi / Limit 6Gi
- Pods: Max 20

### Streaming
- CPU: Request 6 / Limit 12
- Memory: Request 12Gi / Limit 12Gi
- Pods: Max 15

### API
- CPU: Request 1 / Limit 2
- Memory: Request 2Gi / Limit 4Gi
- Pods: Max 10

## 🔍 Tests de Connectivité

```bash
# Test Workers → ArangoDB
kubectl exec -n jnr-trans-workers <worker-pod> -- \
  nc -zv arangodb-cluster-coordinator.jnr-infra-databases.svc 8529

# Test Flink → ArangoDB
kubectl exec -n jnr-trans-streaming <flink-pod> -- \
  nc -zv arangodb-cluster-coordinator.jnr-infra-databases.svc 8529

# Test API → ArangoDB
kubectl exec -n jnr-trans-api <api-pod> -- \
  curl -v http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529/_api/version
```

## 📝 Configuration

### ConfigMap exemple

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: trans-config
  namespace: jnr-trans-api
data:
  USECASE: "TRANS"
  ARANGO_ENDPOINT: "http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529"
  AIRFLOW_ENDPOINT: "http://airflow-webserver.jnr-infra-airflow.svc:8080"
  LOG_LEVEL: "INFO"
```

### Airflow Queue

Dans vos DAGs, spécifiez la queue:
```python
default_args = {
    'queue': 'trans'  # Route vers jnr-trans-workers
}
```

## 🔗 Liens Utiles

- [Architecture Multi-Usecase](../USECASE_ARCHITECTURE.md)
- [Script d'onboarding](../scripts/onboard-usecase.sh)
- [Documentation Traefik Ingress](https://doc.traefik.io/traefik/)

---

**Maintenu par**: Équipe Data TRANS
