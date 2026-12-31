#!/usr/bin/env bash
# mariadb_ubuntu.sh - Evidencia E6 en la MV Ubuntu. Instala MariaDB si falta. No guarda contrasenas.
set -uo pipefail
D=$(cd "$(dirname "$0")" && pwd); S="$D/../mariadb_mysql"; O="$HOME/t6_salidas/mariadb"; mkdir -p "$O"; rm -f "$O"/*.txt
ip -4 -o addr | grep -q ' 10\.0\.2\.15/' || { echo "Esta MV no tiene la IP 10.0.2.15. No se hizo nada."; exit 1; }
if ! dpkg -s mariadb-server >/dev/null 2>&1; then
  if dpkg -l 'mysql-server*' 2>/dev/null | grep -q '^ii' || ss -ltn | grep -q ':3306 '; then echo "Ya hay otro servidor en el puerto 3306. No se instalo nada."; exit 1; fi
  sudo apt-get update && sudo apt-get install -y mariadb-server || exit 1
  # Escucha solo en la direccion NAT de la MV, para conectar desde 10.0.2.15
  printf '[mysqld]\nbind-address = 10.0.2.15\n' | sudo tee /etc/mysql/mariadb.conf.d/99-tarea6.cnf >/dev/null
  sudo systemctl restart mariadb || exit 1
fi
ej() { local n=$1 f=$2; shift 2; { echo "\$ $* < $f"; "$@" -t -v --force < "$S/$f"; echo; } 2>&1 | tee -a "$O/$n.txt"; }
app() { local f=$1; echo "(como app_ventas, desde 10.0.2.15)" | tee -a "$O/e6.txt"; ej e6 "$f" mariadb -h 10.0.2.15 -u app_ventas; }
ej e6_previo 01_preparar.sql sudo mariadb
until read -rsp "Clave NUEVA para app_ventas (12 o mas letras y numeros): " MYSQL_PWD; echo; [[ $MYSQL_PWD =~ ^[A-Za-z0-9]{12,}$ ]]; do echo "Debe tener 12 o mas letras y numeros"; done
printf "ALTER USER 'app_ventas'@'10.0.2.15' IDENTIFIED BY '%s' ACCOUNT UNLOCK;\n" "$MYSQL_PWD" | sudo mariadb || exit 1
export MYSQL_PWD; clear
sudo mariadb -Nse 'SELECT VERSION()' | tee "$O/e6.txt"
ej e6 03_sentencia_ia.sql sudo mariadb; app 05_probar_cuenta.sql
ej e6 04_correcta_mariadb.sql sudo mariadb; app 05_probar_cuenta.sql
unset MYSQL_PWD
date '+%d/%m/%Y %H:%M:%S'
echo "Guardado en $O"
read -rsp "Enter para borrar la base, el rol y la cuenta de prueba" _; echo
sudo mariadb < "$S/06_limpieza.sql" && echo "FIN"
