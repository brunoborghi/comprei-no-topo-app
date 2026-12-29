# Etapa 2 · 10 · P1 · Séries oficiais, calendários e sincronização incremental

## Context

Já existem B3OfficialMarketDataService, FirestoreSharedMarketRepository, endpoint sync-official e workflow agendado. Antes da implementação, AdminEndpoints.cs continha uma descoberta limitada a 20 usuários e 2000 operações por usuário. A cobertura efetiva precisa ser medida.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/dados-de-mercado-public-and-dumps/spec.md)

## Goals / Non-Goals

Cada execução da coleta deve publicar apenas partições verificadas e informar cobertura, revisão e lacunas por fonte sem depender de amostra silenciosa de usuários.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Reaproveitar a iniciativa official-market-data-b3-bcb-pipeline 4.2. Inventariar COTAHIST, proventos B3, PTAX, SGS, Tesouro e CVM por disponibilidade, permissão de uso, granularidade, calendário, retenção e fonte alternativa. Separar fechamento bruto e ajustado.

Substituir a dependência de amostra silenciosa por universo autorizado, deduplicado e paginado sem publicar vínculos de usuários. Ingerir por fonte e intervalo, registrar marca de progresso, revisar janela recente, tratar correção retroativa e invalidar apenas dependentes.

### Exemplo de aceitação

Preparar massa independente com três pregões incluindo feriado intermediário, um arquivo retificado e falha no segundo download. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| o mesmo período é carregado duas vezes e uma observação foi retificada | uma nova revisão substitui somente os pontos alterados, preserva histórico da origem e não duplica eventos |
| o arquivo está incompleto ou o provedor indisponível | a última versão íntegra permanece datada e a sincronização informa intervalos pendentes sem publicar sucesso integral |

## Risks / Trade-offs

Testar 21 proprietários e 2001 operações sintéticas, feriado, ano incompleto, série revisada, limite de 250 eventos, execução repetida e falha no meio de uma página. Comparar amostra pública congelada com finbr e fonte primária, identificando fontes compartilhadas e diferenças de data.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [09](../2026-12-29-stage-2-09-market-identity/tasks.md)

Desligar publicação da nova geração e manter o agendador existente sem duplicar jobs. Bloquear gastos adicionais não aprovados.

Desbloqueia — [11](../2026-12-29-stage-2-11-income-events/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md), [17](../2026-12-29-stage-2-17-fundamentals/tasks.md), [18](../2026-12-29-stage-2-18-market-freshness/tasks.md), [19](../2026-12-29-stage-2-19-news-calendar/tasks.md), [21](../2026-12-29-stage-2-21-risk-series/tasks.md)

## Implementação local

[Manifesto de ingestão](manifesto.md) · [Comparação pública](comparacao.md) · [Critérios ainda abertos](evidencias.md)
