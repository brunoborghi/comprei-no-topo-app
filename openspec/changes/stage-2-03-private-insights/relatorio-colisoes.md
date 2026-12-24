# Relatório de colisões · 23/12/2026

Os cenários iniciais foram reconstruídos pelas expressões de chave no código anterior. Não há evidência de leitura indevida em produção. As respostas observadas são de um HttpMessageHandler sintético. Nenhuma carteira real foi utilizada.

| Caso | Oráculo independente | Resultado observado |
|---|---|---|
| A com alocação 90 e B com 10 | AAA3, BBB3, CCC3, DDD3, EEE3 e FFF3 mais a mesma primeira notícia produziam o mesmo identificador durante 10 minutos. A resposta de B deve conter somente B | 2 solicitações, cached false e zero entradas. Repetido via HTTP com A no alias e B em v1 |
| DRE 2024 com preço 10,01 e DRE 2025 com 10,02 | TEST3 com preço de uma casa decimal dava 10,0 nos dois casos durante 15 minutos | Gerações 1 e 2 distintas. Terceira sem DRE com insufficientData verdadeiro |
| Importação duplicada | Não reaproveitar arquivo. Um título normal permitido e três sentinelas privadas de arquivo, aba e célula | 2 chamadas. Título permitido presente, sentinelas, e-mail e número longo ausentes. Nome da aba recuperado na resposta |
| Falha após sucesso | Repetir a solicitação com a chave de serviço ausente deve falhar sem servir a geração anterior | 503 sem nova chamada. Erro HTTP do provedor não ecoou conteúdo privado |
| Troca de contexto | Resultado anterior não deve aparecer na sessão seguinte | Bloc anterior sem briefing publicado. Cliente Web cancela a entrega e não reenvia a solicitação com a credencial seguinte |

## Custo incremental

Para duas solicitações válidas que colidiam, a política anterior poderia gerar uma chamada e um acerto incorreto. A nova política gera duas chamadas em condições de sucesso na primeira tentativa. O mesmo vale para repetições legítimas. A aplicação mantém limites de requisição, cooldown e fallback. Falhas transitórias podem elevar o número de tentativas. Não se contratou nova infraestrutura ou cota. Nenhuma estimativa de preço ou economia mensal foi inferida dos testes.

Não adicionar cache por ticker, arredondamento, conta isolada ou prefixo. Uma futura proposta de reúso requer benefício medido, segregação por titular, ciclo de sessão, versão do prompt, modelo, conjunto de dados e contexto efetivo completo. A alternativa empregada nesta entrega é manter o reúso privado desligado.
