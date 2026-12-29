# Etapa 2 · 15 · P1 · Apuração por exercício e conciliação com informes

## Why

A simulação atual não garante fechamento por instituição, custo fiscal histórico, modalidade, retenção e créditos por exercício. A carteira atual não demonstra sozinha a posição em 31/12.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/imposto-de-renda.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Definir contrato para data e hora, intermediário, nota, execução, modalidade, mercado, taxas rateadas, origem cambial, residência e identificadores. Reconstruir posição em 31/12 incluindo transferências, amortizações, eventos societários, posição encerrada e saldos de abertura.
- Implementar somente regras revisadas da 08 com vigência. Segregar operações comuns e day trade, IRRF, créditos, mínimos, vencimentos, prejuízos anteriores, compensações e pagamentos. Separar rendimentos por natureza, fonte pagadora, emissor e instituição.
- Homologar com informes sintéticos independentes de ações, FIIs, ETFs, BDRs, previdência, renda fixa, exterior e cripto. Reconciliar saldos inicial e final, resumo, memória, cópia e CSV. Verificar máscara e impedir atribuir formato oficial ao CSV sem validação.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- explore-fire-and-tax — [Critérios específicos](specs/explore-fire-and-tax/spec.md).

## Impact

Pré-requisitos de integração — [08](../2026-12-29-stage-2-08-tax-guardrails/tasks.md), [11](../2026-12-29-stage-2-11-income-events/tasks.md), [12](../2026-12-29-stage-2-12-ledger-queries/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md)

Entregáveis — memória de apuração, informes sintéticos e CSV esperado. Origem nas fases 3,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
