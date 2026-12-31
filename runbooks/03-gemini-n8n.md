# Runbook: Gemini e n8n (triagem ResgateNet)
> Conteúdo de exemplo para o protótipo.

Gemini 429 (rate limit): esperar e reexecutar com retry e backoff; reduzir execuções em paralelo.
Gemini 503: modelo sobrecarregado; retry e, persistindo, triagem manual das ocorrências pendentes.
Gemini 404 de modelo: modelo descontinuado; atualizar o nome do modelo no nó.

n8n: workflow que não dispara costuma estar despublicado. Webhook 404 indica URL de teste usada em produção. Erro de credencial após migrar de servidor indica N8N_ENCRYPTION_KEY diferente.

Severidade: triagem de emergência parada é Crítica.
