# Etapa 2 · 10 · P1 · Séries oficiais, calendários e sincronização incremental

## Why

Já existem B3OfficialMarketDataService, FirestoreSharedMarketRepository, endpoint sync-official e workflow agendado. AdminEndpoints.cs contém uma descoberta limitada a 20 usuários e 2000 operações por usuário. A cobertura efetiva precisa ser medida.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/etapa-2-api-mercado.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Reaproveitar a iniciativa official-market-data-b3-bcb-pipeline 4.2. Inventariar COTAHIST, proventos B3, PTAX, SGS, Tesouro e CVM por disponibilidade, permissão de uso, granularidade, calendário, retenção e fonte alternativa. Separar fechamento bruto e ajustado.
- Substituir a dependência de amostra silenciosa por universo autorizado, deduplicado e paginado sem publicar vínculos de usuários. Ingerir por fonte e intervalo, registrar marca de progresso, revisar janela recente, tratar correção retroativa e invalidar apenas dependentes.
- Testar 21 proprietários e 2001 operações sintéticas, feriado, ano incompleto, série revisada, limite de 250 eventos, execução repetida e falha no meio de uma página. Comparar amostra pública congelada com finbr e fonte primária, identificando fontes compartilhadas e diferenças de data.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- dados-de-mercado-public-and-dumps — [Critérios específicos](specs/dados-de-mercado-public-and-dumps/spec.md).

## Impact

Pré-requisitos de integração — [09](../2026-12-29-stage-2-09-market-identity/tasks.md)

Entregáveis — manifesto de ingestão e relatório de comparação. Origem nas fases 2,3. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
