#!/usr/bin/env bash
# Pide la contraseña sin mostrarla y desbloquea la cuenta. Uso: ./02_activar_cuenta.sh mariadb|mysql
set -euo pipefail
read -rsp "Contraseña nueva para app_ventas: " CLAVE; echo
[[ "$CLAVE" =~ ^[A-Za-z0-9_.-]{12,}$ ]] || { echo "Usa 12 o más letras, números, _ . -"; exit 1; }
printf "ALTER USER 'app_ventas'@'10.0.2.15' IDENTIFIED BY '%s' ACCOUNT UNLOCK;\n" "$CLAVE" | "$1" -u root -p
