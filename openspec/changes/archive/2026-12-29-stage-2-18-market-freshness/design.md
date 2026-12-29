# Etapa 2 · 18 · P1 · Cotações, macroeconomia, Focus, Tesouro e fluxo

## Context

BuildReferenceMacro, BuildReferenceTreasury e BuildReferenceInvestorFlow podem gerar referências em resposta recente. O feed de preços tem limite de 35 símbolos. O cliente pode confundir horário da consulta com negociação.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/live-market-and-news-focus/spec.md)

## Goals / Non-Goals

Cada série deve informar sua própria origem e referência temporal e distinguir estimativa, negociação, observação e coleta.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Entregar em quotes e candles instante negociado, fuso, sessão, fechamento de referência, moeda, fonte e horário de coleta. Separar última cotação de vela selecionada. Preservar variação nula, zero real e mudança desde o início da série.

Em macro identificar origem por indicador e vértice, frequência, data de publicação e revisão. Em Focus retornar anos dinâmicos e histórico semanal por indicador e ano, substituindo horizontes fixos 2026–2029. Distinguir curva observada de taxa presumida.

### Exemplo de aceitação

Preparar massa independente com índice sem fechamento anterior, Focus com novo ano e curva apenas parcialmente atualizada. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| uma única série foi atualizada e as outras usam referência ou estão vencidas | o carimbo recente só vale para a série correspondente e nenhuma referência vira cotação operacional |
| faltam preços de comparação ou dois intervalos têm frequências incompatíveis | a variação fica indisponível sem inventar zero, enquanto uma variação medida de zero é mantida |

## Risks / Trade-offs

Homologar Tesouro por vencimento e natureza do preço, Fluxo com períodos de mesma frequência e total conciliado. Testar janela anterior incompleta, fallback, pregão fechado, preço sem horário, lote de 36 e 71 ativos e troca rápida de intervalo.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)

Reverter por adaptador, servir a última observação válida identificada e bloquear preço operacional sem origem.

Desbloqueia — [23](../2026-12-29-stage-2-23-acceptance/tasks.md)
