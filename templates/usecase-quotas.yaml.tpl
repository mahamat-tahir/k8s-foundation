---
# ============================================================================
# ResourceQuotas pour Usecase: {{USECASE_NAME}}
# ============================================================================

---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: {{USECASE_LOWER}}-workers-quota
  namespace: jnr-{{USECASE_LOWER}}-workers
spec:
  hard:
    requests.cpu: "{{WORKERS_CPU_REQUEST|default:2}}"
    requests.memory: "{{WORKERS_MEM_REQUEST|default:4Gi}}"
    limits.cpu: "{{WORKERS_CPU_LIMIT|default:4}}"
    limits.memory: "{{WORKERS_MEM_LIMIT|default:8Gi}}"
    pods: "{{WORKERS_MAX_PODS|default:20}}"

---
apiVersion: v1
kind: LimitRange
metadata:
  name: {{USECASE_LOWER}}-workers-limits
  namespace: jnr-{{USECASE_LOWER}}-workers
spec:
  limits:
  - max:
      cpu: "2"
      memory: "4Gi"
    min:
      cpu: "100m"
      memory: "128Mi"
    default:
      cpu: "500m"
      memory: "1Gi"
    defaultRequest:
      cpu: "250m"
      memory: "512Mi"
    type: Container

---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: {{USECASE_LOWER}}-streaming-quota
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  hard:
    requests.cpu: "{{STREAMING_CPU_REQUEST|default:4}}"
    requests.memory: "{{STREAMING_MEM_REQUEST|default:8Gi}}"
    limits.cpu: "{{STREAMING_CPU_LIMIT|default:8}}"
    limits.memory: "{{STREAMING_MEM_LIMIT|default:16Gi}}"
    pods: "{{STREAMING_MAX_PODS|default:15}}"

---
apiVersion: v1
kind: LimitRange
metadata:
  name: {{USECASE_LOWER}}-streaming-limits
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  limits:
  - max:
      cpu: "4"
      memory: "8Gi"
    min:
      cpu: "100m"
      memory: "256Mi"
    default:
      cpu: "1"
      memory: "2Gi"
    defaultRequest:
      cpu: "500m"
      memory: "1Gi"
    type: Container

---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: {{USECASE_LOWER}}-api-quota
  namespace: jnr-{{USECASE_LOWER}}-api
spec:
  hard:
    requests.cpu: "{{API_CPU_REQUEST|default:1}}"
    requests.memory: "{{API_MEM_REQUEST|default:2Gi}}"
    limits.cpu: "{{API_CPU_LIMIT|default:2}}"
    limits.memory: "{{API_MEM_LIMIT|default:4Gi}}"
    pods: "{{API_MAX_PODS|default:10}}"
    services.loadbalancers: "0"

---
apiVersion: v1
kind: LimitRange
metadata:
  name: {{USECASE_LOWER}}-api-limits
  namespace: jnr-{{USECASE_LOWER}}-api
spec:
  limits:
  - max:
      cpu: "1"
      memory: "2Gi"
    min:
      cpu: "50m"
      memory: "64Mi"
    default:
      cpu: "200m"
      memory: "512Mi"
    defaultRequest:
      cpu: "100m"
      memory: "256Mi"
    type: Container
