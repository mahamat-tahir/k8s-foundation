# Opérateurs Kubernetes

Ce dossier contient les opérateurs Kubernetes nécessaires pour l'infrastructure.

## Contenu

### ArangoDB Operator

Déploiement de l'opérateur ArangoDB dans le namespace `jnr-infra-operators`.

**Référence**: [ArangoDB Kubernetes Operator](https://github.com/arangodb/kube-arangodb)

```bash
# Déployer l'opérateur ArangoDB
kubectl apply -f arangodb
/
