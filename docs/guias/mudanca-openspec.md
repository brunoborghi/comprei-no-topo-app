# Conduzir uma mudança OpenSpec

Para quem vai mudar um comportamento, um contrato ou a arquitetura. Ao fim, você tem uma mudança aberta, sabe executá-la e sabe arquivá-la.

A especificação muda antes do código. O que vale hoje está em `openspec/specs/`. O que está sendo mudado está em `openspec/changes/`.

## Pré-requisito

- Ler [openspec/project.md](../../openspec/project.md), seção 2, e a especificação da área.
- Ter o comando `openspec` instalado. Confira com `openspec --version`.
- Saber de quem é o requisito. Cálculo, persistência, rota e coleta são da API. Tela, texto, estado local e tratamento da resposta são do app. Entrega nos dois repositórios tem uma mudança em cada um, com o mesmo nome.

## Abrir

1. Veja o que já está aberto, para não repetir:

   ```bash
   openspec list
   ```

2. Crie a pasta `openspec/changes/<nome-da-mudança>/`, com nome curto e em português, e dentro dela:

   | Arquivo | Conteúdo |
   |---|---|
   | `proposal.md` | Por quê, o que muda, o que não muda, `## Medição`, impacto e decisões |
   | `design.md` | Como será feito. Opcional; escreva quando houver escolha de arquitetura |
   | `tasks.md` | Tarefas numeradas, com caixas de marcar |
   | `specs/<capacidade>/spec.md` | O que muda na especificação |

3. Em `specs/`, use as seções `## ADDED Requirements`, `## MODIFIED Requirements` e `## REMOVED Requirements`. Cada requisito diz `MUST`, `SHOULD` ou `MAY` e tem pelo menos um `#### Scenario:` com `GIVEN`, `WHEN` e `THEN`.
4. Em `## Medição`, liste os eventos ou escreva `Sem medição nova:` e o motivo. A CI falha sem a seção.
5. Dúvida sobre o que o produto deve fazer é do titular. Não preencha com suposição.
6. Valide:

   ```bash
   openspec validate <nome-da-mudança> --strict
   ```

## Executar

1. Se um contrato muda, atualize `openspec/contracts/` primeiro. Ver [Contratos](../referencia/contratos.md).
2. Implemente uma tarefa por vez e cubra cada cenário com teste.
3. Marque `[x]` no `tasks.md` no mesmo PR que conclui a tarefa. O que ficou por conferir continua aberto, com o motivo.
4. Entregue por [PR](entregar.md). Uma mudança pode ter vários.

Decisão de arquitetura também ganha um registro em `docs/decisoes/`. O formato está em [Como documentamos](../decisoes/0000-como-documentamos.md).

## Arquivar

Arquive quando a parte deste repositório terminar e o titular aceitar.

1. Confira no `tasks.md` o que continua aberto. Arquivar não aprova o que não foi conferido.
2. Arquive:

   ```bash
   openspec archive <nome-da-mudança>
   ```

   O comando leva o que mudou para `openspec/specs/` e move a pasta para `openspec/changes/archive/`, com a data no nome.

3. Leia a diferença em `openspec/specs/` antes do commit e corrija os links que apontavam para a pasta antiga.

## Como conferir

```bash
openspec validate <nome-da-mudança> --strict
node tool/analytics/check.cjs
node tool/docs/links_check.cjs
```

Depois de arquivar, só os dois últimos se aplicam. `openspec validate --all --strict` ainda acusa especificações antigas: não serve de critério para a sua mudança.

Conferido em 2027-01-02.
