CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS exec_log (
  id serial PRIMARY KEY,
  criado_em timestamptz NOT NULL DEFAULT now(),
  origem text, workflow_id text, workflow_nome text, erro text, entrada text,
  status text NOT NULL,               -- em_andamento | sucesso | sem_base | erro
  tempo_de_processamento_ms integer,  -- até o diagnóstico, sem espera humana
  severidade text,
  causa_raiz text, acao text, resumo text,
  fonte_rag_utilizada text,
  score_rag numeric,
  aprovacao_humana text,              -- Aprovado | Recusado | Não exigido
  feedback_humano text                -- util | nao_util | sem_resposta
);

CREATE TABLE IF NOT EXISTS incidentes (
  id serial PRIMARY KEY,
  criado_em timestamptz NOT NULL DEFAULT now(),
  resumo text NOT NULL,
  severidade text NOT NULL CHECK (severidade IN ('Baixa','Média','Alta','Crítica'))
);

CREATE OR REPLACE VIEW indicadores AS
SELECT
  count(*) AS execucoes,
  count(*) FILTER (WHERE status='sucesso') AS sucessos,
  count(*) FILTER (WHERE status='erro') AS falhas,
  count(*) FILTER (WHERE status='sem_base') AS sem_base,
  round(100.0 * count(*) FILTER (WHERE status='sucesso') / nullif(count(*),0), 1) AS taxa_sucesso_pct,
  round(avg(tempo_de_processamento_ms)) AS tempo_medio_ms,
  round(avg(score_rag), 3) AS score_rag_medio,
  count(*) FILTER (WHERE aprovacao_humana='Aprovado') AS aprovados,
  count(*) FILTER (WHERE aprovacao_humana='Recusado') AS recusados,
  round(100.0 * count(*) FILTER (WHERE feedback_humano='util')
        / nullif(count(*) FILTER (WHERE feedback_humano IN ('util','nao_util')),0), 1) AS utilidade_pct
FROM exec_log;
