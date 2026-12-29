# Etapa 2 · 22 · P2 · FIRE, renda histórica e hipóteses de projeção

## Context

FireProjectionService e MagicNumberService usam hipóteses locais. Quantidade atual aplicada a doze meses pode distorcer renda recebida. A meta padrão não equivale necessariamente à meta individual.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/explore-fire-and-tax/spec.md)

## Goals / Non-Goals

A projeção deve separar hipóteses locais, metas persistidas, renda observada e extrapolada sem gravar parâmetros por mera simulação.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Distinguir recebimento histórico, anualização da posição atual, pagamento anunciado e projeção. Alimentar o histórico com a 11 e identificar fonte e data de preço, câmbio e DY. Conferir taxa real, inflação, frequência, horizonte e poder de compra.

Ler a meta individual confirmada quando disponível e separar edição de cenário de mudança de meta. Manter cenários locais por padrão. Especificar em decisão separada a opção de sincronização versionada e a modelagem de retiradas após aposentadoria.

### Exemplo de aceitação

Preparar massa independente com posição aberta no último mês, meta individual diferente do padrão e taxa real nula. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| uma compra ocorreu no fim da janela de doze meses | renda recebida reflete o direito histórico e qualquer extrapolação com posição atual é identificada |
| a pessoa muda premissas locais ou não há taxa verificável | a meta da carteira não é alterada e o resultado mostra a hipótese ou indisponibilidade correspondente |

## Risks / Trade-offs

Comparar com casos independentes de aporte nulo, taxa zero, inflação, ativo recém-adquirido, histórico parcial, meta já atingida ou não alcançada e arredondamento de unidades. Verificar gráfico, tabela, indicadores e retorno ao cenário sem gravar.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [11](../2026-12-29-stage-2-11-income-events/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md), [14](../2026-12-29-stage-2-14-portfolio-returns/tasks.md), [20](../2026-12-29-stage-2-20-account-targets/tasks.md)

Reverter o leitor de projeção preservando premissas locais. Não criar coleção de cenários ou motor pós-aposentadoria sem decisão registrada.

Desbloqueia — [23](../2026-12-29-stage-2-23-acceptance/tasks.md)
