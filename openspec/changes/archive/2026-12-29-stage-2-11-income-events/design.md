# Etapa 2 · 11 · P1 · Direito a proventos, moeda e reconciliação

## Context

PortfolioProfitabilityEngine usa caminhos distintos para eventos manuais e de mercado, tem referência USD 5,72 e corte de 365 dias. O cliente alternativo usa mês ou data para identificar coincidências. A projeção anual replica o total móvel em um caminho.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/dividends-and-ledger/spec.md)

## Goals / Non-Goals

O consolidado deve ligar cada pagamento ao direito, à sua base monetária e à eventual contraparte manual, sem deduplicar apenas por data ou ticker.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Modelar evento público, parcela e revisão, direito privado com posição elegível na data correta e liquidação ligada ao lançamento. Confirmar datas de anúncio, direito, ex e pagamento separadas, com situação explícita e regras de ajuste por desdobramento.

Entregar unitário, quantidade de direito, bruto, retenção, outros descontos, líquido, moeda nativa, taxa aplicada, fonte e data. Conferir TotalBrl manual e evitar câmbio duplo. Impedir que taxa ausente vire 1 ou 5,72 observado. Preservar overrides auditáveis.

### Exemplo de aceitação

Preparar massa independente com 10 unidades na data de direito, zero no pagamento, duas parcelas, um lançamento manual e FX ausente. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| um ativo foi vendido após a data de direito e recebeu duas parcelas em datas distintas | cada parcela mantém a quantidade histórica correta e não reaparece se já vinculada ao extrato |
| a data de pagamento ou o câmbio de evento internacional está ausente | o evento não vira pagamento confirmado por data ex e o total em reais sinaliza cobertura incompleta |

## Risks / Trade-offs

Homologar JCP e dividendo no mesmo dia, parcelas, FII, renda internacional, venda posterior, retificação e duplicidade manual. Conciliar por competência e caixa. Fixar janela comum de 12 meses com fuso, limites, ano bissexto e período de cobertura. Separar previsão por metodologia.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)

Comparar por evento em paralelo, mantendo lançamentos manuais intactos. Desligar a leitura nova sem apagar vínculos e não reativar bruto sem cobertura.

Desbloqueia — [12](../2026-12-29-stage-2-12-ledger-queries/tasks.md), [14](../2026-12-29-stage-2-14-portfolio-returns/tasks.md), [15](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md), [22](../2026-12-29-stage-2-22-fire-assumptions/tasks.md)

## Decisão implementada

O resumo privado mantém direitos por parcela e revisão separados das entradas de caixa. [Semântica e exemplos](conciliacao.md) · [Impacto e limitações](evidencias.md).
