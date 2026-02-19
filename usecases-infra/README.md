# Infrastructure Partagée - Architecture Granulaire

> Organisation avec 7 namespaces infrastructure séparés pour isolation maximale, RBAC granulaire, GitOps ArgoCD, et séparation en projets GitLab distincts.

## 📐 Organisation des Namespaces

### Architecture Granulaire (7 namespaces)

```
jnr-infra-operators      → Opérateurs (ArangoDB, Flink, Strimzi, CNPG)
jnr-infra-databases      → Base de données ArangoDB (8 nodes, partagée)
jnr-infra-airflow        → Airflow Scheduler/Webserver/Triggerer
jnr-infra-ingress        → Traefik Ingress Controller + Cert-Manager
jnr-infra-observability  → Prometheus, Grafana, Loki, Jaeger
jnr-infra-dashboard      → IHM Build-SI (Interface de visualisation)
jnr-infra-system         → ArgoCD (GitOps - Déploiement automatisé)
```

## 🎯 Avantages de l'Architecture Granulaire

### 1. **RBAC Granulaire**
Différentes équipes peuvent gérer différents namespaces:
- **Platform Team** → operators, ingress, system
- **DBA Team** → databases
- **Data Engineering Team** → orchestration
- **SRE Team** → observability

### 2. **Isolation des Pannes**
Un problème dans un composant n'affecte pas les autres:
- Crash de Traefik → N'affecte pas Prometheus
- Bug dans un Operator → N'affecte pas la base de données
- Problème de monitoring → N'affecte pas l'ingress

### 3. **[DRAFT]ResourceQuotas Précis**
Quotas séparés pour chaque responsabilité:
```yaml
operators:      CPU 4/8,  RAM 8Gi/16Gi
databases:      CPU 12/24, RAM 24Gi/48Gi
orchestration:  CPU 8/16,  RAM 16Gi/32Gi
ingress:        CPU 4/8,   RAM 8Gi/16Gi
observability:  CPU 8/16,  RAM 16Gi/32Gi
system:         CPU 2/4,   RAM 4Gi/8Gi
```

### 4. **GitOps avec ArgoCD**
Déploiement automatisé depuis GitLab:
```
jnr-infra-system (ArgoCD)
  ↓
GitLab Projects:
  - infrastructure/operators
  - infrastructure/databases
  - infrastructure/orchestration
  - infrastructure/ingress
  - infrastructure/observe
  - infrastructure/dashboard
infrastructure/observability
infrastructure/system
```

### 5. **NetworkPolicies Claires**
Flux de communication explicites entre namespaces:
```
jnr-infra-ingress → Usecases API
Usecases → jnr-infra-databases
Usecases → jnr-infra-airflow
jnr-infra-observability → Tous (metrics)
```

## 📁 Structure des Dossiers

```
usecases-infra/
├── 00-namespaces/              # Namespaces + ResourceQuotas
│   ├── namespaces.yaml         # 6 namespaces infrastructure
│   └── resource-quotas.yaml    # Quotas + LimitRanges
│
├── 01-operators/               # Opérateurs Kubernetes
│   ├── arangodb/               # ArangoDB Operator
│   ├── flink/                  # Flink Operator
│   └── README.md
│
├── 02-databases/               # Bases de données
│   ├── arangodb/               # ArangoDB Cluster
│   └── README.md
│
├── 03-orchestration/           # Orchestration Airflow
│   ├── values.yaml             # Helm values Airflow
│   └── README.md
│
├── 04-ingress/                 # Ingress Controller
│   ├── traefik/                # Traefik config
│   └── README.md
│
├── 05-observability/           # Observability Stack
│   ├── prometheus/             # Prometheus + Grafana
│   ├── fluentd/                # Fluentd
│   └── README.md
│
└── 06-system/                  # System Services
    ├── cronjobs/               # CronJobs maintenance
    ├── configmaps/             # ConfigMaps partagées
    ├── secrets/                # Secrets partagés
    └── README.md
```

## 🚀 Déploiement

### 1. Déployer les Namespaces

```bash
kubectl apply -f 00-namespaces/
```

### 2. Déployer les Opérateurs

```bash
kubectl apply -f 01-operators/arangodb/
kubectl apply -f 01-operators/flink/
```

### 3. Déployer les Databases

```bash
kubectl apply -f 02-databases/arangodb/
```

### 4. Déployer Orchestration

```bash
helm upgrade --install airflow apache-airflow/airflow \
  --namespace jnr-infra-airflow \
  --values 03-orchestration/values.yaml
```

### 5. Déployer Ingress

```bash
kubectl apply -f 04-ingress/traefik/
```

### 6. Déployer Observability

```bash
kubectl apply -f 05-observability/prometheus/
kubectl apply -f 05-observability/fluentd/
```

### 7. Déployer System

```bash
kubectl apply -f 06-system/cronjobs/
kubectl apply -f 06-system/configmaps/
```

## 🔐 Sécurité & NetworkPolicies

### Flux Autorisés

```
┌──────────────────────────────────────────────────────────┐
│ jnr-infra-ingress                                        │
│   ↓                                                      │
│ Usecases API (jnr-{usecase}-api)                       │
│   ↓                                                      │
│ jnr-infra-databases (ArangoDB)                          │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│ jnr-infra-airflow (Airflow Scheduler)             │
│   ↓                                                      │
│ Usecases Workers (jnr-{usecase}-workers)               │
│   ↓                                                      │
│ jnr-infra-databases (ArangoDB)                          │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│ jnr-infra-observability (Prometheus/Fluentd)            │
│   ↓                                                      │
│ TOUS les namespaces (metrics/logs)                      │
└──────────────────────────────────────────────────────────┘
```

### Flux Bloqués

❌ **Inter-infrastructure direct** (sauf explicitement autorisé)
❌ **Usecases → Operators** (pas d'accès direct)
❌ **Usecases → Ingress** (seulement inverse)
❌ **Inter-usecases** (isolation complète)

## 📊 Monitoring

### Métriques par Namespace

```promql
# Métriques infrastructure
{project="jumeau-numerique", layer="infrastructure", component="databases"}
{project="jumeau-numerique", layer="infrastructure", component="ingress"}
{project="jumeau-numerique", layer="infrastructure", component="observability"}
```

### Dashboards Grafana

- **Infrastructure Overview** - Vue globale des 6 namespaces infra
- **Operators Health** - État des opérateurs
- **Database Performance** - Métriques ArangoDB
- **Orchestration Metrics** - Airflow performance
- **Ingress Traffic** - Traefik routing et latency
- **Observability Self-Monitoring** - Prometheus/Fluentd health

## 🛠️ Commandes Utiles

```bash
# Lister tous les namespaces infrastructure
kubectl get ns -l layer=infrastructure

# Vérifier les quotas infrastructure
kubectl get resourcequota --all-namespaces | grep jnr-infra

# Logs de chaque composant
kubectl logs -n jnr-infra-operators -l app=arangodb-operator
kubectl logs -n jnr-infra-databases -l app.kubernetes.io/name=arangodb
kubectl logs -n jnr-infra-airflow -l app=airflow
kubectl logs -n jnr-infra-ingress -l app=traefik
kubectl logs -n jnr-infra-observability -l app=prometheus
kubectl logs -n jnr-infra-system -l app=cronjob

# Vérifier la connectivité entre namespaces
kubectl run test -n jnr-infra-ingress --rm -it --image=curlimages/curl -- \
  curl -v http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529/_api/version
```

## 📚 Documentation Détaillée

Chaque dossier contient un README.md détaillé:

- [01-operators/README.md](01-operators/README.md) - Opérateurs
- [02-databases/README.md](02-databases/README.md) - Bases de données
- [03-orchestration/README.md](03-orchestration/README.md) - Airflow
- [04-ingress/README.md](04-ingress/README.md) - Traefik
- [05-observability/README.md](05-observability/README.md) - Monitoring
- [06-system/README.md](06-system/README.md) - System services

## 🔄 Migration depuis Architecture Consolidée

Si vous aviez l'ancienne architecture avec 3 namespaces (jnr-infra-core, jnr-infra-airflow, jnr-infra-platform):

### Correspondance

```
jnr-infra-core → jnr-infra-operators + jnr-infra-databases
jnr-infra-platform → jnr-infra-ingress + jnr-infra-observability + jnr-infra-system
jnr-infra-airflow → Reste identique
```

### Étapes de Migration

1. Déployer les nouveaux namespaces
2. Migrer les opérateurs vers `jnr-infra-operators`
3. Migrer ArangoDB vers `jnr-infra-databases`
4. Migrer Traefik vers `jnr-infra-ingress`
5. Migrer Prometheus/Fluentd vers `jnr-infra-observability`
6. Migrer CronJobs vers `jnr-infra-system`
7. Mettre à jour les NetworkPolicies
8. Supprimer les anciens namespaces

---

**Version**: 2.0 - Architecture Granulaire
**Date**: 2026-02-11
**Maintenu par**: Équipe Infrastructure Jumeau Numérique
