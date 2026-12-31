#!/bin/sh
# Cria/completa o .env e sobe o projeto. Uso: sh iniciar.sh
set -e
cd "$(dirname "$0")"
command -v docker >/dev/null || { echo "Comando docker não encontrado. Abra o Docker Desktop e um novo Terminal."; exit 1; }
[ -f .env ] || cp env.example .env
chmod 600 .env

get() { grep "^$1=" .env | head -n 1 | cut -d= -f2-; }
put() {
  { grep -v "^$1=" .env || true; printf '%s=%s\n' "$1" "$2"; } > .env.novo
  cat .env.novo > .env
  rm .env.novo
}
ask() { # nome, pergunta
  [ -n "$(get "$1")" ] && return 0
  printf '%s (a digitação fica oculta): ' "$2"
  stty -echo 2>/dev/null || true
  read -r v || true
  stty echo 2>/dev/null || true
  echo
  [ -z "$v" ] || put "$1" "$v"
}

for k in POSTGRES_PASSWORD N8N_ENCRYPTION_KEY MCP_TOKEN; do
  [ -n "$(get $k)" ] || put $k "$(openssl rand -hex 24)"
done
ask TELEGRAM_BOT_TOKEN "Token do bot (@BotFather)"
ask TELEGRAM_CHAT_ID "Seu chat ID do Telegram"
ask GEMINI_API_KEY "Chave do Gemini (Google AI Studio)"
ask TUNNEL_TOKEN "Token do tunnel da Cloudflare (Enter se ainda não tiver)"
for k in TELEGRAM_BOT_TOKEN TELEGRAM_CHAT_ID GEMINI_API_KEY; do
  [ -n "$(get $k)" ] || { echo "Falta $k. Rode de novo."; exit 1; }
done
if [ -z "$(get TUNNEL_TOKEN)" ] || [ "$(get TUNNEL_TOKEN)" = pendente ]; then
  put TUNNEL_TOKEN pendente
  put PUBLIC_URL http://localhost:5678/
  echo "Sem tunnel: o n8n abre, mas o Telegram ainda não funciona."
elif [ -z "$(get PUBLIC_URL)" ] || [ "$(get PUBLIC_URL)" = http://localhost:5678/ ]; then
  printf 'URL pública do tunnel (ex.: https://resgate.seudominio.com/): '
  read -r u
  put PUBLIC_URL "$u"
fi

docker compose up -d
docker compose ps -a
echo "Abra http://localhost:5678"
