# Sistema 25: guia_turistica

Guía turística de Los Ríos con datos ficticios: 19 tablas relacionadas en el esquema `guia`.

- **SGBD principal:** PostgreSQL 18 en la MV Windows 10.
- **SGBD secundario:** SQL Server en la MV Ubuntu, que también es la MV cliente.

| Archivo | Contenido |
|---|---|
| `sql/01_esquema.sql`, `sql/02_datos_sinteticos.sql`, `sql/03_conteos.sql` | Esquema, datos y conteos para PostgreSQL |
| `sql/sqlserver/` | Los mismos tres scripts para SQL Server |
| `semana_5/ABD_S5_Tarea4.sql` | Funciones y triggers de la tarea de la semana 5 |
| `semana_10/` | Roles, privilegios, cuentas por host y pruebas de la tarea de la semana 10 |
| `config/` | Fragmentos de configuración, sin contraseñas |
| `docs/ficha.md`, `docs/runbook.md` | Ficha técnica y operación del servicio |

Ningún script borra datos: si la base o las tablas ya existen, se detienen. El total esperado es **13 624 filas** en cada motor.

## A. PostgreSQL en Windows

Requisitos: PostgreSQL instalado con el instalador oficial y las dos MV en la red solo-anfitrión de VirtualBox. Ejecuta todo en **PowerShell como administrador**.

### 1. Variables (cambia las cuatro)

```powershell
$IP_PG = "192.168.56.102"       # esta MV
$IP_CLIENTE = "192.168.56.101"  # la MV cliente (Ubuntu)
$IP_ANFITRION = "192.168.56.1"  # la PC física en esa red
$RED_LAB = "192.168.56.0/24"
$DATA = "C:\Program Files\PostgreSQL\18\data"
$env:Path += ";C:\Program Files\PostgreSQL\18\bin"
```

### 2. Usuario y base

```powershell
psql -U postgres -h localhost
```
```sql
CREATE ROLE guia_s4 LOGIN;   -- omítelo si ya existe
\password guia_s4
CREATE DATABASE guia_turistica_s4 OWNER guia_s4 ENCODING 'UTF8' TEMPLATE template0;
\q
```

`\password` pide la contraseña sin mostrarla. Si ya usas `guia_s4` y conoces su contraseña, omite también esa línea.

### 3. Acceso, una capa a la vez

```powershell
# Respaldo de los dos archivos
Copy-Item "$DATA\postgresql.conf" "$DATA\postgresql.conf.bak"
Copy-Item "$DATA\pg_hba.conf" "$DATA\pg_hba.conf.bak"

# Capa 1: escucha
psql -U postgres -h localhost -c "ALTER SYSTEM SET listen_addresses = 'localhost,$IP_PG'"

# Capa 2: autenticación (una sola vez, porque agrega líneas)
Add-Content "$DATA\pg_hba.conf" -Encoding ascii -Value @("",
  "host  guia_turistica_s4  guia_s4  $IP_CLIENTE/32    scram-sha-256",
  "host  guia_turistica_s4  guia_s4  $IP_ANFITRION/32  scram-sha-256")

# Capa 3: firewall
New-NetFirewallRule -DisplayName "PostgreSQL laboratorio" -Direction Inbound -Protocol TCP `
  -LocalPort 5432 -RemoteAddress $RED_LAB -Action Allow

Restart-Service postgresql-x64-18
```

### 4. Crear las tablas y los datos

Desde la MV cliente, en la carpeta del repositorio:

```bash
psql -h 192.168.56.102 -U guia_s4 -d guia_turistica_s4 -v ON_ERROR_STOP=1 -f sql/01_esquema.sql
psql -h 192.168.56.102 -U guia_s4 -d guia_turistica_s4 -v ON_ERROR_STOP=1 -f sql/02_datos_sinteticos.sql
psql -h 192.168.56.102 -U guia_s4 -d guia_turistica_s4 -f sql/03_conteos.sql
```

## B. SQL Server en Ubuntu

`read -rs` guarda la contraseña de `sa` solo en esta terminal y no la muestra.

```bash
read -rs SQLCMDPASSWORD; export SQLCMDPASSWORD
export PATH="$PATH:/opt/mssql-tools18/bin:/opt/mssql-tools/bin"
sqlcmd -S localhost -U sa -C -b -i sql/sqlserver/01_esquema_sqlserver.sql
sqlcmd -S localhost -U sa -C -b -i sql/sqlserver/02_datos_sqlserver.sql
sqlcmd -S localhost -U sa -C -W -i sql/sqlserver/03_conteos_sqlserver.sql
```

## C. Reconstruir PostgreSQL en Ubuntu

Sirve para comprobar que el repositorio basta para volver a crear la base. El servidor queda escuchando solo en `localhost`.

```bash
sudo apt-get update && sudo apt-get install -y postgresql git tree
sudo -u postgres psql
```
```sql
CREATE ROLE guia_s4 LOGIN;
\password guia_s4
CREATE DATABASE guia_turistica_s4 OWNER guia_s4 ENCODING 'UTF8' TEMPLATE template0;
\q
```
```bash
psql -h localhost -U guia_s4 -d guia_turistica_s4 -v ON_ERROR_STOP=1 -f sql/01_esquema.sql
psql -h localhost -U guia_s4 -d guia_turistica_s4 -v ON_ERROR_STOP=1 -f sql/02_datos_sinteticos.sql
psql -h localhost -U guia_s4 -d guia_turistica_s4 -f sql/03_conteos.sql
```
