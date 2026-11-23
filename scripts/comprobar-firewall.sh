#!/usr/bin/env bash
# Busca en el plan reglas de firewall de PostgreSQL que abran a todo Azure (0.0.0.0),
# se llame como se llame el recurso y esté en el módulo que esté.
#
#   terraform plan -out=tfplan
#   terraform show -json tfplan > plan.json
#   bash scripts/comprobar-firewall.sh plan.json
#
# Sale con código 1 si encuentra alguna: así la CI falla.
set -euo pipefail

PLAN="${1:-plan.json}"
TIPO="azurerm_postgresql_flexible_server_firewall_rule"

if ! command -v jq > /dev/null; then
  echo "ERROR: falta jq. En Ubuntu/WSL: sudo apt install -y jq"
  exit 2
fi

# Un plan vacío o roto NO es un plan sin problemas: si terraform show falla, plan.json
# queda vacío y, sin esta comprobación, el script diría OK
if [ ! -s "$PLAN" ]; then
  echo "ERROR: $PLAN no existe o está vacío. ¿Falló terraform plan o terraform show?"
  exit 2
fi
if ! jq -e 'type == "object" and has("format_version") and has("planned_values")' "$PLAN" > /dev/null 2>&1; then
  echo "ERROR: $PLAN no es un plan de Terraform en JSON (terraform show -json tfplan)."
  exit 2
fi

# Todas las reglas que van a existir después del apply (las que solo se borran no cuentan;
# las que ya existen y no cambian, sí)
reglas='(.resource_changes // [])[]
  | select(.type == $tipo)
  | select(.change.actions != ["delete"])'

prohibidas=$(jq -r --arg tipo "$TIPO" "$reglas
  | select(.change.after.start_ip_address == \"0.0.0.0\" or .change.after.end_ip_address == \"0.0.0.0\")
  | .address" "$PLAN")

# Valores que solo se conocen al crear (por ejemplo la IP pública de la VM): no se pueden comprobar
desconocidas=$(jq -r --arg tipo "$TIPO" "$reglas
  | select(.change.after_unknown.start_ip_address == true)
  | .address" "$PLAN")

total=$(jq --arg tipo "$TIPO" "[$reglas] | length" "$PLAN")
echo "Reglas de firewall de PostgreSQL en el plan: $total"

if [ -n "$desconocidas" ]; then
  echo "Aviso: estas reglas usan una IP que solo se conoce al crear y no se pueden comprobar:"
  echo "$desconocidas" | sed 's/^/  - /'
fi

if [ -n "$prohibidas" ]; then
  echo "ERROR: estas reglas abren PostgreSQL a todos los servicios de Azure (0.0.0.0):"
  echo "$prohibidas" | sed 's/^/  - /'
  exit 1
fi

echo "OK: ninguna regla abre PostgreSQL a 0.0.0.0."
