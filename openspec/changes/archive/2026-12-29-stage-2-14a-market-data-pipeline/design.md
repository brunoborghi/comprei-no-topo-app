# Operação das fontes oficiais

## Context

[Versão E](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md). A coleta atual usa um corte fixo e não registra a saúde de cada ciclo.

## Decisions

A coleta de Fundos.NET, CVM e RI SHALL preservar a última versão íntegra, identificar mudanças e bloquear promoção automática. As 1.259 linhas são referência posterior ao cálculo. Preservar posição, valor e fórmula originais.

## Risks

Índice incompleto ou indisponível. Nesse caso, o ciclo falha e preserva a versão anterior.

## Rollback

Manter a versão anterior, interromper promoção e reprocessar projeções dependentes após revisão.
