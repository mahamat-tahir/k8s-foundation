# Bases de Données

Ce dossier contient les configurations des bases de données partagées.

## Contenu

### ArangoDB Cluster

Cluster ArangoDB partagé par tous les usecases, déployé dans le namespace `jnr-infra-databases`.

**Configuration**:
- 3 Agents (haute disponibilité)
- 3 DB-Servers (stockage distribué)
- 3 Coordinators (point d'entrée)

**Accès**:
```
Service: arangodb-cluster-coordinator.jnr-infra-databases.svc:8529
WebUI: https://arangodb.jumeau-numerique.local (via Traefik)
```

**Déploiement**:
```bash
kubectl apply -f arangodb/
```

## Exposition de l'IHM ArangoDB (Traefik)

L'interface web d'ArangoDB est exposée via Traefik avec HTTPS et authentification.

### Fichiers de configuration

- **`ingress-arangodb-webui.yaml`** : Ingress Traefik pour exposer l'IHM
- **`middleware-auth.yaml`** : Middleware d'authentification basique (optionnel)
- **`network-policy.yaml`** : NetworkPolicy autorisant Traefik → ArangoDB:8529

### Déploiement

```bash
# 1. Adapter le nom du service ArangoDB dans ingress-arangodb-webui.yaml
#    (remplacer 'arango-cluster-ea' par le nom réel de votre service)

# 2. Créer le secret TLS
kubectl create secret tls arangodb-tls-secret \
  --cert=path/to/tls.crt \
  --key=path/to/tls.key \
  -n jnr-infra-databases

# 3. (Optionnel) Générer un mot de passe pour l'authentification basique
htpasswd -nb admin votreMotDePasse
# Mettre à jour le secret dans middleware-auth.yaml

# 4. Déployer l'ingress et les middlewares
kubectl apply -f middleware-auth.yaml        # Optionnel
kubectl apply -f ingress-arangodb-webui.yaml

# 5. Vérifier l'ingress
kubectl get ingress -n jnr-infra-databases
```

### Sécurité WebUI

- ✅ **TLS/HTTPS** : Certificat configuré via secret Kubernetes
- ✅ **Authentification basique** : Middleware Traefik optionnel
- ✅ **NetworkPolicy** : Seul Traefik peut accéder à l'IHM (port 8529)
- ✅ **Headers de sécurité** : XSS protection, HSTS, frame-deny

### Accès

Une fois déployé, accéder à l'IHM via :
```
https://arangodb.jumeau-numerique.local
```

**Note** : Adapter le domaine selon votre configuration DNS.

## Sécurité

- Les credentials sont stockés dans des Secrets Kubernetes
- Accès restreint via NetworkPolicies:
  - Usecases workers → ArangoDB (8529, 18529)
  - Usecases streaming → ArangoDB (8529, 18529)
  - Usecases API → ArangoDB (8529, 18529)

## Backup & Restore

Configurer les sauvegardes régulières dans `arangodb/backup.yaml`.
