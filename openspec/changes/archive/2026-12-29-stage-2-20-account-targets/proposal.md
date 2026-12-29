# Etapa 2 · 20 · P1 · Metas, notas, alertas e estado de sincronização

## Why

UpdateClassTargetsUseCase valida itens sem soma final equivalente ao cliente, que tolera 0,05 pp. cerradoNotes tem escrita no perfil e leitura local. O login e a saúde da API não garantem sincronização completa.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/risco-metas.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Homologar unidade inteira de precisão, arredondamento, tolerância e distribuição de resíduo. Validar valores finitos e não negativos, chaves aceitas e soma após arredondar. Retornar mapa confirmado com versão e exigir precondição em edição simultânea.
- Sincronizar notas por conta e instrumento com migração explícita do legado. Definir fonte por campo para alertas, preferências e metas, inclusive meta FIRE. Distinguir restaurar notas de restaurar metas e impedir que salvar escala reverta o tema.
- Expor versão do livro e projeção, último recálculo, estado de preferências e pendências por serviço. Testar 99,94/99,95/100/100,05/100,06, sobrescrita concorrente, troca de conta, modo offline, falha parcial e login em segundo dispositivo simulado.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- auth-and-sync — [Critérios específicos](specs/auth-and-sync/spec.md).

## Impact

Pré-requisitos de integração — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [04](../2026-12-29-stage-2-04-operations/tasks.md), [09](../2026-12-29-stage-2-09-market-identity/tasks.md)

Entregáveis — tabela de precisão e histórico de versões por campo. Origem nas fases 3,4,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
