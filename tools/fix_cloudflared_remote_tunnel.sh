#!/usr/bin/env bash
set -Eeuo pipefail

TOKEN_FILE="${TOKEN_FILE:-/etc/cloudflared/token}"
API_HEALTH_URL="${API_HEALTH_URL:-http://127.0.0.1:8787/health}"

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

if [[ "${EUID}" -ne 0 ]]; then
  fail "Ejecutar como root: sudo bash $0"
fi

command -v cloudflared >/dev/null 2>&1 || fail "cloudflared no esta instalado"
command -v systemctl >/dev/null 2>&1 || fail "systemctl no disponible"
command -v curl >/dev/null 2>&1 || fail "curl no disponible"

[[ -f "$TOKEN_FILE" ]] || fail "Falta $TOKEN_FILE"
chmod 600 "$TOKEN_FILE"

TOKEN="$(tr -d '\r\n' < "$TOKEN_FILE")"
[[ -n "$TOKEN" ]] || fail "El archivo de token esta vacio"
[[ "$TOKEN" == eyJ* ]] || fail "El contenido de $TOKEN_FILE no parece un token de Cloudflare Tunnel"

echo "[1/7] Deteniendo servicio cloudflared roto si existe..."
systemctl stop cloudflared 2>/dev/null || true

echo "[2/7] Eliminando instalacion systemd anterior de cloudflared..."
cloudflared service uninstall >/dev/null 2>&1 || true
rm -f /etc/systemd/system/cloudflared.service
systemctl daemon-reload
systemctl reset-failed cloudflared 2>/dev/null || true

echo "[3/7] Instalando servicio oficial para tunnel remoto..."
cloudflared service install "$TOKEN" >/dev/null
unset TOKEN

echo "[4/7] Habilitando y arrancando cloudflared..."
systemctl daemon-reload
systemctl enable cloudflared >/dev/null 2>&1 || true
systemctl restart cloudflared
sleep 4

echo "[5/7] Estado cloudflared..."
if ! systemctl is-active --quiet cloudflared; then
  echo "--- STATUS ---" >&2
  systemctl --no-pager --full status cloudflared >&2 || true
  echo "--- LOG ---" >&2
  journalctl -u cloudflared -n 40 --no-pager >&2 || true
  fail "cloudflared no quedo activo"
fi
systemctl is-active cloudflared

echo "[6/7] Comprobando API local Xuper VPN..."
HEALTH="$(curl -fsS --max-time 5 "$API_HEALTH_URL")" || fail "La API local no responde en $API_HEALTH_URL"
echo "$HEALTH"

echo "[7/7] Verificacion final..."
echo "CLOUDFLARED_OK"
echo "API_LOCAL_OK"
echo "Ahora verificar en Cloudflare Dashboard que el tunnel tenga >= 1 Active replica / Healthy."
