#!/usr/bin/env bash
# Test local de PoC Quix - Cloudflare Workers + Queue + NeonDB
# Oscar Macías

API_URL="http://127.0.0.1:8787/tweet"
PAYLOAD='{"user": "oscar", "content": "Mensaje de prueba desde el script"}'

echo "🚀 Probando endpoint /tweet en $API_URL"
echo "📦 Payload: $PAYLOAD"
echo

# 1️⃣ Ejecutar prueba de API
RESPONSE=$(curl -s -o /tmp/response.json -w "%{http_code}" -X POST \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD" \
  "$API_URL")

if [ "$RESPONSE" -eq 200 ]; then
  echo "✅ Endpoint respondió correctamente"
  cat /tmp/response.json | jq
else
  echo "❌ Error al ejecutar POST /tweet. Código: $RESPONSE"
  cat /tmp/response.json
  exit 1
fi

# 2️⃣ Verificar si se insertó en la base de datos (opcional)
if [ ! -z "$DATABASE_URL" ]; then
  echo
  echo "🧮 Verificando inserción en NeonDB/Postgres..."
  psql "$DATABASE_URL" -c "SELECT user_id, content, created_at FROM tweets ORDER BY created_at DESC LIMIT 3;"
else
  echo "ℹ️ Variable DATABASE_URL no definida. Omitiendo validación de base de datos."
fi

echo
echo "🧠 Test finalizado correctamente ✅"
