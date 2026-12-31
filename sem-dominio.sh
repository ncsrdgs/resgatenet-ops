#!/bin/sh
# Sem domínio: cria um túnel temporário (*.trycloudflare.com) e aponta o n8n para ele.
# Rode de novo se o Docker reiniciar, porque o endereço muda. Uso: sh sem-dominio.sh
set -e
cd "$(dirname "$0")"
[ -f .env ] || { echo "Rode antes: sh iniciar.sh"; exit 1; }
docker compose stop tunnel >/dev/null 2>&1 || true
docker rm -f resgate-quick >/dev/null 2>&1 || true
docker run -d --name resgate-quick --network resgatenet-ops_default \
  cloudflare/cloudflared:latest tunnel --no-autoupdate --url http://n8n:5678 >/dev/null
URL=
for i in $(seq 1 30); do
  URL=$(docker logs resgate-quick 2>&1 | grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' | grep -v '//api\.' | head -n 1 || true)
  [ -n "$URL" ] && break
  sleep 2
done
[ -n "$URL" ] || { echo "Não saiu o endereço. Veja: docker logs resgate-quick"; exit 1; }
sed -i.bak "s#^PUBLIC_URL=.*#PUBLIC_URL=$URL/#" .env && rm .env.bak
echo "Aguardando o endereço ficar disponível..."
sleep 20
docker compose up -d n8n
echo "Pronto: $URL"
echo "Para desligar o acesso externo: docker rm -f resgate-quick"
