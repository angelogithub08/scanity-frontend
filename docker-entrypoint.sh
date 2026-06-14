#!/bin/sh
set -e

# ============================================
# Substituição de env vars em runtime
# ============================================
# O Quasar/Vite embuta as variáveis VITE_* durante o build.
# Para permitir configuração em runtime sem rebuild,
# substituímos os placeholders nos arquivos JS gerados.

RUNTIME_JS_DIR="/usr/share/nginx/html/assets"

if [ -d "$RUNTIME_JS_DIR" ]; then
  # VITE_API_URI
  if [ -n "$VITE_API_URI" ]; then
    echo "Substituindo VITE_API_URI para: $VITE_API_URI"
    # Substitui tanto localhost:3001 (antigo default) quanto localhost:3000 (fallback do axios.ts)
    find "$RUNTIME_JS_DIR" -type f -name '*.js' -exec \
      sed -i "s|http://localhost:3000|$VITE_API_URI|g; s|http://localhost:3001|$VITE_API_URI|g" {} +
  fi

  # VITE_CLIENT_URI
  if [ -n "$VITE_CLIENT_URI" ]; then
    echo "Substituindo VITE_CLIENT_URI para: $VITE_CLIENT_URI"
    find "$RUNTIME_JS_DIR" -type f -name '*.js' -exec \
      sed -i "s|VITE_CLIENT_URI__PLACEHOLDER__|$VITE_CLIENT_URI|g" {} +
  fi
fi

# Executa o comando principal (nginx)
exec "$@"
