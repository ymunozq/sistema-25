# Semana 10 · Usuarios, roles y privilegios

Control de acceso del sistema 25 (guía turística). Ningún archivo contiene contraseñas.

| Rol (función) | Cuenta | Se conecta desde | Puede |
|---|---|---|---|
| `rol_app` (aplicación) | `app_guia` | 192.168.56.101 | Leer el catálogo y ejecutar 5 rutinas |
| `rol_consulta` (solo consulta) | `con_reportes` | 192.168.56.0/24 | Leer el esquema `reportes` |
| `rol_respaldo` (respaldo) | `res_respaldo` | el propio servidor | Leer todo para `pg_dump` |
| `rol_admin` (administración) | `adm_guia` | 192.168.56.1 y el propio servidor | Actuar como `guia_dba` con `SET ROLE` |

## PostgreSQL (16 o posterior)

Requiere la base `guia_turistica` con el esquema `guia` y su dueño `guia_dba`.

1. Como `postgres`: `psql -U postgres -d guia_turistica -v ON_ERROR_STOP=1 -f postgresql/01_roles_privilegios.sql`
2. En psql, poner cada contraseña: `\password app_guia`, `\password con_reportes`, `\password res_respaldo`, `\password adm_guia`.
3. Copiar `02_pg_hba_guia.conf` en la carpeta de datos como `pg_hba_guia.conf`, poner `include pg_hba_guia.conf` como **primera línea** de `pg_hba.conf` y ejecutar `SELECT pg_reload_conf();`. Ajustar antes las IP.
4. Pruebas, cada una con su cuenta y desde su equipo: `03` y `04` (E1), `05` (E2), `06` (E3), `07` y `08` (E4). Se ejecutan con `psql -a -f`.
5. `09_e5_revision.sql` (E5) como `postgres`; `10_limpieza_e1.sql` como `adm_guia`.

Prueba permitida del respaldo: `pg_dump -h 127.0.0.1 -U res_respaldo -d guia_turistica -n guia -n reportes -f respaldo.sql`.
El archivo generado contiene datos personales: no se sube a Git.

En la MV Ubuntu, `pruebas/postgresql_ubuntu.sh` hace seguidas las pruebas de `app_guia` y `con_reportes`.

## MariaDB y MySQL (E6)

Como `root`: `01_preparar.sql`, `02_activar_cuenta.sh mariadb` (o `mysql`), `03_sentencia_ia.sql` y la versión `04_correcta_*` de cada motor.
`05_probar_cuenta.sql` se ejecuta como `app_ventas` desde 10.0.2.15. `06_limpieza.sql` borra lo creado.
En la MV Ubuntu, `pruebas/mariadb_ubuntu.sh` instala MariaDB si falta y hace todo lo anterior.
