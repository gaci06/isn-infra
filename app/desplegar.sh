#!/bin/bash
# Se ejecuta DENTRO de la VM, como root, mediante az vm run-command
# $1 = nombre del registro (ACR)   $2 = etiqueta de la imagen
set -euo pipefail

ACR="$1"
ETIQUETA="$2"
IMAGEN="$ACR.azurecr.io/notas:$ETIQUETA"
export HOME=/root

# 1. La VM entra en Azure con SU identidad
az login --identity --allow-no-subscriptions -o none

# 2. La contraseña se pide a Key Vault. El permiso puede tardar en llegar
set -a; source /etc/lab7/config.env; set +a
PGPASSWORD=""
for _ in $(seq 1 12); do
  PGPASSWORD=$(az keyvault secret show --vault-name "$KEYVAULT" \
    --name pg-password --query value -o tsv 2>/dev/null) && break
  sleep 10
done
if [ -z "$PGPASSWORD" ]; then
  echo "DESPLIEGUE_FALLIDO no se pudo leer pg-password de $KEYVAULT"
  exit 1
fi

# 3. La configuración del contenedor, que solo puede leer root
umask 077
{
  cat /etc/lab7/config.env
  echo "PGPASSWORD=$PGPASSWORD"
  echo "PGSSLMODE=require"
} > /etc/lab7/app.env

# 4. Descarga la imagen y sustituye el contenedor anterior por el nuevo
az acr login --name "$ACR"
docker pull "$IMAGEN"
docker rm -f web 2>/dev/null || true
docker run -d --name web --restart unless-stopped -p 80:8000 \
  --env-file /etc/lab7/app.env "$IMAGEN"

# 5. Prueba de humo: responde, es la versión que toca y llega a PostgreSQL
for _ in $(seq 1 20); do
  curl -fsS http://localhost/salud >/dev/null 2>&1 && break
  sleep 2
done
if curl -fsS http://localhost/salud | grep -q "\"$ETIQUETA\"" \
   && curl -fsS http://localhost/salud/bd | grep -q '"ok"'; then
  echo "DESPLIEGUE_OK $IMAGEN"
else
  echo "DESPLIEGUE_FALLIDO $IMAGEN"
  docker logs --tail 30 web 2>&1 || true
  exit 1
fi