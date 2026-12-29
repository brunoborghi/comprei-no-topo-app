# Etapa 2 · 13 · P1 · Avaliação por classe e produtos personalizados

## Why

A change bff-asset-class-contracts-and-valuation-engines deixou 6.2 aberto. FixedIncomeYieldEngine, TreasuryPriceService e AssetDisplayProfileResolver já existem. Outros Ativos usa referências locais em estimativas.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/conta-administracao.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Validar RDB e CDB por contrato, calendário, composição e indexador, previdência com saldo informado ou curva, Tesouro com PU de resgate e vencimento, ações EUA e BDR com preço, custo e resultado em bases monetárias compatíveis.
- Distinguir atualização manual, saldo observado, estimativa, custo fiscal e valor de mercado. Versionar parâmetros e ajustes de produtos por conta. Validar duplicidade de código, edição, recuperação após erro e períodos sem taxa. Respeitar capacidades do displayProfile.
- Criar casos independentes de planilha sintética para juros, aportes, taxas, resgate parcial e câmbio. Incluir posição com saldo manual legítimo, PU faltante e preço zero. Comparar Visão Geral, Raio-X e Outros Ativos após reconcile sem substituir saldo manual por curva indevida.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- assets-and-custom-curves — [Critérios específicos](specs/assets-and-custom-curves/spec.md).

## Impact

Pré-requisitos de integração — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)

Entregáveis — memória de cálculo por produto e displayProfile. Origem nas fases 3. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
