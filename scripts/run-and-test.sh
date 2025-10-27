#!/usr/bin/env bash
# 🧠 Quix Backend Challenge - Script de validación completo
# Autor: Oscar Macías

set -e  # Detiene el script si ocurre cualquier error

API_URL="http://127.0.0.1:8787/tweet"
PAYLOAD='{"user": "oscar", "content": "Tweet automático desde run-and-test.sh"}'

echo "=============================================="
echo "🚀 Iniciando validación de la PoC de Quix"
echo "=============================================="
echo

# 1️⃣ Verificar dependencias necesarias
echo "🔍 Verificando dependencias..."
for cmd in node npm npx curl; do
  if ! command -v $cmd &>/dev/null; then
    echo "❌ Falta dependencia: $cmd. Instálala antes de continuar."
    exit 1
  fi
done
echo "✅ Dependencias verificadas."
echo

# 2️⃣ Instalar dependencias del proyecto
echo "📦 Instalando dependencias..."
npm install --silent
echo "✅ Dependencias instaladas."
echo

# 3️⃣ Iniciar el servidor en background
echo "🌀 Iniciando Cloudflare Worker (modo dev)..."
npx wrangler dev > wrangler.log 2>&1 &
WRANGLER_PID=$!
sleep 4  # Esperar a que arranque el servidor

# 4️⃣ Probar endpoint /tweet
echo "📡 Enviando solicitud POST /tweet..."
HTTP_CODE=$(curl -s -o /tmp/response.json -w "%{http_code}" -X POST \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD" \
  "$API_URL")

if [ "$HTTP_CODE" -eq 200 ]; then
  echo "✅ Worker respondió correctamente:"
  cat /tmp/response.json | jq .
else
  echo "❌ Error: el endpoint devolvió código $HTTP_CODE"
  cat /tmp/response.json
  kill $WRANGLER_PID
  exit 1
fi
echo

# 5️⃣ Validar inserción en DB (opcional)
if [ ! -z "$DATABASE_URL" ]; then
  echo "🧮 Verificando inserción en NeonDB/Postgres..."
  psql "$DATABASE_URL" -c "SELECT user_id, content, created_at FROM tweets ORDER BY created_at DESC LIMIT 3;"
else
  echo "ℹ️ No hay DATABASE_URL definida — omitiendo validación DB."
fi
echo

# 6️⃣ Ejecutar test unitarios
echo "🧪 Ejecutando test unitarios..."
npm test --silent
echo "✅ Tests completados."
echo

# 7️⃣ Limpiar y detener el proceso
echo "🧹 Deteniendo Wrangler..."
kill $WRANGLER_PID
sleep 1

echo
echo "🎯 Validación completa ✅"
echo "Ver logs en wrangler.log si deseas revisar la salida del Worker."
echo "=============================================="
