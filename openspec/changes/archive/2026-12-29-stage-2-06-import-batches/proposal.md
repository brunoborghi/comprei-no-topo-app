# Etapa 2 · 06 · P0 · Importação retomável e conflitos explícitos

## Why

ImportPortfolioUseCase admite até 1000 itens, gera IDs e deduplica. O repositório confirma blocos de 400 antes de ativos e resumo. A UI ensaiou 850 linhas sem garantia de consulta por lote.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/lancamentos-arquivos.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Definir manifesto de importação com versão de layout, identificadores de linha e lote, posição original, contagens e resultado. Separar identidade técnica de duplicidade econômica. Propor modo de revisão sem efeito e vínculo com revisão da carteira.
- Confirmar linhas e progresso juntos, resolver conflito por decisão explícita e impedir reprocessamento de lote anterior. Diferenciar ignorados, rejeitados, confirmados e não enviados. Validar arquivo adulterado, planilhas múltiplas, datas, separadores, moedas, sinais e taxas.
- Integrar resposta e recuperação no SmartImportBloc e conferir CSV, XLSX, JSON e exportação com totais do extrato. Distinguir importação de operações e restauração integral da 05. Cobrir interrupção antes e depois do commit e cancelamento sem reenvio.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- ai-and-smart-import-export — [Critérios específicos](specs/ai-and-smart-import-export/spec.md).

## Impact

Pré-requisitos de integração — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [04](../2026-12-29-stage-2-04-operations/tasks.md)

Entregáveis — relatório de conflito por linha e recibos por lote. Origem nas fases 1,3,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
