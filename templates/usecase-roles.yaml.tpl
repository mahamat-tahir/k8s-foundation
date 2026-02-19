---
# ============================================================================
# Roles pour Usecase: {{USECASE_NAME}}
# ============================================================================

---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: {{USECASE_LOWER}}-airflow-worker-role
  namespace: jnr-{{USECASE_LOWER}}-workers
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log"]
    verbs: ["get", "list", "watch"]
  - apiGroups: [""]
    resources: ["configmaps"]
    verbs: ["get", "list", "watch"]
  - apiGroups: [""]
    resources: ["secrets"]
    verbs: ["get", "list"]
  - apiGroups: [""]
    resources: ["events"]
    verbs: ["create", "patch"]

---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: {{USECASE_LOWER}}-flink-role
  namespace: jnr-{{USECASE_LOWER}}-streaming
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log"]
    verbs: ["get", "list", "watch", "create", "delete"]
  - apiGroups: [""]
    resources: ["configmaps"]
    verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]
  - apiGroups: [""]
    resources: ["services"]
    verbs: ["get", "list", "watch", "create", "delete"]
  - apiGroups: ["apps"]
    resources: ["deployments", "replicasets"]
    verbs: ["get", "list", "watch"]
  - apiGroups: [""]
    resources: ["persistentvolumeclaims"]
    verbs: ["get", "list", "watch"]

---
# Role pour Workers modifier les jobs Flink (update/patch uniquement)
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: {{USECASE_LOWER}}-flink-update-role
  namespace: jnr-{{USECASE_LOWER}}-streaming
rules:
  - apiGroups: ["flink.apache.org"]
    resources: ["flinkdeployments", "flinkdeployments/status"]
    verbs: ["get", "list", "watch", "update", "patch"]
  - apiGroups: [""]
    resources: ["pods", "pods/log"]
    verbs: ["get", "list", "watch"]
  - apiGroups: [""]
    resources: ["services"]
    verbs: ["get", "list", "watch"]

---
# Role pour Workers modifier les Traefik Middlewares (update/patch uniquement)
# Namespace: workers
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: {{USECASE_LOWER}}-middleware-update-role-workers
  namespace: jnr-{{USECASE_LOWER}}-workers
rules:
  - apiGroups: ["traefik.containo.us", "traefik.io"]
    resources: ["middlewares"]
    verbs: ["get", "list", "watch", "update", "patch"]

---
# Role pour Workers modifier les Traefik Middlewares (update/patch uniquement)
# Namespace: streaming
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: {{USECASE_LOWER}}-middleware-update-role-streaming
  namespace: jnr-{{USECASE_LOWER}}-streaming
rules:
  - apiGroups: ["traefik.containo.us", "traefik.io"]
    resources: ["middlewares"]
    verbs: ["get", "list", "watch", "update", "patch"]

---
# Role pour Workers modifier les Traefik Middlewares (update/patch uniquement)
# Namespace: api
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: {{USECASE_LOWER}}-middleware-update-role-api
  namespace: jnr-{{USECASE_LOWER}}-api
rules:
  - apiGroups: ["traefik.containo.us", "traefik.io"]
    resources: ["middlewares"]
    verbs: ["get", "list", "watch", "update", "patch"]

---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: {{USECASE_LOWER}}-fastapi-role
  namespace: jnr-{{USECASE_LOWER}}-api
rules:
  - apiGroups: [""]
    resources: ["configmaps"]
    verbs: ["get", "list", "watch"]
  - apiGroups: [""]
    resources: ["secrets"]
    verbs: ["get", "list"]
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list"]
