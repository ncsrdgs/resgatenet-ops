#!/bin/sh
# Roda uma vez: cria as credenciais a partir do .env, importa e publica os workflows.
set -e
MARK=/home/node/.n8n/.resgatenet-ok
[ -f "$MARK" ] && { echo "já importado"; exit 0; }
node /scripts/render.js /tmp/seed
n8n import:credentials --input=/tmp/seed/credentials.json
n8n import:workflow --separate --input=/tmp/seed/workflows
for id in rgnMcpServer0001 rgnAgente0000001 rgnDemoFalha0001; do n8n publish:workflow --id=$id; done
rm -rf /tmp/seed
touch "$MARK"
echo "importação concluída"
