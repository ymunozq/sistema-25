#!/usr/bin/env bash
# crear_base.sh · Crea guia_turistica en SQL Server y muestra los conteos.
# La clave de sa se pide en pantalla: no se guarda en ningún archivo.
set -u
cd "$(dirname "$0")" || exit 1
export PATH="$PATH:/opt/mssql-tools18/bin:/opt/mssql-tools/bin"
command -v sqlcmd >/dev/null || { echo "FALTA sqlcmd (paquete mssql-tools18)"; exit 2; }
systemctl is-active mssql-server || { echo "mssql-server no está activo"; exit 3; }
S="sqlcmd -S localhost -U sa -C -I -b"
ok=0
for intento in 1 2 3 4 5; do
  read -rsp "Clave de sa (intento $intento de 5): " SQLCMDPASSWORD; echo; export SQLCMDPASSWORD
  $S -W -h -1 -Q "SET NOCOUNT ON; SELECT @@VERSION" && { ok=1; break; }
done
[ "$ok" = 1 ] || { echo "No se pudo iniciar sesión con sa"; exit 4; }
$S -i 01_esquema_sqlserver.sql || exit 5
echo "01 esquema: correcto"
$S -i 02_datos_sqlserver.sql || exit 6
echo "02 datos: correcto"
$S -W -i 03_conteos_sqlserver.sql
unset SQLCMDPASSWORD
