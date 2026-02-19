# Observability Stack

Ce dossier contient la stack d'observabilité (monitoring, logging, tracing).

## Contenu

### Prometheus

**Namespace**: `jnr-infra-observability`

Collecte des métriques de tous les namespaces avec labels:
```promql
{project="jumeau-numerique", usecase="ncm", component="api"}
```

**Scrape Targets**:
- Infrastructure: operators, databases, ingress
- Orchestration: airflow scheduler, webserver
- Usecases: workers, streaming (Flink), API (FastAPI)

**Déploiement**:
```bash
kubectl apply -f prometheus/
```

### Fluentd

**Namespace**: `jnr-infra-observability`

Collecte centralisée des logs avec tagging:
```
jumeau.infra.operators
jumeau.infra.databases
jumeau.usecase.ncm.api
jumeau.usecase.ncm.workers
jumeau.usecase.ncm.streaming
```

**Outputs**:
- Elasticsearch
- S3 (archivage long-terme)
- Stdout (debug)

**Déploiement**:
```bash
kubectl apply -f fluentd/
```

### Grafana

**Namespace**: `jnr-infra-observability`

Dashboards:
- Infrastructure Overview
- Per-Usecase Dashboards (NCM, TRANS, IP)
- Airflow Monitoring
- ArangoDB Monitoring
- Flink Jobs Monitoring

**Accès**:
```
URL: https://grafana.jumeau-numerique.com
```

### StatsD Exporter

**Namespace**: `jnr-infra-observability`

Pont entre StatsD (Airflow) et Prometheus.

## NetworkPolicies

L'observability peut scraper TOUS les namespaces (ingress autorisé).
