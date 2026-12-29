# Etapa 2 · 15 · P1 · Apuração por exercício e conciliação com informes

## Context

A simulação atual não garante fechamento por instituição, custo fiscal histórico, modalidade, retenção e créditos por exercício. A carteira atual não demonstra sozinha a posição em 31/12.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/explore-fire-and-tax/spec.md)

## Goals / Non-Goals

O relatório por exercício deve reconciliar operações, créditos, custos e informes por produto e instituição, mantendo incertezas fora de resultados conclusivos.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Definir contrato para data e hora, intermediário, nota, execução, modalidade, mercado, taxas rateadas, origem cambial, residência e identificadores. Reconstruir posição em 31/12 incluindo transferências, amortizações, eventos societários, posição encerrada e saldos de abertura.

Implementar somente regras revisadas da 08 com vigência. Segregar operações comuns e day trade, IRRF, créditos, mínimos, vencimentos, prejuízos anteriores, compensações e pagamentos. Separar rendimentos por natureza, fonte pagadora, emissor e instituição.

### Exemplo de aceitação

Preparar massa independente com duas corretoras, operações intradiárias, transferência entre elas, retenção e posição encerrada. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| o exercício possui duas instituições, operações no mesmo dia e posição encerrada antes de dezembro | a memória explica cada parcela e conserva os documentos de origem e as regras vigentes sem inferir a partir da posição atual |
| faltam histórico, classificação ou regra homologada | o item fica pendente com motivo e não contamina o imposto de outro regime nem indica valor pagável indevido |

## Risks / Trade-offs

Homologar com informes sintéticos independentes de ações, FIIs, ETFs, BDRs, previdência, renda fixa, exterior e cripto. Reconciliar saldos inicial e final, resumo, memória, cópia e CSV. Verificar máscara e impedir atribuir formato oficial ao CSV sem validação.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [08](../2026-12-29-stage-2-08-tax-guardrails/tasks.md), [11](../2026-12-29-stage-2-11-income-events/tasks.md), [12](../2026-12-29-stage-2-12-ledger-queries/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md)

Habilitar por exercício e produto. Reverter a versão de cálculo preservando informes e dados declarados. Manter as proteções da 08.

Desbloqueia — [23](../2026-12-29-stage-2-23-acceptance/tasks.md)

## Entrada da 08

A versão IRPF-08.v1 é somente de conferência. Seguir a [matriz](../2026-12-29-stage-2-08-tax-guardrails/matriz-fiscal.md) e as [lacunas](../2026-12-29-stage-2-08-tax-guardrails/evidencias.md). Não reutilizar status operacional como saldo fiscal, nem habilitar cálculo no cliente. Exigir identificação de contrato, emissor, instituição, CNPJ, IRRF e conciliação do informe antes de liberar cada regra.
