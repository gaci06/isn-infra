# Lo mismo que comprobar-firewall.sh, para Windows sin jq:
#   terraform plan -out=tfplan
#   terraform show -json tfplan > plan.json
#   .\scripts\comprobar-firewall.ps1 plan.json
param([string]$Plan = "plan.json")

$tipo   = "azurerm_postgresql_flexible_server_firewall_rule"
# Un plan vacío o roto NO es un plan sin problemas: si terraform show falla, plan.json
# queda vacío y, sin estas comprobaciones, el script diría OK
if (-not (Test-Path $Plan) -or (Get-Item $Plan).Length -eq 0) {
    Write-Host "ERROR: $Plan no existe o está vacío. ¿Falló terraform plan o terraform show?" -ForegroundColor Red
    exit 2
}
try {
    $json = Get-Content $Plan -Raw | ConvertFrom-Json -ErrorAction Stop
} catch {
    Write-Host "ERROR: $Plan no es JSON válido." -ForegroundColor Red
    exit 2
}
if ($null -eq $json -or $null -eq $json.format_version -or $null -eq $json.planned_values) {
    Write-Host "ERROR: $Plan no es un plan de Terraform en JSON (terraform show -json tfplan)." -ForegroundColor Red
    exit 2
}
$cambios = @($json.resource_changes)

# Todas las reglas que existirán después del apply (las que solo se borran no cuentan)
$reglas = @($cambios | Where-Object {
    $_.type -eq $tipo -and -not (@($_.change.actions).Count -eq 1 -and $_.change.actions[0] -eq "delete")
})
Write-Host "Reglas de firewall de PostgreSQL en el plan: $($reglas.Count)"

$desconocidas = @($reglas | Where-Object { $_.change.after_unknown.start_ip_address -eq $true })
if ($desconocidas.Count -gt 0) {
    Write-Host "Aviso: estas reglas usan una IP que solo se conoce al crear y no se pueden comprobar:"
    $desconocidas | ForEach-Object { Write-Host "  - $($_.address)" }
}

$prohibidas = @($reglas | Where-Object {
    $_.change.after.start_ip_address -eq "0.0.0.0" -or $_.change.after.end_ip_address -eq "0.0.0.0"
})
if ($prohibidas.Count -gt 0) {
    Write-Host "ERROR: estas reglas abren PostgreSQL a todos los servicios de Azure (0.0.0.0):" -ForegroundColor Red
    $prohibidas | ForEach-Object { Write-Host "  - $($_.address)" }
    exit 1
}
Write-Host "OK: ninguna regla abre PostgreSQL a 0.0.0.0." -ForegroundColor Green
