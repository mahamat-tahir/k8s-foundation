---
# ============================================================================
# Flink Job Deployment Template pour Usecase
# ============================================================================
# FlinkDeployment avec Flink Operator
# ============================================================================

apiVersion: flink.apache.org/v1beta1
kind: FlinkDeployment
metadata:
  name: {{USECASE_LOWER}}-stream-processor
  namespace: jnr-{{USECASE_LOWER}}-streaming
  labels:
    app: flink
    usecase: {{USECASE_LOWER}}
    job: stream-processor
spec:
  image: flink:1.18-java11
  flinkVersion: v1_18
  imagePullPolicy: IfNotPresent

  serviceAccount: {{USECASE_LOWER}}-flink-jobmanager-sa

  # Configuration Flink
  flinkConfiguration:
    taskmanager.numberOfTaskSlots: "4"
    state.backend: rocksdb
    state.checkpoints.dir: file:///opt/flink/checkpoints
    state.savepoints.dir: file:///opt/flink/savepoints
    execution.checkpointing.interval: "60s"
    execution.checkpointing.mode: EXACTLY_ONCE
    restart-strategy: fixed-delay
    restart-strategy.fixed-delay.attempts: "3"
    restart-strategy.fixed-delay.delay: "10s"
    metrics.reporter.prom.class: org.apache.flink.metrics.prometheus.PrometheusReporter
    metrics.reporter.prom.port: "9249"

  # JobManager configuration
  jobManager:
    resource:
      memory: "2048m"
      cpu: 1
    replicas: 1
    podTemplate:
      metadata:
        labels:
          app: flink
          component: jobmanager
          usecase: {{USECASE_LOWER}}
      spec:
        serviceAccountName: {{USECASE_LOWER}}-flink-jobmanager-sa
        containers:
        - name: flink-main-container
          env:
          - name: USECASE
            value: "{{USECASE_NAME}}"
          - name: ARANGO_ENDPOINT
            value: "http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529"
          volumeMounts:
          - name: checkpoints
            mountPath: /opt/flink/checkpoints
          - name: savepoints
            mountPath: /opt/flink/savepoints
        volumes:
        - name: checkpoints
          persistentVolumeClaim:
            claimName: {{USECASE_LOWER}}-flink-checkpoints
        - name: savepoints
          persistentVolumeClaim:
            claimName: {{USECASE_LOWER}}-flink-savepoints

  # TaskManager configuration
  taskManager:
    resource:
      memory: "4096m"
      cpu: 2
    replicas: 2
    podTemplate:
      metadata:
        labels:
          app: flink
          component: taskmanager
          usecase: {{USECASE_LOWER}}
      spec:
        serviceAccountName: {{USECASE_LOWER}}-flink-taskmanager-sa
        containers:
        - name: flink-main-container
          env:
          - name: USECASE
            value: "{{USECASE_NAME}}"
          - name: ARANGO_ENDPOINT
            value: "http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529"
          volumeMounts:
          - name: checkpoints
            mountPath: /opt/flink/checkpoints
        volumes:
        - name: checkpoints
          persistentVolumeClaim:
            claimName: {{USECASE_LOWER}}-flink-checkpoints

  # Job configuration
  job:
    jarURI: local:///opt/flink/usrlib/{{USECASE_LOWER}}-job.jar
    parallelism: 4
    upgradeMode: savepoint
    state: running
    savepointTriggerNonce: 0

    # Arguments du job
    args:
    - --usecase
    - {{USECASE_NAME}}
    - --arango-endpoint
    - http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529

---
# PVC pour checkpoints
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: {{USECASE_LOWER}}-flink-checkpoints
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  accessModes:
  - ReadWriteMany
  resources:
    requests:
      storage: 20Gi
  storageClassName: standard

---
# PVC pour savepoints
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: {{USECASE_LOWER}}-flink-savepoints
  namespace: jnr-{{USECASE_LOWER}}-streaming
spec:
  accessModes:
  - ReadWriteMany
  resources:
    requests:
      storage: 10Gi
  storageClassName: standard

---
# Service pour Flink Web UI
apiVersion: v1
kind: Service
metadata:
  name: {{USECASE_LOWER}}-flink-ui
  namespace: jnr-{{USECASE_LOWER}}-streaming
  labels:
    app: flink
    usecase: {{USECASE_LOWER}}
spec:
  type: ClusterIP
  ports:
  - name: webui
    port: 8081
    targetPort: 8081
  - name: metrics
    port: 9249
    targetPort: 9249
  selector:
    app: flink
    component: jobmanager
    usecase: {{USECASE_LOWER}}
