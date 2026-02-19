# Orchestration - Airflow

Ce dossier contient la configuration Helm pour Apache Airflow partagé.

## Contenu

### Airflow Scheduler & Webserver

Déploiment centralisé d'Airflow dans le namespace `jnr-infra-airflow`.

**Composants**:
- Airflow Scheduler (1 replica)
- Airflow Webserver (2 replicas)
- Airflow Triggerer (1 replica)
- PostgreSQL (metadata database)

**Architecture Multi-Usecase**:
- Chaque usecase a ses propres Workers dans son namespace dédié
- Les Workers se connectent au Scheduler via des queues spécifiques:
  - `queue=ncm` → jnr-ncm-workers
  - `queue=trans` → jnr-trans-workers
  - `queue=ip` → jnr-ip-workers

**Déploiement**:
```bash
helm repo add apache-airflow https://airflow.apache.org
helm upgrade --install airflow apache-airflow/airflow \
  --namespace jnr-infra-airflow \
  --values values.yaml \
  --create-namespace
```

**Accès Webserver**:
```
Service: airflow-webserver.jnr-infra-airflow.svc:8080
URL: https://airflow.jumeau-numerique.com
```

## Organisation des DAGs

```
dags/
├── ncm/          # DAGs pour usecase NCM
├── trans/        # DAGs pour usecase TRANS
└── ip/           # DAGs pour usecase IP
```

Chaque DAG spécifie sa queue dans `default_args`:
```python
default_args = {
    'queue': 'ncm'  # Route vers les workers NCM
}
```
