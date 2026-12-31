#!/usr/bin/env bash
# postgresql_ubuntu.sh - Pruebas de la Tarea 6 desde la MV Ubuntu (192.168.56.101). No guarda contrasenas.
D=$(cd "$(dirname "$0")" && pwd); S="$D/../postgresql"; O="$HOME/t6_salidas/postgresql"; mkdir -p "$O"; cd "$S" || exit 1
IP=${1:-192.168.56.102}; B=guia_turistica; export PGCONNECT_TIMEOUT=8
clave() { local ok=; until [ -n "$ok" ]; do read -rsp "Clave de $1: " PGPASSWORD; echo; export PGPASSWORD; psql -X -w -h $IP -U $1 -d $B -Atc "SELECT 'Clave correcta'" && ok=1; done; }
ej() { local n=$1; shift; { echo "\$ $*"; "$@"; echo; } 2>&1 | sed 's/▶ //' | tee -a "$O/$n.txt"; }
sigue() { read -rsp "" _; clear; }
rm -f "$O"/*.txt
clave app_guia; A=$PGPASSWORD; clave con_reportes; C=$PGPASSWORD; clear
export PGPASSWORD=$A; ej fig3 psql -X -h $IP -d $B -a -U app_guia -f 05_e2_app.sql; sigue
ej fig2c psql -X -h $IP -d $B -a -U app_guia -f 04_e1_objetos_futuros_lectura.sql
export PGPASSWORD=$C; ej fig2b psql -X -h $IP -d $B -a -U con_reportes -f 04_e1_objetos_futuros_lectura.sql; sigue
ej fig4 psql -X -h $IP -d $B -a -U con_reportes -f 06_e3_consulta.sql; sigue
unset PGPASSWORD A C
ej fig7b psql -X -w -h $IP -U app_guia -d postgres -c "SELECT 1"
ej fig7b psql -X -w -h $IP -U res_respaldo -d $B -c "SELECT 1"
ej fig7b psql -X -w -h $IP -U adm_guia -d $B -c "SELECT 1"
date '+%d/%m/%Y %H:%M:%S'; echo "Guardado en $O"
read -rsp "" _
