# Etapa 2 · 05 · P0 · Backup verificável, reset e restauração

## Why

ResetPortfolioUseCase captura o snapshot, apaga em lotes de 400 e devolve o backup na resposta. O laço inclui assets, transactions, customProducts, corporateEventOverrides e consolidated. Não inclui priceAlerts ou campos do perfil.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/conta-administracao.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Definir matriz de preservar, restaurar, recalcular e excluir por coleção e campo. Separar reset de carteira, exclusão de conta e backup portátil. Manter frase de confirmação, revalidação do proprietário e prévia da revisão.
- Antes da primeira exclusão persistir backup privado recuperável em partes com manifesto, versão, contagens e checksum. Bloquear sem verificação integral, retenção aprovada e teste de restauração. Planejar alternativa de backup local verificado se armazenamento implicar custo novo.
- Implementar retomada com progresso por coleção, impedimento de escrita conflitante, expiração controlada e restauração em área isolada. Validar patrimônio, transações, produtos, overrides, metas, notas, preferências e alertas conforme matriz, sem importar permissões.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- auth-and-sync — [Critérios específicos](specs/auth-and-sync/spec.md).

## Impact

Pré-requisitos de integração — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [04](../2026-12-29-stage-2-04-operations/tasks.md)

Entregáveis — manifesto de backup e relatório de restauração. Origem nas fases 1,3,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
