# ResgateNet Ops

Central de monitoramento de automações low-code. Quando um workflow falha, ou alguém pergunta no Telegram, um agente busca o runbook (RAG), consulta logs e a saúde das APIs (MCP), classifica a severidade, recomenda a ação e pede aprovação humana antes de abrir o incidente.

## Arquitetura

```mermaid
flowchart LR
  A[Telegram / Error Trigger] --> B[Registro] --> C[RAG pgvector] --> D{Base suficiente?}
  D -- não --> E[Escala para humano]
  D -- sim --> F[Agente Gemini + tools MCP] --> G[Diagnóstico] --> H{Ação?}
  H -- sim --> I[Aprovar / Recusar] --> J[Incidente via MCP] --> K[Feedback]
  H -- não --> K
```

| Workflow | Função | Nós principais |
|---|---|---|
| 01 Ingestão RAG | Indexa `runbooks/` | Ler arquivos, chunking (900/120), embeddings Gemini, PGVector |
| 02 MCP Server | Expõe `get_execution_logs`, `check_service_health`, `create_incident_ticket` | MCP Server Trigger com Bearer |
| 03 Agente | Diagnóstico, aprovação e métricas | Telegram Trigger, Error Trigger, PGVector, AI Agent, MCP Client, Send and Wait |
| 04 Demo | Falha real para demonstrar | Webhook e chamada à OpenWeather sem chave (401) |

Tecnologias: n8n 2.50, PostgreSQL 16 com pgvector, Gemini (chat e embeddings), Telegram, MCP, Docker, Cloudflare Tunnel.

## Como rodar

1. Instale o Docker Desktop.
2. No Telegram, crie um bot com o @BotFather. Envie uma mensagem a ele e pegue seu chat ID (por exemplo, com o @userinfobot). Use conversa privada.
3. Gere a chave no Google AI Studio.
4. Os botões de aprovação exigem um endereço público. Com domínio: no Cloudflare Zero Trust, crie um tunnel, copie o token e aponte um hostname para `http://n8n:5678`. Sem domínio: digite `pendente` no token e, após o passo 5, rode `sh sem-dominio.sh` (endereço temporário `*.trycloudflare.com`; rode de novo se o Docker reiniciar).
5. Rode `sh iniciar.sh`: ele cria o `.env`, pede as chaves e sobe os containers.
6. Abra http://localhost:5678 e crie a conta de administrador com senha forte.
7. Abra o workflow 01 e clique em **Execute workflow**.

Credenciais, workflows e publicação são importados automaticamente na primeira subida. Para reimportar após mudar o `.env`: `docker compose down -v && docker compose up -d` (apaga os dados).

## Testes

| Entrada | Saída esperada |
|---|---|
| `curl http://localhost:5678/webhook/demo-falha` | Diagnóstico do 401 no Telegram, botões de aprovação, incidente gravado |
| Mensagem: "Gemini retornando 429 na triagem" | Diagnóstico citando o runbook do Gemini |
| Mensagem sobre assunto sem runbook | Aviso de informação insuficiente |

O Error Trigger só dispara em execução de produção: o botão de execução manual não serve para a demonstração.

## Evidências

Execuções reais de 31/12/2026.

| Entrada | Saída obtida |
|---|---|
| `curl` no webhook `demo-falha` | Severidade Alta, causa 401 na OpenWeather, aprovação, incidente via MCP e feedback "Útil" (3m9s, incluindo a espera pela aprovação) |
| "O gemini tá retornando 49 na triagem" | Severidade Crítica, 49 interpretado como provável 429, ação de retry com backoff (similaridade 0,70) |
| "A impressora do financeiro não tá imprimindo" | Com limiar 0,55 passou no filtro (0,587) e foi classificada como fora de escopo; o limiar subiu para 0,65 |
| A mesma pergunta, com limiar 0,65 | "Informação insuficiente" (similaridade 0,586), escalada para análise humana, sem chamar o agente |

![Diagnóstico da falha 401](evidencias/01-diagnostico-falha-401.png)
![Aprovação e feedback](evidencias/02-aprovacao-e-feedback.png)
![Pergunta sobre o Gemini](evidencias/03-gemini-429.png)
![Fora do escopo antes do ajuste](evidencias/04-fora-do-escopo-limiar-055.png)
![Informação insuficiente](evidencias/11-informacao-insuficiente.png)
![Workflow do agente](evidencias/05-n8n-agente.jpg)
![Execução com aprovação](evidencias/06-n8n-execucao-falha-aprovada.jpg)
![Ingestão RAG](evidencias/07-n8n-ingestao-rag.jpg)
![MCP Server](evidencias/08-n8n-mcp-server.jpg)
![Demo de falha](evidencias/09-n8n-demo-falha.jpg)

## Indicadores

```
docker compose exec db psql -U resgatenet -d resgatenet -c "select * from indicadores;"
```

Sucessos, falhas, casos sem base, taxa de sucesso, tempo médio até o diagnóstico, similaridade média do RAG, aprovações, recusas e percentual de respostas úteis.

Resultado em 31/12/2026, sobre uma amostra pequena (4 execuções):

| Execuções | Sucessos | Falhas | Sem base | Taxa de sucesso | Tempo médio até o diagnóstico | Similaridade média | Aprovados | Recusados | Úteis |
|---|---|---|---|---|---|---|---|---|---|
| 4 | 4 | 0 | 0 | 100% | 10,8 s | 0,732 | 2 | 0 | 100% |

![Indicadores](evidencias/10-indicadores.png)

O limiar de similaridade está no nó **Montar contexto** (0,65). Calibre com perguntas dentro e fora dos runbooks.

## Segurança

- Segredos ficam só no `.env`, fora do Git. Os JSONs exportados não contêm chaves.
- O bot aceita mensagens apenas do chat ID configurado.
- Logs e mensagens são tratados como dados, contra prompt injection. O agente só tem ferramentas de leitura; a escrita exige aprovação.
- O MCP Server exige token, e o health check aceita apenas uma lista fixa de serviços.
- O tunnel expõe o n8n à internet: use senha forte e 2FA.
- Os links de aprovação dão poder de aprovar a quem os tiver: não encaminhe as mensagens.
