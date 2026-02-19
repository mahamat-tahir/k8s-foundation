#!/bin/bash
# ============================================================================
# Script d'onboarding automatisé pour nouveau usecase
# ============================================================================
# Usage: ./onboard-usecase.sh --name <USECASE> [OPTIONS]
#
# Options:
#   --name <name>           Nom du usecase (requis, ex: NCM, TRANS, IP)
#   --skip-deploy           Génère les manifests sans les appliquer
#   --workers-cpu <value>   CPU request pour workers (default: 2)
#   --workers-mem <value>   Memory request pour workers (default: 4Gi)
#   --streaming-cpu <value> CPU request pour streaming (default: 4)
#   --streaming-mem <value> Memory request pour streaming (default: 8Gi)
#   --api-cpu <value>       CPU request pour API (default: 1)
#   --api-mem <value>       Memory request pour API (default: 2Gi)
#   --dry-run               Mode dry-run (affiche les commandes sans exécuter)
#   --help                  Affiche cette aide
#
# Exemples:
#   ./onboard-usecase.sh --name NCM
#   ./onboard-usecase.sh --name TRANS --skip-deploy
#   ./onboard-usecase.sh --name IP --workers-cpu 4 --workers-mem 8Gi
# ============================================================================

set -euo pipefail

# Couleurs pour output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Variables par défaut
USECASE_NAME=""
SKIP_DEPLOY=false
DRY_RUN=false
WORKERS_CPU_REQUEST="2"
WORKERS_MEM_REQUEST="4Gi"
WORKERS_CPU_LIMIT="4"
WORKERS_MEM_LIMIT="8Gi"
WORKERS_MAX_PODS="20"
STREAMING_CPU_REQUEST="4"
STREAMING_MEM_REQUEST="8Gi"
STREAMING_CPU_LIMIT="8"
STREAMING_MEM_LIMIT="16Gi"
STREAMING_MAX_PODS="15"
API_CPU_REQUEST="1"
API_MEM_REQUEST="2Gi"
API_CPU_LIMIT="2"
API_MEM_LIMIT="4Gi"
API_MAX_PODS="10"

# Chemins
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
TEMPLATES_DIR="$ROOT_DIR/templates"
USECASES_DIR="$ROOT_DIR/usecases"
GENERATION_DATE=$(date +"%Y-%m-%d")

# ============================================================================
# Fonctions utilitaires
# ============================================================================

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

show_help() {
    head -n 25 "$0" | tail -n 23
    exit 0
}

validate_usecase_name() {
    if [[ ! "$1" =~ ^[A-Z][A-Z0-9_-]*$ ]]; then
        log_error "Le nom du usecase doit commencer par une majuscule et contenir uniquement [A-Z0-9_-]"
        exit 1
    fi
}

check_prerequisites() {
    log_info "Vérification des prérequis..."

    if ! command -v kubectl &> /dev/null; then
        log_error "kubectl n'est pas installé"
        exit 1
    fi

    # Skip cluster check en mode skip-deploy
    if [ "$SKIP_DEPLOY" = false ] && [ "$DRY_RUN" = false ]; then
        if ! kubectl cluster-info &> /dev/null; then
            log_error "Impossible de se connecter au cluster Kubernetes"
            exit 1
        fi
    fi

    if [ ! -d "$TEMPLATES_DIR" ]; then
        log_error "Répertoire templates introuvable: $TEMPLATES_DIR"
        exit 1
    fi

    log_success "Prérequis validés"
}

# ============================================================================
# Parsing des arguments
# ============================================================================

parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --name)
                USECASE_NAME="$2"
                shift 2
                ;;
            --skip-deploy)
                SKIP_DEPLOY=true
                shift
                ;;
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --workers-cpu)
                WORKERS_CPU_REQUEST="$2"
                WORKERS_CPU_LIMIT="$((2 * $2))"
                shift 2
                ;;
            --workers-mem)
                WORKERS_MEM_REQUEST="$2"
                WORKERS_MEM_LIMIT="$2" # TODO: calculer 2x
                shift 2
                ;;
            --streaming-cpu)
                STREAMING_CPU_REQUEST="$2"
                STREAMING_CPU_LIMIT="$((2 * $2))"
                shift 2
                ;;
            --streaming-mem)
                STREAMING_MEM_REQUEST="$2"
                STREAMING_MEM_LIMIT="$2"
                shift 2
                ;;
            --api-cpu)
                API_CPU_REQUEST="$2"
                API_CPU_LIMIT="$((2 * $2))"
                shift 2
                ;;
            --api-mem)
                API_MEM_REQUEST="$2"
                API_MEM_LIMIT="$2"
                shift 2
                ;;
            --help)
                show_help
                ;;
            *)
                log_error "Option inconnue: $1"
                show_help
                ;;
        esac
    done

    if [ -z "$USECASE_NAME" ]; then
        log_error "Le nom du usecase est requis (--name)"
        show_help
    fi

    validate_usecase_name "$USECASE_NAME"
}

# ============================================================================
# Génération des manifests
# ============================================================================

generate_manifests() {
    local usecase_lower=$(echo "$USECASE_NAME" | tr '[:upper:]' '[:lower:]')
    local usecase_dir="$USECASES_DIR/$usecase_lower"

    log_info "Génération des manifests pour usecase: $USECASE_NAME"

    # Créer la structure de répertoires
    mkdir -p "$usecase_dir"/{00-namespaces,01-rbac,02-network-policies}

    # Générer les namespaces
    log_info "Génération des namespaces..."
    sed -e "s/{{USECASE_NAME}}/$USECASE_NAME/g" \
        -e "s/{{USECASE_LOWER}}/$usecase_lower/g" \
        -e "s/{{GENERATION_DATE}}/$GENERATION_DATE/g" \
        "$TEMPLATES_DIR/usecase-namespaces.yaml.tpl" \
        > "$usecase_dir/00-namespaces/namespaces.yaml"

    # Générer les quotas
    log_info "Génération des ResourceQuotas..."
    sed -e "s/{{USECASE_NAME}}/$USECASE_NAME/g" \
        -e "s/{{USECASE_LOWER}}/$usecase_lower/g" \
        -e "s/{{WORKERS_CPU_REQUEST}}/$WORKERS_CPU_REQUEST/g" \
        -e "s/{{WORKERS_MEM_REQUEST}}/$WORKERS_MEM_REQUEST/g" \
        -e "s/{{WORKERS_CPU_LIMIT}}/$WORKERS_CPU_LIMIT/g" \
        -e "s/{{WORKERS_MEM_LIMIT}}/$WORKERS_MEM_LIMIT/g" \
        -e "s/{{WORKERS_MAX_PODS}}/$WORKERS_MAX_PODS/g" \
        -e "s/{{STREAMING_CPU_REQUEST}}/$STREAMING_CPU_REQUEST/g" \
        -e "s/{{STREAMING_MEM_REQUEST}}/$STREAMING_MEM_REQUEST/g" \
        -e "s/{{STREAMING_CPU_LIMIT}}/$STREAMING_CPU_LIMIT/g" \
        -e "s/{{STREAMING_MEM_LIMIT}}/$STREAMING_MEM_LIMIT/g" \
        -e "s/{{STREAMING_MAX_PODS}}/$STREAMING_MAX_PODS/g" \
        -e "s/{{API_CPU_REQUEST}}/$API_CPU_REQUEST/g" \
        -e "s/{{API_MEM_REQUEST}}/$API_MEM_REQUEST/g" \
        -e "s/{{API_CPU_LIMIT}}/$API_CPU_LIMIT/g" \
        -e "s/{{API_MEM_LIMIT}}/$API_MEM_LIMIT/g" \
        -e "s/{{API_MAX_PODS}}/$API_MAX_PODS/g" \
        "$TEMPLATES_DIR/usecase-quotas.yaml.tpl" \
        > "$usecase_dir/00-namespaces/resource-quotas.yaml"

    # Générer les ServiceAccounts
    log_info "Génération des ServiceAccounts..."
    sed -e "s/{{USECASE_NAME}}/$USECASE_NAME/g" \
        -e "s/{{USECASE_LOWER}}/$usecase_lower/g" \
        "$TEMPLATES_DIR/usecase-service-accounts.yaml.tpl" \
        > "$usecase_dir/01-rbac/service-accounts.yaml"

    # Générer les Roles
    log_info "Génération des Roles..."
    sed -e "s/{{USECASE_NAME}}/$USECASE_NAME/g" \
        -e "s/{{USECASE_LOWER}}/$usecase_lower/g" \
        "$TEMPLATES_DIR/usecase-roles.yaml.tpl" \
        > "$usecase_dir/01-rbac/roles.yaml"

    # Générer les RoleBindings
    log_info "Génération des RoleBindings..."
    sed -e "s/{{USECASE_NAME}}/$USECASE_NAME/g" \
        -e "s/{{USECASE_LOWER}}/$usecase_lower/g" \
        "$TEMPLATES_DIR/usecase-bindings.yaml.tpl" \
        > "$usecase_dir/01-rbac/bindings.yaml"

    # Générer les NetworkPolicies
    log_info "Génération des NetworkPolicies..."
    for component in workers streaming api; do
        sed -e "s/{{USECASE_NAME}}/$USECASE_NAME/g" \
            -e "s/{{USECASE_LOWER}}/$usecase_lower/g" \
            "$TEMPLATES_DIR/usecase-netpol-${component}.yaml.tpl" \
            > "$usecase_dir/02-network-policies/${usecase_lower}-${component}-netpol.yaml"
    done

    # Générer le README
    generate_readme "$usecase_dir" "$usecase_lower"

    log_success "Manifests générés dans: $usecase_dir"
}

generate_readme() {
    local usecase_dir="$1"
    local usecase_lower="$2"

    cat > "$usecase_dir/README.md" <<EOF
# Usecase: ${USECASE_NAME}

**Date de création**: ${GENERATION_DATE}

## 📋 Namespaces

- \`jnr-${usecase_lower}-workers\` - Airflow Workers
- \`jnr-${usecase_lower}-streaming\` - Flink Jobs
- \`jnr-${usecase_lower}-api\` - FastAPI

## 🚀 Déploiement

\`\`\`bash
# Déployer tous les composants
kubectl apply -f 00-namespaces/
kubectl apply -f 01-rbac/
kubectl apply -f 02-network-policies/

# Vérifier le déploiement
kubectl get namespaces -l usecase=${usecase_lower}
kubectl get all -n jnr-${usecase_lower}-workers
kubectl get all -n jnr-${usecase_lower}-streaming
kubectl get all -n jnr-${usecase_lower}-api
\`\`\`

## 🔐 RBAC

### ServiceAccounts
- \`${usecase_lower}-airflow-worker-sa\` (jnr-${usecase_lower}-workers)
- \`${usecase_lower}-flink-jobmanager-sa\` (jnr-${usecase_lower}-streaming)
- \`${usecase_lower}-flink-taskmanager-sa\` (jnr-${usecase_lower}-streaming)
- \`${usecase_lower}-fastapi-sa\` (jnr-${usecase_lower}-api)

### Roles
- \`${usecase_lower}-airflow-worker-role\`
- \`${usecase_lower}-flink-role\`
- \`${usecase_lower}-fastapi-role\`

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
- CPU: Request ${WORKERS_CPU_REQUEST} / Limit ${WORKERS_CPU_LIMIT}
- Memory: Request ${WORKERS_MEM_REQUEST} / Limit ${WORKERS_MEM_LIMIT}
- Pods: Max ${WORKERS_MAX_PODS}

### Streaming
- CPU: Request ${STREAMING_CPU_REQUEST} / Limit ${STREAMING_CPU_LIMIT}
- Memory: Request ${STREAMING_MEM_REQUEST} / Limit ${STREAMING_MEM_LIMIT}
- Pods: Max ${STREAMING_MAX_PODS}

### API
- CPU: Request ${API_CPU_REQUEST} / Limit ${API_CPU_LIMIT}
- Memory: Request ${API_MEM_REQUEST} / Limit ${API_MEM_LIMIT}
- Pods: Max ${API_MAX_PODS}

## 🔍 Tests de Connectivité

\`\`\`bash
# Test Workers → ArangoDB
kubectl exec -n jnr-${usecase_lower}-workers <worker-pod> -- \\
  nc -zv arangodb-cluster-coordinator.jnr-infra-databases.svc 8529

# Test Flink → ArangoDB
kubectl exec -n jnr-${usecase_lower}-streaming <flink-pod> -- \\
  nc -zv arangodb-cluster-coordinator.jnr-infra-databases.svc 8529

# Test API → ArangoDB
kubectl exec -n jnr-${usecase_lower}-api <api-pod> -- \\
  curl -v http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529/_api/version
\`\`\`

## 📝 Configuration

### ConfigMap exemple

\`\`\`yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: ${usecase_lower}-config
  namespace: jnr-${usecase_lower}-api
data:
  USECASE: "${USECASE_NAME}"
  ARANGO_ENDPOINT: "http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529"
  AIRFLOW_ENDPOINT: "http://airflow-webserver.jnr-infra-airflow.svc:8080"
  LOG_LEVEL: "INFO"
\`\`\`

### Airflow Queue

Dans vos DAGs, spécifiez la queue:
\`\`\`python
default_args = {
    'queue': '${usecase_lower}'  # Route vers jnr-${usecase_lower}-workers
}
\`\`\`

## 🔗 Liens Utiles

- [Architecture Multi-Usecase](../USECASE_ARCHITECTURE.md)
- [Script d'onboarding](../scripts/onboard-usecase.sh)
- [Documentation Traefik Ingress](https://doc.traefik.io/traefik/)

---

**Maintenu par**: Équipe Data ${USECASE_NAME}
EOF
}

# ============================================================================
# Déploiement des manifests
# ============================================================================

deploy_manifests() {
    local usecase_lower=$(echo "$USECASE_NAME" | tr '[:upper:]' '[:lower:]')
    local usecase_dir="$USECASES_DIR/$usecase_lower"

    if [ "$SKIP_DEPLOY" = true ]; then
        log_warning "Mode --skip-deploy activé, les manifests ne seront pas appliqués"
        return 0
    fi

    if [ "$DRY_RUN" = true ]; then
        log_warning "Mode --dry-run activé, affichage des commandes uniquement"
        DRY_RUN_FLAG="--dry-run=client"
    else
        DRY_RUN_FLAG=""
    fi

    log_info "Déploiement des manifests..."

    # Déployer les namespaces
    log_info "Création des namespaces..."
    kubectl apply -f "$usecase_dir/00-namespaces/namespaces.yaml" $DRY_RUN_FLAG

    # Attendre que les namespaces soient créés
    if [ "$DRY_RUN" = false ]; then
        sleep 2
    fi

    # Déployer les ResourceQuotas
    log_info "Application des ResourceQuotas..."
    kubectl apply -f "$usecase_dir/00-namespaces/resource-quotas.yaml" $DRY_RUN_FLAG

    # Déployer le RBAC
    log_info "Création des ServiceAccounts..."
    kubectl apply -f "$usecase_dir/01-rbac/service-accounts.yaml" $DRY_RUN_FLAG

    log_info "Création des Roles..."
    kubectl apply -f "$usecase_dir/01-rbac/roles.yaml" $DRY_RUN_FLAG

    log_info "Création des RoleBindings..."
    kubectl apply -f "$usecase_dir/01-rbac/bindings.yaml" $DRY_RUN_FLAG

    # Déployer les NetworkPolicies
    log_info "Application des NetworkPolicies..."
    kubectl apply -f "$usecase_dir/02-network-policies/" $DRY_RUN_FLAG

    log_success "Déploiement terminé"
}

# ============================================================================
# Validation du déploiement
# ============================================================================

validate_deployment() {
    if [ "$SKIP_DEPLOY" = true ] || [ "$DRY_RUN" = true ]; then
        return 0
    fi

    local usecase_lower=$(echo "$USECASE_NAME" | tr '[:upper:]' '[:lower:]')

    log_info "Validation du déploiement..."

    # Vérifier les namespaces
    log_info "Vérification des namespaces..."
    for ns in "jnr-${usecase_lower}-workers" "jnr-${usecase_lower}-streaming" "jnr-${usecase_lower}-api"; do
        if kubectl get namespace "$ns" &> /dev/null; then
            log_success "Namespace $ns créé"
        else
            log_error "Namespace $ns non trouvé"
            return 1
        fi
    done

    # Vérifier les ServiceAccounts
    log_info "Vérification des ServiceAccounts..."
    local sa_count=$(kubectl get sa -l usecase="$usecase_lower" --all-namespaces --no-headers 2>/dev/null | wc -l)
    log_success "$sa_count ServiceAccounts créés"

    # Vérifier les Roles
    log_info "Vérification des Roles..."
    local role_count=$(kubectl get role -l usecase="$usecase_lower" --all-namespaces --no-headers 2>/dev/null | wc -l)
    log_success "$role_count Roles créés"

    # Vérifier les NetworkPolicies
    log_info "Vérification des NetworkPolicies..."
    for ns in "jnr-${usecase_lower}-workers" "jnr-${usecase_lower}-streaming" "jnr-${usecase_lower}-api"; do
        local netpol_count=$(kubectl get networkpolicy -n "$ns" --no-headers 2>/dev/null | wc -l)
        log_success "$netpol_count NetworkPolicies dans $ns"
    done

    log_success "Validation terminée avec succès"
}

# ============================================================================
# Affichage du résumé
# ============================================================================

print_summary() {
    local usecase_lower=$(echo "$USECASE_NAME" | tr '[:upper:]' '[:lower:]')
    local usecase_dir="$USECASES_DIR/$usecase_lower"

    echo ""
    echo "════════════════════════════════════════════════════════════"
    echo -e "${GREEN}✓ Onboarding du usecase $USECASE_NAME terminé${NC}"
    echo "════════════════════════════════════════════════════════════"
    echo ""
    echo "📁 Manifests générés dans:"
    echo "   $usecase_dir"
    echo ""
    echo "🌐 Namespaces créés:"
    echo "   - jnr-${usecase_lower}-workers"
    echo "   - jnr-${usecase_lower}-streaming"
    echo "   - jnr-${usecase_lower}-api"
    echo ""
    echo "📊 Quotas configurés:"
    echo "   Workers:   CPU ${WORKERS_CPU_REQUEST}/${WORKERS_CPU_LIMIT}, RAM ${WORKERS_MEM_REQUEST}/${WORKERS_MEM_LIMIT}"
    echo "   Streaming: CPU ${STREAMING_CPU_REQUEST}/${STREAMING_CPU_LIMIT}, RAM ${STREAMING_MEM_REQUEST}/${STREAMING_MEM_LIMIT}"
    echo "   API:       CPU ${API_CPU_REQUEST}/${API_CPU_LIMIT}, RAM ${API_MEM_REQUEST}/${API_MEM_LIMIT}"
    echo ""
    echo "📝 Commandes utiles:"
    echo "   # Vérifier les ressources"
    echo "   kubectl get all -n jnr-${usecase_lower}-workers"
    echo "   kubectl get all -n jnr-${usecase_lower}-streaming"
    echo "   kubectl get all -n jnr-${usecase_lower}-api"
    echo ""
    echo "   # Tester la connectivité ArangoDB"
    echo "   kubectl run test -n jnr-${usecase_lower}-api --rm -it --image=curlimages/curl -- \\"
    echo "     curl -v http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529/_api/version"
    echo ""
    echo "════════════════════════════════════════════════════════════"
}

# ============================================================================
# Main
# ============================================================================

main() {
    parse_args "$@"

    echo ""
    echo "════════════════════════════════════════════════════════════"
    echo -e "${BLUE}Onboarding Usecase: $USECASE_NAME${NC}"
    echo "════════════════════════════════════════════════════════════"
    echo ""

    check_prerequisites
    generate_manifests
    deploy_manifests
    validate_deployment
    print_summary
}

main "$@"
