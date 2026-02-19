---
# Ingress Traefik pour exposer l'IHM ArangoDB
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: arangodb-webui
  namespace: jnr-infra-databases
  labels:
    app: arangodb
    project: jumeau-numerique
  annotations:
    # Traefik annotations
    traefik.ingress.kubernetes.io/router.entrypoints: websecure
    traefik.ingress.kubernetes.io/router.tls: "true"
    # Middleware pour authentification (optionnel)
    # traefik.ingress.kubernetes.io/router.middlewares: jnr-infra-databases-auth@kubernetescrd
spec:
  ingressClassName: traefik
  tls:
  - hosts:
    - arangodb.jumeau-numerique.local  # À adapter selon votre domaine
    secretName: arangodb-tls-secret    # Secret TLS à créer
  rules:
  - host: arangodb.jumeau-numerique.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: arango-cluster-ea  # Nom du service ArangoDB (à adapter)
            port:
              number: 8529
