# Etapa 2 · 17 · P1 · Fundamentos, Comparador e indicadores por classe

## Context

DadosDeMercadoService.GetCvmFinancialsAsync e referências usam ROE vezes 0,78 em caminhos de ROIC. O Flutter já restringe referências. O catálogo não demonstra disponibilidade por campo para todos os emissores.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/explore-fire-and-tax/spec.md)

## Goals / Non-Goals

O comparador deve expor valores comparáveis por período, classe e unidade, impedindo que referências e substitutos recebam pontuação de dados observados.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Definir matriz de P/L, P/VP, LPA, VPA, EV/EBITDA, ROE, ROIC, DY, margem, endividamento, vacância e cap rate com fórmula, denominador, moeda, escala, classe e vigência. Separar dados de emissor e preços por papel.

Remover aproximação de ROIC do observado. Exigir seis exercícios consecutivos para CAGR de cinco anos com política para base não positiva. Distinguir volume de sessão, liquidez média, extremos de 52 semanas e retornos por período. Beta e volatilidade só com série verificável.

### Exemplo de aceitação

Preparar massa independente com dois papéis do mesmo emissor, ROE observado sem ROIC e DRE de seis anos com um ano duplicado. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| há cinco exercícios ou um ano intermediário ausente | CAGR de cinco anos permanece indisponível e a justificativa acompanha o campo |
| ROIC não foi apurado mas existe ROE ou um múltiplo está ausente | o indicador não é fabricado, não recebe pontos e a interface mantém zero observado distinto de ausência |

## Risks / Trade-offs

Avaliar consulta em lote por IDs e revisão para evitar uma chamada por célula. Testar PETR3 e PETR4, FII e ETF com DRE retificada, referência, dado ausente, zero e negativo. Comparar Buscador, Comparador, Raio-X, score, checklist e contexto enviado à IA.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md), [16](../2026-12-29-stage-2-16-market-catalog/tasks.md)

Desativar campos individualmente se um provedor divergir. Conservar relatório anterior datado sem promover referência a observação.

Desbloqueia — [23](../2026-12-29-stage-2-23-acceptance/tasks.md)
