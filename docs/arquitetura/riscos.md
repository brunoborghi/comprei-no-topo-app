# Riscos e exceções

Para quem planeja trabalho de manutenção. Ao fim, você sabe o que os verificadores ainda toleram, até quando e como cada exceção termina.

Esta página lista só as exceções dos inventários. Os achados de arquitetura da [revisão geral](../../openspec/changes/revisao-geral/proposal.md) entram aqui quando o relatório dela existir.

## Exceções em aberto

| Inventário | O que resta | Termina quando |
|---|---|---|
| [Arquitetura](../../tool/architecture/baseline.json) | Nada | |
| [Literais de design](../../tool/design/literals-baseline.json) | Nada no inventário. Exceções justificadas ficam no próprio [verificador](../../tool/design/literals_check.cjs) | |
| [Material](../../tool/design/material-baseline.json) | Controles genéricos em arquivos do catálogo (`lib/widgetbook/`). Nenhum em tela | As páginas do catálogo passarem aos componentes do design system |
| [Contratos](../../tool/contracts/exceptions.json) | Três exceções, abaixo | 31/03/2027 |
| [Medição](../../tool/analytics/baseline.json) | Eventos do catálogo ainda sem envio, e mudanças anteriores à regra da seção "Medição" | A última onda de código de [medicao-de-produto](../../openspec/changes/medicao-de-produto/tasks.md) esvaziar a lista |

## Contratos

As três vencem em 31/03/2027. Depois dessa data, `node tool/contracts/check.cjs` falha em todo PR até a exceção sair ou ganhar prazo novo.

| Exceção | Dono | Saída |
|---|---|---|
| Descoberta e emissão do OAuth sem descrição no YAML do app | Identidade | Validar o fluxo de autorização e publicar os esquemas |
| `sharedFinancials` é um caminho lógico, e há cópias privadas sem leitor mapeado | Dados | Confirmar a origem dos indicadores e listar os leitores por titular antes de decidir a retenção |
| Políticas e respostas incompletas no OpenAPI gerado pela API | API | Declarar respostas e autenticação na API |

Conferido em 2027-01-02.
