# Etapa 2 · 11 · P1 · Direito a proventos, moeda e reconciliação

## Why

PortfolioProfitabilityEngine usa caminhos distintos para eventos manuais e de mercado, tem referência USD 5,72 e corte de 365 dias. O cliente alternativo usa mês ou data para identificar coincidências. A projeção anual replica o total móvel em um caminho.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/etapa-2-api-proventos.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Modelar evento público, parcela e revisão, direito privado com posição elegível na data correta e liquidação ligada ao lançamento. Confirmar datas de anúncio, direito, ex e pagamento separadas, com situação explícita e regras de ajuste por desdobramento.
- Entregar unitário, quantidade de direito, bruto, retenção, outros descontos, líquido, moeda nativa, taxa aplicada, fonte e data. Conferir TotalBrl manual e evitar câmbio duplo. Impedir que taxa ausente vire 1 ou 5,72 observado. Preservar overrides auditáveis.
- Homologar JCP e dividendo no mesmo dia, parcelas, FII, renda internacional, venda posterior, retificação e duplicidade manual. Conciliar por competência e caixa. Fixar janela comum de 12 meses com fuso, limites, ano bissexto e período de cobertura. Separar previsão por metodologia.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- dividends-and-ledger — [Critérios específicos](specs/dividends-and-ledger/spec.md).

## Impact

Pré-requisitos de integração — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)

Entregáveis — livro de direitos e conciliação por parcela. Origem nas fases 1,3. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
