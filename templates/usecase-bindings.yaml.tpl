---
# ============================================================================
# RoleBindings pour Usecase: {{USECASE_NAME}}
# ============================================================================

---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: {{USECASE_LOWER}}-airflow-worker-binding
  namespace: jnr-{{USECASE_LOWER}}-workers
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: {{USECASE_LOWER}}-airflow-worker-role
subjects:
  - kind: ServiceAccount
    name: {{USECASE_LOWER}}-airflow-worker-sa
    namespace: jnr-{{USECASE_LOWER}}-workers

---
# RoleBinding pour Workers modifier les jobs Flink (cross-namespace)
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: {{USECASE_LOWER}}-worker-flink-update-binding
  namespace: jnr-{{USECASE_LOWER}}-streaming
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: {{USECASE_LOWER}}-flink-update-role
subjects:
  - kind: ServiceAccount
    name: {{USECASE_LOWER}}-airflow-worker-sa
    namespace: jnr-{{USECASE_LOWER}}-workers

---
# RoleBinding pour Workers modifier les Traefik Middlewares (namespace workers)
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: {{USECASE_LOWER}}-worker-middleware-update-binding-workers
  namespace: jnr-{{USECASE_LOWER}}-workers
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: {{USECASE_LOWER}}-middleware-update-role-workers
subjects:
  - kind: ServiceAccount
    name: {{USECASE_LOWER}}-airflow-worker-sa
    namespace: jnr-{{USECASE_LOWER}}-workers

---
# RoleBinding pour Workers modifier les Traefik Middlewares (cross-namespace streaming)
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: {{USECASE_LOWER}}-worker-middleware-update-binding-streaming
  namespace: jnr-{{USECASE_LOWER}}-streaming
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: {{USECASE_LOWER}}-middleware-update-role-streaming
subjects:
  - kind: ServiceAccount
    name: {{USECASE_LOWER}}-airflow-worker-sa
    namespace: jnr-{{USECASE_LOWER}}-workers

---
# RoleBinding pour Workers modifier les Traefik Middlewares (cross-namespace api)
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: {{USECASE_LOWER}}-worker-middleware-update-binding-api
  namespace: jnr-{{USECASE_LOWER}}-api
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: {{USECASE_LOWER}}-middleware-update-role-api
subjects:
  - kind: ServiceAccount
    name: {{USECASE_LOWER}}-airflow-worker-sa
    namespace: jnr-{{USECASE_LOWER}}-workers

---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: {{USECASE_LOWER}}-flink-jobmanager-binding
  namespace: jnr-{{USECASE_LOWER}}-streaming
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: {{USECASE_LOWER}}-flink-role
subjects:
  - kind: ServiceAccount
    name: {{USECASE_LOWER}}-flink-jobmanager-sa
    namespace: jnr-{{USECASE_LOWER}}-streaming

---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: {{USECASE_LOWER}}-flink-taskmanager-binding
  namespace: jnr-{{USECASE_LOWER}}-streaming
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: {{USECASE_LOWER}}-flink-role
subjects:
  - kind: ServiceAccount
    name: {{USECASE_LOWER}}-flink-taskmanager-sa
    namespace: jnr-{{USECASE_LOWER}}-streaming

---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: {{USECASE_LOWER}}-fastapi-binding
  namespace: jnr-{{USECASE_LOWER}}-api
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: {{USECASE_LOWER}}-fastapi-role
subjects:
  - kind: ServiceAccount
    name: {{USECASE_LOWER}}-fastapi-sa
    namespace: jnr-{{USECASE_LOWER}}-api
