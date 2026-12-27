# Runbook

## PostgreSQL en Windows (PowerShell como administrador)

| Acción | Comando |
|---|---|
| Estado | `Get-Service postgresql-x64-18` |
| Iniciar / detener | `Start-Service postgresql-x64-18` / `Stop-Service postgresql-x64-18` |
| Reiniciar (necesario al cambiar `listen_addresses`) | `Restart-Service postgresql-x64-18` |
| Registro del SGBD | `Get-ChildItem "C:\Program Files\PostgreSQL\18\data\log" \| Sort-Object LastWriteTime \| Select-Object -Last 1 \| Get-Content -Tail 30` |
| ¿Dónde escucha? | `Get-NetTCPConnection -LocalPort 5432 -State Listen` |
| ¿Qué deja pasar el firewall? | `Get-NetFirewallRule -DisplayName "PostgreSQL laboratorio" \| Get-NetFirewallAddressFilter` |
| ¿Hay errores en pg_hba? | `SELECT line_number, error FROM pg_hba_file_rules WHERE error IS NOT NULL;` |

## SQL Server en Ubuntu

| Acción | Comando |
|---|---|
| Estado | `systemctl status mssql-server --no-pager` |
| Iniciar / detener / reiniciar | `sudo systemctl start`, `stop` o `restart` y `mssql-server` |
| Registro | `sudo journalctl -u mssql-server -n 50 --no-pager` |
| ¿Dónde escucha? | `sudo ss -ltnp \| grep 1433` |

## Qué capa falla según el mensaje del cliente de PostgreSQL

| Mensaje | Capa | Revisar |
|---|---|---|
| `Connection refused` | Escucha | Servicio detenido o `listen_addresses` sin la IP de la MV |
| Tiempo de espera agotado | Red o firewall | IP, adaptador de VirtualBox y regla del firewall |
| `no pg_hba.conf entry for host ...` o "no hay una línea en pg_hba.conf" | Autenticación | Base, usuario u origen que no están en `pg_hba.conf` |
| `password authentication failed` | Autenticación | Contraseña: `\password guia_s4` como postgres |

Nunca se desactiva el firewall para "probar": se corrige la regla que falta.
