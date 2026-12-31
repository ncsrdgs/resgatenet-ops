# Runbook: OpenWeather (alertas climáticos SC)
> Conteúdo de exemplo para o protótipo.

Sintomas: nó HTTP falha no workflow de alerta climático.
- 401 Unauthorized / "Invalid API key": chave ausente, errada ou recém-criada (a ativação pode levar algumas horas). Conferir a credencial no n8n. Não adianta reexecutar sem corrigir.
- 429 Too Many Requests: limite do plano excedido. Aumentar o intervalo do agendamento e aplicar retry com espera.
- 5xx ou timeout: indisponibilidade do provedor. Usar Open-Meteo como fonte alternativa e reexecutar depois.

Severidade: 401 em fluxo de alerta é Alta, porque nenhum alerta é emitido até a correção.
