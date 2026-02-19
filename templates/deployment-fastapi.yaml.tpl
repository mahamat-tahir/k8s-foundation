---
# ============================================================================
# FastAPI Deployment Template pour Usecase
# ============================================================================

apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{USECASE_LOWER}}-fastapi
  namespace: jnr-{{USECASE_LOWER}}-api
  labels:
    app: fastapi
    usecase: {{USECASE_LOWER}}
spec:
  replicas: 3
  selector:
    matchLabels:
      app: fastapi
      usecase: {{USECASE_LOWER}}
  template:
    metadata:
      labels:
        app: fastapi
        usecase: {{USECASE_LOWER}}
      annotations:
        prometheus.io/scrape: "true"
        prometheus.io/port: "8000"
        prometheus.io/path: "/metrics"
    spec:
      serviceAccountName: {{USECASE_LOWER}}-fastapi-sa

      # Affinité
      affinity:
        podAntiAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            podAffinityTerm:
              labelSelector:
                matchLabels:
                  app: fastapi
                  usecase: {{USECASE_LOWER}}
              topologyKey: kubernetes.io/hostname

      containers:
      - name: fastapi
        image: registry.gitlab.com/jumeau-numerique/{{USECASE_LOWER}}-api:latest
        imagePullPolicy: Always

        ports:
        - name: http
          containerPort: 8000
          protocol: TCP

        env:
        - name: USECASE
          value: "{{USECASE_NAME}}"
        - name: ARANGO_HOST
          value: "arangodb-cluster-coordinator.jnr-infra-databases.svc"
        - name: ARANGO_PORT
          value: "8529"
        - name: ARANGO_DATABASE
          value: "{{USECASE_LOWER}}"
        - name: ARANGO_USERNAME
          valueFrom:
            secretKeyRef:
              name: {{USECASE_LOWER}}-arango-creds
              key: username
        - name: ARANGO_PASSWORD
          valueFrom:
            secretKeyRef:
              name: {{USECASE_LOWER}}-arango-creds
              key: password
        - name: LOG_LEVEL
          value: "INFO"
        - name: WORKERS
          value: "4"

        # Ressources
        resources:
          requests:
            cpu: "200m"
            memory: "512Mi"
          limits:
            cpu: "1000m"
            memory: "2Gi"

        # Health checks
        livenessProbe:
          httpGet:
            path: /health
            port: http
          initialDelaySeconds: 30
          periodSeconds: 10
          timeoutSeconds: 5
          failureThreshold: 3

        readinessProbe:
          httpGet:
            path: /health
            port: http
          initialDelaySeconds: 10
          periodSeconds: 5
          timeoutSeconds: 3
          failureThreshold: 3

        # Startup probe pour démarrage lent
        startupProbe:
          httpGet:
            path: /health
            port: http
          initialDelaySeconds: 0
          periodSeconds: 5
          timeoutSeconds: 3
          failureThreshold: 30

        volumeMounts:
        - name: config
          mountPath: /app/config
          readOnly: true

      volumes:
      - name: config
        configMap:
          name: {{USECASE_LOWER}}-config

---
# Service
apiVersion: v1
kind: Service
metadata:
  name: {{USECASE_LOWER}}-fastapi
  namespace: jnr-{{USECASE_LOWER}}-api
  labels:
    app: fastapi
    usecase: {{USECASE_LOWER}}
spec:
  type: ClusterIP
  ports:
  - name: http
    port: 8000
    targetPort: http
    protocol: TCP
  selector:
    app: fastapi
    usecase: {{USECASE_LOWER}}

---
# HorizontalPodAutoscaler
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: {{USECASE_LOWER}}-fastapi-hpa
  namespace: jnr-{{USECASE_LOWER}}-api
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: {{USECASE_LOWER}}-fastapi
  minReplicas: 3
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
    scaleUp:
      stabilizationWindowSeconds: 60

---
# ConfigMap
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{USECASE_LOWER}}-config
  namespace: jnr-{{USECASE_LOWER}}-api
data:
  app.yaml: |
    usecase: {{USECASE_NAME}}
    database:
      type: arangodb
      endpoint: http://arangodb-cluster-coordinator.jnr-infra-databases.svc:8529
      name: {{USECASE_LOWER}}
    logging:
      level: INFO
      format: json

---
# Ingress
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{USECASE_LOWER}}-api-ingress
  namespace: jnr-{{USECASE_LOWER}}-api
  annotations:
    traefik.ingress.kubernetes.io/router.entrypoints: websecure
    traefik.ingress.kubernetes.io/router.tls: "true"
    cert-manager.io/cluster-issuer: letsencrypt-prod
spec:
  ingressClassName: traefik
  tls:
  - hosts:
    - {{USECASE_LOWER}}.api.jumeau-numerique.com
    secretName: {{USECASE_LOWER}}-api-tls
  rules:
  - host: {{USECASE_LOWER}}.api.jumeau-numerique.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: {{USECASE_LOWER}}-fastapi
            port:
              name: http
