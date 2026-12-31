# Runbook: Open-Meteo e OpenCage
> Conteúdo de exemplo para o protótipo.

Open-Meteo não exige chave. Erro 400 indica parâmetro inválido (latitude, longitude ou nome de variável). 5xx ou timeout indica indisponibilidade: repetir com espera crescente.

OpenCage (geocodificação): 401 é chave inválida; 402 é cota diária esgotada; resposta sem resultados indica endereço ambíguo, e a ocorrência deve ir para revisão manual.

Severidade: falha de geocodificação de uma única ocorrência é Média.
