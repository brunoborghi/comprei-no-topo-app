# Etapa 2 · 21 · P2 · Risco, correlações e sensibilidade a juros

## Why

RiskCerradoService opera com históricos resumidos, correlação local por classe e duração presumida para a renda fixa. A indicação de estimativa na interface não substitui série observada.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/risco-metas.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Definir retornos ajustados, calendário comum, IBOV, taxa livre de risco, frequência, anualização, amostra mínima, janela e política para divisões por zero. Documentar fórmula e fonte por métrica, distinguindo risco por instrumento e carteira.
- Calcular volatilidade, Sharpe, beta e correlação com datas comuns, tamanho amostral, revisão e cobertura. Reusar séries por janela e medir custo de matriz quadrática. Evitar matriz materializada por combinação arbitrária de filtros.
- Fornecer indexador, vencimento, duração e sensibilidade por vértice quando disponíveis. Testar série constante, lacuna, calendário desencontrado, exposição parcial, cenário de choque e ausência de histórico. Conferir oráculo independente e ausência de escrita em simulação.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- risk-and-cerrado — [Critérios específicos](specs/risk-and-cerrado/spec.md).

## Impact

Pré-requisitos de integração — [10](../2026-12-29-stage-2-10-official-series/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md), [14](../2026-12-29-stage-2-14-portfolio-returns/tasks.md)

Entregáveis — matriz de amostras e memória por indicador. Origem nas fases 3,4. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
