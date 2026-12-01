#!/bin/bash
# Se ejecuta DENTRO de la VM, como root, mediante az vm run-command
# $1 = nombre del registro (ACR)   $2 = etiqueta de la imagen
set -euo pipefail

ACR="$1"
ETIQUETA="$2"
IMAGEN="$ACR.azurecr.io/notas:$ETIQUETA"
export HOME=/root

# 1. La configuración del contenedor, que solo puede leer root
umask 077
{
  cat /etc/lab7/config.env
  echo "PGPASSWORD=$(cat /etc/lab7/pg-password)"
  echo "PGSSLMODE=require"
} > /etc/lab7/app.env

# 2. La VM entra con SU identidad y descarga la imagen
az login --identity --allow-no-subscriptions -o none
az acr login --name "$ACR"
docker pull "$IMAGEN"

# 3. Sustituye el contenedor anterior por el nuevo
docker rm -f web 2>/dev/null || true
docker run -d --name web --restart unless-stopped -p 80:8000 \
  --env-file /etc/lab7/app.env "$IMAGEN"

# 4. Prueba de humo: responde, es la versión que toca y llega a PostgreSQL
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
