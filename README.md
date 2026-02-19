# Architecture Multi-Usecase Kubernetes - Jumeau Numérique 🚀

> **Version 2.0** - Architecture sécurisée et isolée par **usecase** pour le déploiement du Jumeau Numérique avec onboarding automatisé, NetworkPolicies, RBAC granulaire et isolation complète entre usecases.

[![Kubernetes](https://img.shields.io/badge/Kubernetes-1.27%2B-blue)](https://kubernetes.io/)
[![Architecture](https://img.shields.io/badge/Architecture-Multi--Usecase-green)]()
[![Usecases](https://img.shields.io/badge/Usecases-NCM%20%7C%20TRANS%20%7C%20IP-orange)]()
[![Onboarding](https://img.shields.io/badge/Onboarding-Automated-brightgreen)]()

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Nouvelle Architecture](#-nouvelle-architecture-v20)
- [Usecases Déployés](#-usecases-déployés)
- [Quick Start](#-quick-start)
- [Onboarding d'un Nouveau Usecase](#-onboarding-dun-nouveau-usecase)
- [Structure des Fichiers](#-structure-des-fichiers)
- [Documentation](#-documentation)
- [Migration depuis v1.0](#-migration-depuis-v10)

---

## 🎯 Vue d'ensemble

### Architecture V2.0 - Multi-Usecase Granulaire

**Architecture organisée par USECASE** avec infrastructure granulaire
```
Infrastructure Partagée (6 namespaces)
    ↓
usecase/NCM (3 namespaces) → Workers, Streaming, API
usecase/TRANS (3 namespaces) → Workers, Streaming, API
usecase/IP (3 namespaces) → Workers, Streaming, API
```

### Avantages de la V2.0

✅ **Isolation forte** - Usecases complètement isolés (réseau, RBAC, quotas)
✅ **Scalabilité** - Ajout de nouveaux usecases sans impact
✅ **Autonomie** - Chaque équipe usecase gère ses namespaces
✅ **Onboarding < 5min** - Script automatisé complet
✅ **Observabilité** - Métriques/logs par usecase
✅ **Zero Trust** - Aucune communication inter-usecase par défaut
✅ **Infra partagée optimisée** - ArangoDB, Airflow Scheduler partagés

---

## 🏗️ Nouvelle Architecture (V2.0)

### Organisation des Namespaces

#### Infrastructure Partagée (6 namespaces)

```yaml
jnr-infra-operators:
  - ArangoDB Operator
  - Flink Operator

jnr-infra-databases:
  - ArangoDB Database Cluster (partagée par tous les usecases)

jnr-infra-airflow:
  - Airflow Scheduler
  - Airflow Webserver
  - Airflow Triggerer
  - DAGs repository (tous usecases)

jnr-infra-ingress:
  - Traefik Ingress Controller (LoadBalancer)
  - Nginx Error Handler

jnr-infra-observability:
  - Prometheus, Grafana
  - Fluentd
  - StatsD Exporter
  - Pushgateway

jnr-infra-system:
  - ConfigMaps partagées
  - Secrets cross-namespace
  - CronJobs maintenance
```

#### Par Usecase (3 namespaces × N usecases)

**Pattern**: `jnr-{USECASE}-{COMPONENT}`

```yaml
jnr-ncm-workers:     # Airflow Workers pour NCM
jnr-ncm-streaming:   # Flink Jobs pour NCM
jnr-ncm-api:         # FastAPI pour NCM

jnr-trans-workers:   # Airflow Workers pour TRANS
jnr-trans-streaming: # Flink Jobs pour TRANS
jnr-trans-api:       # FastAPI pour TRANS

jnr-ip-workers:      # Airflow Workers pour IP
jnr-ip-streaming:    # Flink Jobs pour IP
jnr-ip-api:          # FastAPI pour IP
```

**Total actuel**: 6 namespaces infra + 9 namespaces usecases = **15 namespaces**

### Diagramme d'Architecture

```
┌──────────────────────────────────────────────────────────────────────┐
│                         CLUSTER KUBERNETES                            │
│                                                                        │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │  jnr-infra-ingress (Point d'entrée)                           │ │
│  │  • Traefik Ingress ──┬── ncm.api.jumeau-numerique.com        │ │
│  │  • Nginx             ├── trans.api.jumeau-numerique.com      │ │
│  │                      └── ip.api.jumeau-numerique.com         │ │
│  └──────────────────────┬─────────────────────────────────────────┘ │
│                         │                                             │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │  jnr-infra-observability (Monitoring)                          │ │
│  │  • Prometheus, Grafana, Fluentd, StatsD                       │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                        │
│  ┌──────────────────────┐  ┌────────────────────────────────────┐  │
│  │  jnr-infra-operators │  │  jnr-infra-databases               │  │
│  │  • ArangoDB Operator │  │  • ArangoDB Cluster (partagée)    │  │
│  │  • Flink Operator    │  │                                    │  │
│  └──────────────────────┘  └────────────────────────────────────┘  │
│                                                                        │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │  jnr-infra-airflow                                       │ │
│  │  • Airflow Scheduler, Webserver, Triggerer                    │ │
│  │  • DAGs: /dags/ncm/, /dags/trans/, /dags/ip/                 │ │
│  └──────────────┬──────────────────────────────────────────────────┘ │
│                 │                                                      │
│    ┌────────────┼────────────┬────────────────┐                      │
│    │            │            │                │                       │
│ ┌──▼──────┐ ┌──▼──────┐ ┌───▼─────┐ ┌────────▼──────┐              │
│ │ USECASE │ │ USECASE │ │ USECASE │ │  New Usecase  │              │
│ │   NCM   │ │  TRANS  │ │   IP    │ │  (onboard.sh) │              │
│ ├─────────┤ ├─────────┤ ├─────────┤ └───────────────┘              │
│ │workers  │ │workers  │ │workers  │                                 │
│ │streaming│ │streaming│ │streaming│                                 │
│ │api      │ │api      │ │api      │                                 │
│ └────┬────┘ └────┬────┘ └────┬────┘                                 │
│      │           │           │                                        │
│      └───────────┴───────────┴─────► jnr-infra-databases (ArangoDB) │
│                                                                        │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │  jnr-infra-system (Maintenance)                                │ │
│  │  • CronJobs, ConfigMaps, Secrets                              │ │
│  └────────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────────┘
```

---

## 🎯 Usecases Déployés

| Usecase | Description | Namespaces | Quotas CPU | Quotas RAM | Status |
|---------|-------------|-----------|------------|------------|--------|
| **NCM** | Network Configuration Management | 3 | 7 cores | 14 Gi | ✅ Active |
| **TRANS** | Transport & Logistics | 3 | 12 cores | 24 Gi | ✅ Active |
| **IP** | IP Address Management | 3 | 7 cores | 14 Gi | ✅ Active |

### Endpoints par Usecase

```bash
# NCM
https://ncm.api.jumeau-numerique.com         # FastAPI
https://ncm.flink.jumeau-numerique.com       # Flink Web UI

# TRANS
https://trans.api.jumeau-numerique.com       # FastAPI
https://trans.flink.jumeau-numerique.com     # Flink Web UI

# IP
https://ip.api.jumeau-numerique.com          # FastAPI
https://ip.flink.jumeau-numerique.com        # Flink Web UI
```

---

## 🚀 Quick Start

### Prérequis

- Kubernetes 1.27+
- kubectl configuré
- Helm 3.x
- Accès au cluster (kaas-rec-sph ou kaas-prod-sph)

### 1. Déployer l'Infrastructure Partagée

```bash
# Déployer les namespaces et quotas
kubectl apply -f usecases-infra/00-namespaces/

# Déployer les opérateurs
kubectl apply -f usecases-infra/01-operators/arangodb/
kubectl apply -f usecases-infra/01-operators/flink/

# Déployer ArangoDB Cluster
kubectl apply -f usecases-infra/02-databases/arangodb/

# Déployer Airflow (Scheduler + Webserver)
helm upgrade --install airflow apache-airflow/airflow \
  --namespace jnr-infra-airflow \
  --values usecases-infra/03-orchestration/values.yaml

# Déployer Traefik Ingress
kubectl apply -f usecases-infra/04-ingress/traefik/

# Déployer Observability
kubectl apply -f usecases-infra/05-observability/prometheus/
kubectl apply -f usecases-infra/05-observability/fluentd/

# Déployer System (CronJobs, ConfigMaps)
kubectl apply -f usecases-infra/06-system/
```

### 2. Déployer un Usecase (ex: NCM)

```bash
# Appliquer les manifests NCM
kubectl apply -f usecases/ncm/00-namespaces/
kubectl apply -f usecases/ncm/01-rbac/
kubectl apply -f usecases/ncm/02-network-policies/

# Vérifier
kubectl get all -n jnr-ncm-workers
kubectl get all -n jnr-ncm-streaming
kubectl get all -n jnr-ncm-api
```

### 3. Tester la Connectivité

```bash
# Test API → ArangoDB
kubectl run test -n jnr-ncm-api --rm -it --image=curlimages/curl -- \
  curl -v http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529/_api/version

# Test Flink → ArangoDB
kubectl run test -n jnr-ncm-streaming --rm -it --image=curlimages/curl -- \
  curl -v http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529/_api/version
```

---

## ⚡ Onboarding d'un Nouveau Usecase

### Script Automatisé

```bash
# Onboarding complet avec déploiement
./scripts/onboard-usecase.sh --name MYUSECASE

# Générer les manifests uniquement (sans déployer)
./scripts/onboard-usecase.sh --name MYUSECASE --skip-deploy

# Avec quotas personnalisés
./scripts/onboard-usecase.sh --name MYUSECASE \
  --workers-cpu 4 --workers-mem 8Gi \
  --streaming-cpu 8 --streaming-mem 16Gi \
  --api-cpu 2 --api-mem 4Gi

# Dry-run (affiche les commandes sans exécuter)
./scripts/onboard-usecase.sh --name MYUSECASE --dry-run
```

### Ce qui est Créé Automatiquement

✅ **3 Namespaces** (`jnr-myusecase-workers`, `-streaming`, `-api`)
✅ **4 ServiceAccounts** (worker, jobmanager, taskmanager, fastapi)
✅ **3 Roles** (permissions dans chaque namespace)
✅ **4 RoleBindings** (liaisons SA → Roles)
✅ **9 NetworkPolicies** (default-deny + whitelists)
✅ **6 ResourceQuotas/LimitRanges** (CPU, RAM, Pods)
✅ **README.md** complet avec documentation usecase
✅ **Templates de déploiement** (Airflow Worker, Flink, FastAPI)

**Durée**: < 5 minutes ⚡

### Structure Générée

```
usecases/myusecase/
├── 00-namespaces/
│   ├── namespaces.yaml            # 3 namespaces
│   └── resource-quotas.yaml       # Quotas + LimitRanges
├── 01-rbac/
│   ├── service-accounts.yaml      # 4 ServiceAccounts
│   ├── roles.yaml                 # 3 Roles
│   └── bindings.yaml              # 4 RoleBindings
├── 02-network-policies/
│   ├── myusecase-workers-netpol.yaml
│   ├── myusecase-streaming-netpol.yaml
│   └── myusecase-api-netpol.yaml
├── 03-deployments/
│   ├── airflow-worker.yaml (à compléter)
│   ├── flink-job.yaml (à compléter)
│   └── fastapi.yaml (à compléter)
└── README.md                      # Documentation complète
```

---

## 📁 Structure des Fichiers

```
multi-namespace-architecture/
├── README.md                          # Ce fichier
├── USECASE_ARCHITECTURE.md           # Documentation architecture détaillée
├── README.v1.md                      # Ancienne architecture (référence)
│
├── usecases-infra/                   # Infrastructure partagée
│   ├── 00-namespaces/
│   │   ├── namespaces.yaml          # 6 namespaces infra
│   │   └── resource-quotas.yaml
│   ├── 01-operators/                 # ArangoDB & Flink Operators
│   ├── 02-databases/                 # ArangoDB Cluster
│   ├── 03-orchestration/             # Airflow Helm values
│   ├── 04-ingress/                   # Traefik, Nginx
│   ├── 05-observability/             # Prometheus, Fluentd
│   └── 06-system/                    # CronJobs, ConfigMaps
│
├── usecases/                         # Usecases déployés
│   ├── ncm/                         # Usecase NCM
│   │   ├── 00-namespaces/
│   │   ├── 01-rbac/
│   │   ├── 02-network-policies/
│   │   ├── 03-deployments/
│   │   └── README.md
│   ├── trans/                       # Usecase TRANS
│   │   └── ...
│   └── ip/                          # Usecase IP
│       └── ...
│
├── templates/                        # Templates pour onboarding
│   ├── usecase-namespaces.yaml.tpl
│   ├── usecase-quotas.yaml.tpl
│   ├── usecase-service-accounts.yaml.tpl
│   ├── usecase-roles.yaml.tpl
│   ├── usecase-bindings.yaml.tpl
│   ├── usecase-netpol-workers.yaml.tpl
│   ├── usecase-netpol-streaming.yaml.tpl
│   ├── usecase-netpol-api.yaml.tpl
│   ├── deployment-airflow-worker.yaml.tpl
│   ├── deployment-flink-job.yaml.tpl
│   └── deployment-fastapi.yaml.tpl
│
└── scripts/
    ├── onboard-usecase.sh           # Script d'onboarding automatisé
    └── README.md                    # Documentation des scripts
```

---

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [USECASE_ARCHITECTURE.md](USECASE_ARCHITECTURE.md) | Architecture détaillée multi-usecase |
| [usecases/ncm/README.md](usecases/ncm/README.md) | Documentation usecase NCM |
| [usecases/ncm/README.md](usecases/ncm/README.md) | Documentation usecase NCM |
| [usecases/trans/README.md](usecases/trans/README.md) | Documentation usecase TRANS |
| [usecases/ip/README.md](usecases/ip/README.md) | Documentation usecase IP |
| [scripts/README.md](scripts/README.md) | Documentation des scripts |

### Guides Pratiques

- **[Onboarding d'un usecase](./USECASE_ARCHITECTURE.md#-processus-donboarding-dun-nouveau-usecase)** - Processus complet
- **[NetworkPolicies par usecase](./USECASE_ARCHITECTURE.md#-networkpolicies-par-usecase)** - Modèle de sécurité
- **[RBAC par usecase](./USECASE_ARCHITECTURE.md#-modèle-rbac-par-usecase)** - Gestion des permissions
- **[Monitoring par usecase](./USECASE_ARCHITECTURE.md#-monitoring--observability)** - Métriques et logs

---

## 🔄 Migration depuis v1.0

### Différences Clés

| Aspect | V1.0 (Ancienne) | V2.0 (Actuelle) |
|--------|----------------|----------------|
| **Organisation** | Par type de composant | Par usecase |
| **Namespaces** | 8 namespaces fixes | 6 infra + 3×N usecases |
| **Isolation** | Partielle (même namespace apps) | Complète (3 NS par usecase) |
| **Airflow Workers** | Pool unique | Pool dédié par usecase (queues) |
| **Flink Jobs** | Namespace partagé | Namespace dédié par usecase |
| **FastAPI** | Namespace partagé | Namespace dédié par usecase |
| **NetworkPolicies** | Inter-composants | Inter-usecases bloqué |
| **Onboarding** | Manuel (plusieurs heures) | Automatisé (< 5min) |
| **Scalabilité** | Limitée | Horizontale infinie |

### Guide de Migration

```bash
# 1. Déployer la nouvelle infrastructure partagée
kubectl apply -f usecases-infra/

# 2. Pour chaque usecase existant, créer sa structure
./scripts/onboard-usecase.sh --name NCM
./scripts/onboard-usecase.sh --name TRANS
./scripts/onboard-usecase.sh --name IP

# 3. Migrer les DAGs Airflow
# - Organiser par dossier: dags/ncm/, dags/trans/, dags/ip/
# - Ajouter queue='ncm' dans default_args de chaque DAG

# 4. Migrer les Flink Jobs
# - Déployer dans jnr-{usecase}-streaming
# - Mettre à jour les ConfigMaps avec endpoints ArangoDB

# 5. Migrer les FastAPI
# - Déployer dans jnr-{usecase}-api
# - Créer les Ingress avec domaines dédiés

# 6. Tests de connectivité par usecase

# 7. Ancienne infrastructure peut être supprimée après validation
```

---

## 🔐 Modèle de Sécurité

### Zero Trust par Défaut

- ❌ **Inter-usecase** : Aucune communication entre usecases (NCM ↔ TRANS bloqué)
- ✅ **Usecase → Infra** : Accès whitelisté à ArangoDB, Airflow Scheduler
- ✅ **Ingress → API** : Traefik peut router vers les APIs
- ✅ **Observability → All** : Prometheus/Fluentd peuvent scraper tous les namespaces

### NetworkPolicies par Namespace

Chaque namespace usecase applique **default-deny-all** puis whitelist:

```yaml
Workers:
  - Airflow Scheduler (jnr-infra-airflow) → Workers (8793)
  - Workers → ArangoDB (jnr-infra-databases:8529, 18529)
  - Workers → Flink Streaming (8081, 6123)

Streaming:
  - Workers → Flink (8081, 6123)
  - Traefik (jnr-infra-ingress) → Flink Web UI (8081)
  - Flink → ArangoDB (jnr-infra-databases:8529, 18529)
  - Flink internal (6123, 6124, 8081)

API:
  - Traefik (jnr-infra-ingress) → FastAPI (8000)
  - FastAPI → ArangoDB (jnr-infra-databases:8529, 18529)
```

---

## 📊 Monitoring & Observabilité

### Métriques par Usecase

Prometheus collecte avec labels:
```promql
sum(rate(http_requests_total{usecase="ncm"}[5m])) by (component)
```

### Logs Centralisés

Fluentd tag les logs par usecase:
```
jumeau.usecase.ncm.api
jumeau.usecase.ncm.workers
jumeau.usecase.ncm.streaming
```

### Dashboards Grafana

- **Overview** : Vue globale de tous les usecases
- **Per-Usecase** : Dashboard dédié par usecase (NCM, TRANS, IP)
- **Infrastructure** : ArangoDB, Airflow Scheduler, Traefik

---

## 🛠️ Commandes Utiles

```bash
# Lister tous les namespaces par usecase
kubectl get ns -l project=jumeau-numerique --show-labels

# Vérifier les quotas d'un usecase
kubectl get resourcequota -n jnr-ncm-workers
kubectl get resourcequota -n jnr-ncm-streaming
kubectl get resourcequota -n jnr-ncm-api

# Voir tous les ServiceAccounts d'un usecase
kubectl get sa -l usecase=ncm --all-namespaces

# Lister toutes les NetworkPolicies
kubectl get networkpolicy --all-namespaces | grep jnr-

# Logs d'un composant usecase
kubectl logs -n jnr-ncm-api deployment/ncm-fastapi -f

# Exec dans un pod usecase
kubectl exec -n jnr-ncm-api -it <pod-name> -- /bin/bash

# Port-forward vers Flink Web UI
kubectl port-forward -n jnr-ncm-streaming svc/ncm-flink-ui 8081:8081

# Scaler les workers d'un usecase
kubectl scale deployment ncm-airflow-worker -n jnr-ncm-workers --replicas=5
```

---

## 🧪 Tests & Validation

```bash
# Tester la connectivité pour un usecase
kubectl run test -n jnr-ncm-api --rm -it --image=nicolaka/netshoot -- /bin/bash

# Depuis le pod test:
nc -zv arangodb-cluster-coordinator.jnr-infra-databases.svc 8529
nc -zv ncm-flink-ui.jnr-ncm-streaming.svc 8081

# Valider un usecase complet
kubectl get all -n jnr-ncm-workers
kubectl get all -n jnr-ncm-streaming
kubectl get all -n jnr-ncm-api
```

---

## 🎯 Prochaines Étapes

1. ✅ Générer un nouveau usecase: `./scripts/onboard-usecase.sh --name MYUSECASE`
2. ✅ Compléter les templates de déploiement dans `usecases/myusecase/03-deployments/`
3. ✅ Créer les DAGs Airflow dans `/dags/myusecase/`
4. ✅ Déployer les Flink Jobs
5. ✅ Déployer les FastAPI
6. ✅ Configurer les Ingress pour exposition externe
7. ✅ Monitorer via Grafana

---

## 📞 Support & Contribution

- **Équipe Infra** : infra@jumeau-numerique.com
- **Documentation** : [Confluence - Architecture v2.0](https://wiki.internal)
- **Issues** : [GitLab Issues](https://gitlab.com/jumeau-numerique/infrastructure/-/issues)

---

**Version**: 2.0
**Date**: 2026-02-11
**Maintenu par**: Équipe Infrastructure Jumeau Numérique
**Licence**: Propriétaire - Orange
