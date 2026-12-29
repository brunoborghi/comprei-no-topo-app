# Etapa 2 · 20 · P1 · Metas, notas, alertas e estado de sincronização

## Context

UpdateClassTargetsUseCase valida itens sem soma final equivalente ao cliente, que tolera 0,05 pp. cerradoNotes tem escrita no perfil e leitura local. O login e a saúde da API não garantem sincronização completa.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/auth-and-sync/spec.md)

## Goals / Non-Goals

A sincronização deve preservar autoria e versão por carteira, aceitar somente alocação válida após arredondar e sinalizar conflitos e falhas parciais.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Homologar unidade inteira de precisão, arredondamento, tolerância e distribuição de resíduo. Validar valores finitos e não negativos, chaves aceitas e soma após arredondar. Retornar mapa confirmado com versão e exigir precondição em edição simultânea.

Sincronizar notas por conta e instrumento com migração explícita do legado. Definir fonte por campo para alertas, preferências e metas, inclusive meta FIRE. Distinguir restaurar notas de restaurar metas e impedir que salvar escala reverta o tema.

### Exemplo de aceitação

Preparar massa independente com duas edições sobre revisão 7, classe desconhecida, nota antiga e dispositivo sem conexão. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| duas sessões editam o mesmo mapa e uma salva com revisão antiga | a segunda recebe conflito com versão atual sem perda silenciosa e a soma inválida não é persistida |
| há login válido e o serviço de preferências falha | a interface distingue acesso, leitura da carteira e última sincronização sem expor nota de outro proprietário |

## Risks / Trade-offs

Expor versão do livro e projeção, último recálculo, estado de preferências e pendências por serviço. Testar 99,94/99,95/100/100,05/100,06, sobrescrita concorrente, troca de conta, modo offline, falha parcial e login em segundo dispositivo simulado.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [04](../2026-12-29-stage-2-04-operations/tasks.md), [09](../2026-12-29-stage-2-09-market-identity/tasks.md)

Manter cache local segmentado por usuário e leitura do legado até provar migração. Nunca substituir notas remotas por cache vazio.

Desbloqueia — [22](../2026-12-29-stage-2-22-fire-assumptions/tasks.md), [23](../2026-12-29-stage-2-23-acceptance/tasks.md)
