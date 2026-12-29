# Etapa 2 · 06 · P0 · Importação retomável e conflitos explícitos

## Context

A 02 já consolidava cada POST de forma atômica. A 06 acrescenta recibo e progresso na mesma transação, com lotes de até 400 posições. A rota antiga mantém o limite anterior. Ver [manifesto](manifesto.md) e [evidências](evidencias.md).

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/ai-and-smart-import-export/spec.md)

## Goals / Non-Goals

Uma importação deve informar o estado por lote e linha e preservar confirmações anteriores ao repetir uma execução interrompida.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Definir manifesto de importação com versão de layout, identificadores de linha e lote, posição original, contagens e resultado. Separar identidade técnica de duplicidade econômica. Propor modo de revisão sem efeito e vínculo com revisão da carteira.

Confirmar linhas e progresso juntos, resolver conflito por decisão explícita e impedir reprocessamento de lote anterior. Diferenciar ignorados, rejeitados, confirmados e não enviados. Validar arquivo adulterado, planilhas múltiplas, datas, separadores, moedas, sinais e taxas.

### Exemplo de aceitação

Preparar massa independente com 850 linhas organizadas em 400 + 400 + 50, incluindo lançamentos iguais válidos e linha repetida. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| o segundo lote de 400 em 850 linhas foi confirmado e a resposta se perdeu | o estado recuperado mostra 800 confirmados e só as 50 linhas faltantes são elegíveis para envio |
| a segunda parte falha antes de gravar ou duas operações válidas têm os mesmos valores | 400 confirmações são mantidas no primeiro caso e as operações distintas não são descartadas silenciosamente no segundo |

## Risks / Trade-offs

Integrar resposta e recuperação no SmartImportBloc e conferir CSV, XLSX, JSON e exportação com totais do extrato. Distinguir importação de operações e restauração integral da 05. Cobrir interrupção antes e depois do commit e cancelamento sem reenvio.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [04](../2026-12-29-stage-2-04-operations/tasks.md)

Suspender novos lotes e manter leitura de progresso. Nunca desfazer uma importação por reset da carteira.

Desbloqueia — [23](../2026-12-29-stage-2-23-acceptance/tasks.md)
