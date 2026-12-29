# Etapa 2 · 22 · P2 · FIRE, renda histórica e hipóteses de projeção

## Why

FireProjectionService e MagicNumberService usam hipóteses locais. Quantidade atual aplicada a doze meses pode distorcer renda recebida. A meta padrão não equivale necessariamente à meta individual.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/simulador-fire.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Distinguir recebimento histórico, anualização da posição atual, pagamento anunciado e projeção. Alimentar o histórico com a 11 e identificar fonte e data de preço, câmbio e DY. Conferir taxa real, inflação, frequência, horizonte e poder de compra.
- Ler a meta individual confirmada quando disponível e separar edição de cenário de mudança de meta. Manter cenários locais por padrão. Especificar em decisão separada a opção de sincronização versionada e a modelagem de retiradas após aposentadoria.
- Comparar com casos independentes de aporte nulo, taxa zero, inflação, ativo recém-adquirido, histórico parcial, meta já atingida ou não alcançada e arredondamento de unidades. Verificar gráfico, tabela, indicadores e retorno ao cenário sem gravar.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- explore-fire-and-tax — [Critérios específicos](specs/explore-fire-and-tax/spec.md).

## Impact

Pré-requisitos de integração — [11](../2026-12-29-stage-2-11-income-events/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md), [14](../2026-12-29-stage-2-14-portfolio-returns/tasks.md), [20](../2026-12-29-stage-2-20-account-targets/tasks.md)

Entregáveis — memória dos cenários e registro de decisão de persistência. Origem nas fases 3,4. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
