# Scripts d'Automatisation

Scripts pour l'architecture multi-usecase granulaire.

---

## 📜 Script Principal

### `onboard-usecase.sh`

**Objectif:** Onboarding automatisé d'un nouveau usecase avec génération complète des manifests

**Usage:**
```bash
# Onboarding complet avec déploiement
./onboard-usecase.sh --name <USECASE>

# Génération des manifests uniquement (sans déployer)
./onboard-usecase.sh --name <USECASE> --skip-deploy

# Avec quotas personnalisés
./onboard-usecase.sh --name <USECASE> \
  --workers-cpu 4 --workers-mem 8Gi \
  --streaming-cpu 8 --streaming-mem 16Gi \
  --api-cpu 2 --api-mem 4Gi

# Dry-run (affiche les commandes sans les exécuter)
./onboard-usecase.sh --name <USECASE> --dry-run

# Aide complète
./onboard-usecase.sh --help
```

**Ce qui est généré automatiquement:**

1. ✅ **3 Namespaces** : `jnr-{usecase}-{workers|streaming|api}`
2. ✅ **4 ServiceAccounts** : worker-sa, jobmanager-sa, taskmanager-sa, fastapi-sa
3. ✅ **3 Roles** : worker-role, flink-role, fastapi-role
4. ✅ **4 RoleBindings** : Liaisons SA → Roles
5. ✅ **9 NetworkPolicies** : Default-deny + whitelists configurées
6. ✅ **6 ResourceQuotas/LimitRanges** : Par namespace avec CPU/RAM configurables
7. ✅ **README.md** : Documentation complète du usecase
8. ✅ **Templates de déploiement** : Airflow Worker, Flink Job, FastAPI

**Structure générée:**

```
usecases/{USECASE}/
├── 00-namespaces/
│   ├── namespaces.yaml            # 3 namespaces
│   └── resource-quotas.yaml       # Quotas configurables
├── 01-rbac/
│   ├── service-accounts.yaml      # 4 ServiceAccounts
│   ├── roles.yaml                 # 3 Roles
│   └── bindings.yaml              # 4 RoleBindings
├── 02-network-policies/
│   ├── {usecase}-workers-netpol.yaml    # 6 NetworkPolicies
│   ├── {usecase}-streaming-netpol.yaml  # 6 NetworkPolicies
│   └── {usecase}-api-netpol.yaml        # 4 NetworkPolicies
├── 03-deployments/
│   ├── airflow-worker.yaml.example      # Template Worker
│   ├── flink-job.yaml.example           # Template Flink
│   └── fastapi.yaml.example             # Template API
└── README.md                              # Documentation
```

**Options disponibles:**

| Option | Description | Défaut |
|--------|-------------|--------|
| `--name` | Nom du usecase (OBLIGATOIRE) | - |
| `--skip-deploy` | Génère sans déployer | false |
| `--dry-run` | Affiche les commandes | false |
| `--workers-cpu` | CPU requests workers | 2 |
| `--workers-cpu-limit` | CPU limits workers | 4 |
| `--workers-mem` | RAM requests workers | 4Gi |
| `--workers-mem-limit` | RAM limits workers | 8Gi |
| `--streaming-cpu` | CPU requests streaming | 4 |
| `--streaming-cpu-limit` | CPU limits streaming | 8 |
| `--streaming-mem` | RAM requests streaming | 8Gi |
| `--streaming-mem-limit` | RAM limits streaming | 16Gi |
| `--api-cpu` | CPU requests API | 1 |
| `--api-cpu-limit` | CPU limits API | 2 |
| `--api-mem` | RAM requests API | 2Gi |
| `--api-mem-limit` | RAM limits API | 4Gi |

**Durée d'exécution:** < 5 minutes

**Exemples:**

```bash
# Exemple 1: Onboarding usecase NCM (quotas par défaut)
./onboard-usecase.sh --name NCM

# Exemple 2: Génération manifests TRANS (sans déployer)
./onboard-usecase.sh --name TRANS --skip-deploy

# Exemple 3: Usecase IP avec quotas custom
./onboard-usecase.sh --name IP \
  --workers-cpu 3 --workers-mem 6Gi \
  --streaming-cpu 6 --streaming-mem 12Gi

# Exemple 4: Dry-run pour voir les commandes
./onboard-usecase.sh --name TEST --dry-run
```

**Validation post-génération:**

```bash
# Vérifier les namespaces créés
kubectl get ns -l usecase={usecase}

# Vérifier les quotas
kubectl get resourcequota -n jnr-{usecase}-workers
kubectl get resourcequota -n jnr-{usecase}-streaming
kubectl get resourcequota -n jnr-{usecase}-api

# Vérifier les ServiceAccounts et RBAC
kubectl get sa -n jnr-{usecase}-workers
kubectl get roles -n jnr-{usecase}-streaming
kubectl get rolebindings -n jnr-{usecase}-api

# Vérifier les NetworkPolicies
kubectl get networkpolicy --all-namespaces | grep {usecase}

# Tester la connectivité (après déploiement infrastructure)
kubectl run test -n jnr-{usecase}-api --rm -it --image=curlimages/curl -- \
  curl -v http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529/_api/version
```

**Prochaines étapes après onboarding:**

1. ✅ Consulter le README généré : `cat usecases/{usecase}/README.md`
2. 📝 Compléter les templates de déploiement dans `usecases/{usecase}/03-deployments/`
3. 🔧 Configurer les DAGs Airflow avec `queue='{usecase}'`
4. 🚀 Déployer les applications:
   ```bash
   kubectl apply -f usecases/{usecase}/03-deployments/
   ```
5. 🌐 Créer les Ingress pour exposition externe
6. 📊 Configurer les dashboards Grafana pour le usecase

---

## 🛠️ Commandes Utiles

### Gestion des Usecases

```bash
# Lister tous les usecases déployés
ls -d usecases/*/

# Compter les manifests d'un usecase
find usecases/{usecase}/ -name "*.yaml" | wc -l

# Appliquer tous les manifests d'un usecase
kubectl apply -f usecases/{usecase}/00-namespaces/
kubectl apply -f usecases/{usecase}/01-rbac/
kubectl apply -f usecases/{usecase}/02-network-policies/
kubectl apply -f usecases/{usecase}/03-deployments/

# Supprimer un usecase complet
kubectl delete -f usecases/{usecase}/02-network-policies/
kubectl delete -f usecases/{usecase}/01-rbac/
kubectl delete -f usecases/{usecase}/00-namespaces/
rm -rf usecases/{usecase}/
```

### Debugging

```bash
# Logs du script d'onboarding (si erreur)
./onboard-usecase.sh --name TEST --dry-run

# Vérifier les variables substituées dans les templates
grep "{{" templates/*.tpl

# Tester la génération sans déploiement
./onboard-usecase.sh --name TESTDEBUG --skip-deploy
cat usecases/testdebug/00-namespaces/namespaces.yaml
```

---

## 📚 Documentation Associée

- [README.md](../README.md) - Architecture complète
- [USECASE_ARCHITECTURE.md](../USECASE_ARCHITECTURE.md) - Documentation architecture multi-usecase
- [usecases-infra/README.md](../usecases-infra/README.md) - Infrastructure granulaire
- [templates/](../templates/) - Templates utilisés par le script

---

**Maintenu par:** Équipe Infrastructure Jumeau Numérique  
**Dernière mise à jour:** 2026-02-12
