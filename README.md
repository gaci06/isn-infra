# Lab 8 · Terraform en equipo

Parte del código del Lab 7 (`../lab-7`) y lo deja como tiene que estar en el proyecto: organizado en **módulos** y con el **estado remoto en Azure**. Todo se hace sin destruir nada: la base de datos sigue viva de principio a fin.

> Los recursos en Azure siguen llamándose `lab7` (`rg-lab7-<alias>`, `vm-lab7`…) a propósito: cambiar el nombre de un recurso obliga a destruirlo y crearlo de nuevo.

## Estructura

```
lab-8/
├── main.tf              # grupo de recursos y las tres llamadas a módulos
├── accesos.tf           # lo que une módulos: rol de la VM sobre Blob y regla de la VM en PostgreSQL
├── outputs.tf           # lee los valores de los módulos
├── moved.tf             # historial de la reorganización (direcciones viejas → nuevas)
├── backend.tf           # estado remoto en Azure
├── cloud-init.yaml.tftpl
├── providers.tf · variables.tf
└── modulos/
    ├── red/             # VNet, subred, NSG y su asociación  → subnet_id
    ├── vm/              # IP pública, NIC y VM con identidad   → ip_publica, principal_id
    └── datos/           # Blob Storage y PostgreSQL Flexible   → cuenta, cuenta_id, pg_servidor_id, pg_fqdn, pg_host, pg_password
```

Un módulo no ve nada de fuera: todo le entra por `variables.tf` y la raíz solo ve lo que saca por `outputs.tf`. Lo que conecta dos módulos se queda en la raíz (`accesos.tf`), así el módulo `vm` sirve para cualquier VM, tenga o no base de datos.

## Progreso

- [x] **Ejercicio 1** · Copia del Lab 7 en `lab-8` (dentro del repo, sin `git init` propio) y `terraform apply`: 18 recursos.
- [x] **Ejercicio 2** · Módulos `red`, `vm` y `datos`. Los recursos conservan su nombre; dentro del módulo solo ganan el prefijo `module.<nombre>.`.
- [x] **Ejercicio 3** · Raíz nueva: `main.tf` con las llamadas a módulos, `accesos.tf` y `outputs.tf`. `terraform validate` → *Success!*
- [x] **Ejercicio 4** · Mover sin destruir.
  - Sin avisar a Terraform, el plan proponía `17 to add, 17 to destroy`, PostgreSQL incluido: 15 recursos cambian de dirección y 2 de `accesos.tf` dependen de ellos.
  - La red virtual, con `terraform state mv` (cambia el estado al momento y no queda en Git).
  - Los otros 14, con bloques `moved` en `moved.tf` (se ven en el plan antes de aplicar y quedan en Git).
  - Resultado: `Resources: 0 added, 0 changed, 0 destroyed`.
- [x] **Ejercicio 5** · Cuenta del estado `sttfstate<alias>` creada con Azure CLI (privada, TLS 1.2, versionado activado, rol `Storage Blob Data Contributor`), `backend.tf` y `terraform init -migrate-state`. El plan leyendo el estado de Azure: *No changes*. Copias locales del estado borradas.
- [x] **Ejercicio 6** · Bloqueo: con un `apply` esperando en una terminal, el `plan` de la otra falla con `Error acquiring the state lock` (`Operation: OperationTypeApply`).
- [x] **Ejercicio 7** · La contraseña sigue en el estado (3 apariciones con `terraform state pull`), pero ya no en la carpeta ni en Git: solo en la cuenta privada del estado.
- [x] **Ejercicio 8** · Commit y `terraform destroy`: 18 recursos. Queda solo `rg-tfstate-<alias>`, que se reutiliza en los siguientes labs.

## Uso

### 1. Cuenta del estado (una sola vez)

No la puede crear este mismo Terraform: necesita existir antes de que Terraform guarde su estado en ella.

```bash
ALIAS=<tu-alias>
REGION=<tu-region>
RG_ESTADO=rg-tfstate-$ALIAS
ST_ESTADO=sttfstate$ALIAS

az group create --name $RG_ESTADO --location $REGION -o none
az storage account create --name $ST_ESTADO --resource-group $RG_ESTADO \
  --location $REGION --sku Standard_LRS --min-tls-version TLS1_2 \
  --allow-blob-public-access false -o none
az storage account blob-service-properties update --account-name $ST_ESTADO \
  --resource-group $RG_ESTADO --enable-versioning true -o none

YO=$(az ad signed-in-user show --query id -o tsv)
ID_ESTADO=$(az storage account show --name $ST_ESTADO --resource-group $RG_ESTADO --query id -o tsv)
az role assignment create --assignee-object-id $YO --assignee-principal-type User \
  --role "Storage Blob Data Contributor" --scope $ID_ESTADO -o none

az storage container create --name tfstate --account-name $ST_ESTADO --auth-mode login
```

Después, pon tus valores en `backend.tf`.

### 2. Infraestructura

```bash
cd lab-8
az login
terraform init
terraform plan
terraform apply
```

`terraform.tfvars` no se sube (está en `.gitignore`). Necesita `subscription_id`, `location`, `alias`, `ips_permitidas` y `vm_size`.

> [!IMPORTANT]
> Al terminar, `terraform destroy`. La VM y PostgreSQL se cobran por hora. La cuenta del estado **no** se borra.

> [!WARNING]
> Si un comando se corta y el estado se queda bloqueado: `terraform force-unlock <ID>`, con el ID de `Lock Info`, y solo si nadie más está trabajando.

## Qué cambia respecto al Lab 7

| | Lab 7 | Lab 8 |
|---|---|---|
| Código | Un fichero por tipo de recurso, todo en la raíz | Tres módulos reutilizables y uniones en la raíz |
| Estado | `terraform.tfstate` en el portátil | Blob `lab8.tfstate` en una cuenta privada de Azure, con versiones |
| Trabajo en grupo | Cada uno con su copia del estado | Una sola copia, con bloqueo mientras alguien trabaja |
| Contraseña de PostgreSQL | En claro en el disco | En claro en el estado, pero solo la lee quien tiene el rol en la cuenta |

## Reto · Tests de Terraform

Tests con `terraform test` y un Azure de mentira (`mock_provider`): no crean nada ni necesitan credenciales. Se lanzan desde la carpeta de cada módulo (`terraform init` y `terraform test`).

| Módulo | Fichero | Qué comprueba |
|---|---|---|
| `red` | `tests/red.tftest.hcl` | NSG con una sola regla, solo puerto 22 y solo desde `ips_permitidas`; nombre `vnet-NOMBRE`; rechaza `*` y `0.0.0.0` |
| `datos` | `tests/datos.tftest.hcl` | Blob privado y TLS 1.2; PostgreSQL con SSL; una regla de firewall por IP y ninguna a `0.0.0.0` |
| `vm` | `tests/vm.tftest.hcl` | Sin contraseña (solo clave SSH) e identidad `SystemAssigned` |

Validaciones nuevas:

- `ips_permitidas` (módulo `red`): solo IP sueltas y nunca `0.0.0.0`.
- `alias` (raíz): `^[a-z0-9]{3,10}$`, porque va dentro del nombre de la cuenta de almacenamiento (`st<alias>lab7`), que solo admite minúsculas y números.

**Límite de los tests:** solo ven los recursos que nombran. Una regla de firewall nueva con otro nombre (por ejemplo la de `accesos.tf`) se les escapa. Para eso está `scripts/comprobar-firewall.sh`, que busca en el plan entero:

```bash
terraform plan -out=tfplan
terraform show -json tfplan > plan.json
bash scripts/comprobar-firewall.sh plan.json   # sale con 1 si hay una regla a 0.0.0.0
```

En Windows sin `jq`: `.\scripts\comprobar-firewall.ps1 plan.json`. En `scripts/ejemplos/` hay dos planes de prueba (uno con la regla prohibida y otro correcto). `tfplan` y `plan.json` no se suben: pueden llevar la contraseña de PostgreSQL.
