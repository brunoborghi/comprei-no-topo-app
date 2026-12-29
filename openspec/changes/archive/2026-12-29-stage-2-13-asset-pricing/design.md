# Etapa 2 · 13 · P1 · Avaliação por classe e produtos personalizados

## Context

A change bff-asset-class-contracts-and-valuation-engines deixou 6.2 aberto. FixedIncomeYieldEngine, TreasuryPriceService e AssetDisplayProfileResolver já existem. Outros Ativos usa referências locais em estimativas.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/assets-and-custom-curves/spec.md)

## Goals / Non-Goals

A avaliação deve expor base, moeda, data e método aplicáveis à classe sem substituir ausência por preço fictício ou saldo presumido.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Validar RDB e CDB por contrato, calendário, composição e indexador, previdência com saldo informado ou curva, Tesouro com PU de resgate e vencimento, ações EUA e BDR com preço, custo e resultado em bases monetárias compatíveis.

Distinguir atualização manual, saldo observado, estimativa, custo fiscal e valor de mercado. Versionar parâmetros e ajustes de produtos por conta. Validar duplicidade de código, edição, recuperação após erro e períodos sem taxa. Respeitar capacidades do displayProfile.

### Exemplo de aceitação

Preparar massa independente com previdência com aporte intermediário, CDB em feriado, Tesouro sem PU e posição em USD com duas datas de câmbio. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| um produto tem saldo manual e outra posição da mesma classe usa curva | cada posição explica sua base, data e método e apenas a elegível recebe atualização automática |
| o preço do título não foi publicado ou o custo está em moeda diferente do saldo | a API não substitui preço por custo nem calcula retorno com moedas incompatíveis |

## Risks / Trade-offs

Criar casos independentes de planilha sintética para juros, aportes, taxas, resgate parcial e câmbio. Incluir posição com saldo manual legítimo, PU faltante e preço zero. Comparar Visão Geral, Raio-X e Outros Ativos após reconcile sem substituir saldo manual por curva indevida.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)

Manter histórico de parâmetros, recalcular em projeção sombra e permitir restauração da última avaliação verificada sem regravar o livro.

Desbloqueia — [14](../2026-12-29-stage-2-14-portfolio-returns/tasks.md), [15](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md), [21](../2026-12-29-stage-2-21-risk-series/tasks.md), [22](../2026-12-29-stage-2-22-fire-assumptions/tasks.md)
