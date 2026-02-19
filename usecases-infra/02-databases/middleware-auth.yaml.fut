---
# Middleware Traefik pour authentification basique (optionnel)
# Générer le mot de passe : htpasswd -nb admin password
apiVersion: traefik.containo.us/v1alpha1
kind: Middleware
metadata:
  name: auth
  namespace: jnr-infra-databases
spec:
  basicAuth:
    secret: arangodb-basic-auth  # Secret à créer
    removeHeader: true

---
# Secret pour authentification basique (exemple)
# Créer avec : kubectl create secret generic arangodb-basic-auth \
#   --from-literal=users='admin:$apr1$H6uskkkW$IgXLP6ewTrSuBkTrqE8wj/' \
#   -n jnr-infra-databases
#
# Le mot de passe ci-dessus est "password" (à changer en production)
apiVersion: v1
kind: Secret
metadata:
  name: arangodb-basic-auth
  namespace: jnr-infra-databases
type: Opaque
stringData:
  users: |
    admin:$apr1$H6uskkkW$IgXLP6ewTrSuBkTrqE8wj/

---
# Middleware pour headers de sécurité
apiVersion: traefik.containo.us/v1alpha1
kind: Middleware
metadata:
  name: security-headers
  namespace: jnr-infra-databases
spec:
  headers:
    browserXssFilter: true
    contentTypeNosniff: true
    forceSTSHeader: true
    stsIncludeSubdomains: true
    stsPreload: true
    stsSeconds: 31536000
    frameDeny: true
