---
# ============================================================================
# Namespaces pour Usecase: {{USECASE_NAME}}
# ============================================================================
# Généré automatiquement le {{GENERATION_DATE}}
# ============================================================================

---
apiVersion: v1
kind: Namespace
metadata:
  name: jnr-{{USECASE_LOWER}}-workers
  labels:
    name: jnr-{{USECASE_LOWER}}-workers
    project: jumeau-numerique
    usecase: "{{USECASE_LOWER}}"
    tier: compute
    component: airflow-workers
    managed-by: gitops
    network-policy: enabled
    pod-security.kubernetes.io/enforce: restricted
  annotations:
    description: "Airflow Workers pour usecase {{USECASE_NAME}}"
    team: "data-{{USECASE_LOWER}}"
    cost-center: "jnr-{{USECASE_LOWER}}"
    onboarded: "{{GENERATION_DATE}}"

---
apiVersion: v1
kind: Namespace
metadata:
  name: jnr-{{USECASE_LOWER}}-streaming
  labels:
    name: jnr-{{USECASE_LOWER}}-streaming
    project: jumeau-numerique
    usecase: "{{USECASE_LOWER}}"
    tier: compute
    component: flink-jobs
    managed-by: gitops
    network-policy: enabled
    pod-security.kubernetes.io/enforce: baseline
  annotations:
    description: "Flink Jobs pour usecase {{USECASE_NAME}}"
    team: "data-{{USECASE_LOWER}}"
    cost-center: "jnr-{{USECASE_LOWER}}"
    onboarded: "{{GENERATION_DATE}}"

---
apiVersion: v1
kind: Namespace
metadata:
  name: jnr-{{USECASE_LOWER}}-api
  labels:
    name: jnr-{{USECASE_LOWER}}-api
    project: jumeau-numerique
    usecase: "{{USECASE_LOWER}}"
    tier: application
    component: fastapi
    managed-by: gitops
    network-policy: enabled
    pod-security.kubernetes.io/enforce: restricted
  annotations:
    description: "FastAPI pour usecase {{USECASE_NAME}}"
    team: "data-{{USECASE_LOWER}}"
    cost-center: "jnr-{{USECASE_LOWER}}"
    onboarded: "{{GENERATION_DATE}}"
