---
# ============================================================================
# ServiceAccounts pour Usecase: {{USECASE_NAME}}
# ============================================================================

---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: {{USECASE_LOWER}}-airflow-worker-sa
  namespace: jnr-{{USECASE_LOWER}}-workers
  labels:
    app: airflow-worker
    usecase: {{USECASE_LOWER}}
automountServiceAccountToken: true

---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: {{USECASE_LOWER}}-flink-jobmanager-sa
  namespace: jnr-{{USECASE_LOWER}}-streaming
  labels:
    app: flink
    component: jobmanager
    usecase: {{USECASE_LOWER}}
automountServiceAccountToken: true

---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: {{USECASE_LOWER}}-flink-taskmanager-sa
  namespace: jnr-{{USECASE_LOWER}}-streaming
  labels:
    app: flink
    component: taskmanager
    usecase: {{USECASE_LOWER}}
automountServiceAccountToken: true

---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: {{USECASE_LOWER}}-fastapi-sa
  namespace: jnr-{{USECASE_LOWER}}-api
  labels:
    app: fastapi
    usecase: {{USECASE_LOWER}}
automountServiceAccountToken: true
