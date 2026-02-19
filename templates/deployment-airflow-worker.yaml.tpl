---
# ============================================================================
# Airflow Worker Deployment Template pour Usecase
# ============================================================================
# À adapter pour votre usecase spécifique
# ============================================================================

apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{USECASE_LOWER}}-airflow-worker
  namespace: jnr-{{USECASE_LOWER}}-workers
  labels:
    app: airflow-worker
    usecase: {{USECASE_LOWER}}
    component: worker
spec:
  replicas: 2
  selector:
    matchLabels:
      app: airflow-worker
      usecase: {{USECASE_LOWER}}
  template:
    metadata:
      labels:
        app: airflow-worker
        usecase: {{USECASE_LOWER}}
        component: worker
    spec:
      serviceAccountName: {{USECASE_LOWER}}-airflow-worker-sa

      # Affinité pour distribuer les workers
      affinity:
        podAntiAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            podAffinityTerm:
              labelSelector:
                matchExpressions:
                - key: app
                  operator: In
                  values:
                  - airflow-worker
                - key: usecase
                  operator: In
                  values:
                  - {{USECASE_LOWER}}
              topologyKey: kubernetes.io/hostname

      containers:
      - name: worker
        image: apache/airflow:2.8.0-python3.11
        command:
        - airflow
        - celery
        - worker
        - --queues
        - {{USECASE_LOWER}}  # Queue dédiée au usecase

        env:
        - name: AIRFLOW__CORE__EXECUTOR
          value: "CeleryExecutor"
        - name: AIRFLOW__CELERY__BROKER_URL
          valueFrom:
            secretKeyRef:
              name: airflow-celery
              key: broker_url
        - name: AIRFLOW__CELERY__RESULT_BACKEND
          valueFrom:
            secretKeyRef:
              name: airflow-celery
              key: result_backend
        - name: AIRFLOW__CORE__SQL_ALCHEMY_CONN
          valueFrom:
            secretKeyRef:
              name: airflow-metadata
              key: connection
        - name: AIRFLOW__CORE__FERNET_KEY
          valueFrom:
            secretKeyRef:
              name: airflow-fernet
              key: fernet_key
        - name: USECASE
          value: "{{USECASE_NAME}}"
        - name: ARANGO_ENDPOINT
          value: "http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529"

        # Ressources selon quotas du namespace
        resources:
          requests:
            cpu: "500m"
            memory: "1Gi"
          limits:
            cpu: "2"
            memory: "4Gi"

        volumeMounts:
        - name: dags
          mountPath: /opt/airflow/dags
          readOnly: true
        - name: logs
          mountPath: /opt/airflow/logs

        # Probes
        livenessProbe:
          exec:
            command:
            - python
            - -c
            - |
              from airflow.jobs.job import Job
              import sys
              sys.exit(0 if Job.most_recent_job() else 1)
          initialDelaySeconds: 60
          periodSeconds: 60
          timeoutSeconds: 10
          failureThreshold: 5

      volumes:
      - name: dags
        persistentVolumeClaim:
          claimName: airflow-dags  # PVC partagé depuis jnr-infra-airflow
      - name: logs
        emptyDir: {}

---
# HorizontalPodAutoscaler pour le worker
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: {{USECASE_LOWER}}-airflow-worker-hpa
  namespace: jnr-{{USECASE_LOWER}}-workers
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: {{USECASE_LOWER}}-airflow-worker
  minReplicas: 2
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: 80
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 300
      policies:
      - type: Percent
        value: 50
        periodSeconds: 60
    scaleUp:
      stabilizationWindowSeconds: 60
      policies:
      - type: Percent
        value: 100
        periodSeconds: 30
