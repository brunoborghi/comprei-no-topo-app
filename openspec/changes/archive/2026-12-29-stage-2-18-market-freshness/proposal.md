# Etapa 2 · 18 · P1 · Cotações, macroeconomia, Focus, Tesouro e fluxo

## Why

BuildReferenceMacro, BuildReferenceTreasury e BuildReferenceInvestorFlow podem gerar referências em resposta recente. O feed de preços tem limite de 35 símbolos. O cliente pode confundir horário da consulta com negociação.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/noticias-calendario.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Entregar em quotes e candles instante negociado, fuso, sessão, fechamento de referência, moeda, fonte e horário de coleta. Separar última cotação de vela selecionada. Preservar variação nula, zero real e mudança desde o início da série.
- Em macro identificar origem por indicador e vértice, frequência, data de publicação e revisão. Em Focus retornar anos dinâmicos e histórico semanal por indicador e ano, substituindo horizontes fixos 2026–2029. Distinguir curva observada de taxa presumida.
- Homologar Tesouro por vencimento e natureza do preço, Fluxo com períodos de mesma frequência e total conciliado. Testar janela anterior incompleta, fallback, pregão fechado, preço sem horário, lote de 36 e 71 ativos e troca rápida de intervalo.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- live-market-and-news-focus — [Critérios específicos](specs/live-market-and-news-focus/spec.md).

## Impact

Pré-requisitos de integração — [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)

Entregáveis — matriz de atualização, frequência e proveniência. Origem nas fases 2,3,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
