# Etapa 2 · 17 · P1 · Fundamentos, Comparador e indicadores por classe

## Why

DadosDeMercadoService.GetCvmFinancialsAsync e referências usam ROE vezes 0,78 em caminhos de ROIC. O Flutter já restringe referências. O catálogo não demonstra disponibilidade por campo para todos os emissores.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/etapa-2-api-mercado.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Definir matriz de P/L, P/VP, LPA, VPA, EV/EBITDA, ROE, ROIC, DY, margem, endividamento, vacância e cap rate com fórmula, denominador, moeda, escala, classe e vigência. Separar dados de emissor e preços por papel.
- Remover aproximação de ROIC do observado. Exigir seis exercícios consecutivos para CAGR de cinco anos com política para base não positiva. Distinguir volume de sessão, liquidez média, extremos de 52 semanas e retornos por período. Beta e volatilidade só com série verificável.
- Avaliar consulta em lote por IDs e revisão para evitar uma chamada por célula. Testar PETR3 e PETR4, FII e ETF com DRE retificada, referência, dado ausente, zero e negativo. Comparar Buscador, Comparador, Raio-X, score, checklist e contexto enviado à IA.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- explore-fire-and-tax — [Critérios específicos](specs/explore-fire-and-tax/spec.md).

## Impact

Pré-requisitos de integração — [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md), [16](../2026-12-29-stage-2-16-market-catalog/tasks.md)

Entregáveis — dicionário de indicadores e comparação entre consumidores. Origem nas fases 2,3. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
