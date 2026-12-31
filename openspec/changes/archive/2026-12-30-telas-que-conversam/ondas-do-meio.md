# Instruções comuns às ondas 2 a 7

Vale para quem executa uma onda do meio. As tarefas de cada onda estão em [tasks.md](tasks.md); os arquivos de cada uma, em [design.md](design.md), seção 8.

## Base

- A onda parte do ramo `claude/telas-que-conversam-1` (onda 1, núcleo), em ramo próprio `claude/telas-que-conversam-N`.
- Só commits locais. Sem push, sem PR, sem mesclar. Nunca `git stash`.

## O que a onda 1 deixou pronto

Leia os arquivos antes de usar; as assinaturas valem como estão.

- `lib/core/utils/cnt_leads.dart`: a frase de cada tela, devolvendo `CntReadout` (`CntReadout.none` sem dado).
- `lib/core/utils/cnt_paths.dart`: os caminhos, devolvendo `CntPath?`.
- `lib/core/widgets/cnt_lead_line.dart`: `CntLeadLine.optional(readout, {label})`, primeiro item de `CntPageScaffold.lead`.
- `lib/core/widgets/cnt_path_list.dart`: `CntPathList.optional(context, paths)`, na lista de seções.
- `lib/core/navigation/cnt_path.dart`: `CntPathTarget` (`destination`, `asset`, `here`, e as constantes `tops`, `income`, `goals`, `receivables`) e `CntPathOpener` (`actionOf(context, target)` nulo quer dizer: não mostrar o link).
- `lib/core/navigation/cnt_journey_signals.dart`: `CntJourneySignals.crossingsOf(context)` e `missingToNextStepOf(context)`, os dois `int?`.
- `CntTerm.mediaMensal`, `CntTerm.independenciaFinanceira`, e o rótulo "Distância do topo" em `CntTerm.distanciaDoPico`.
- `CatalogScope` já fornece um opener sem efeito, 2 compras em travessia e 20% para o degrau.

Exemplo:

```dart
lead: [?CntLeadLine.optional(state.lead), numeroPrincipal],
?CntPathList.optional(context, [?crossingsPath(CntJourneySignals.crossingsOf(context)), ?state.topPosition]),
```

A frase e os caminhos vêm calculados do BLoC, de um seletor ou de um modelo de apresentação. Nada de cálculo em `build()`.

## Limites

- **Só os arquivos da sua onda** (design.md, seção 8) e os testes da sua área. Não edite `lib/core/**`, `lib/app/router/app_router.dart`, `lib/app/app.dart`, `lib/widgetbook/catalog_fixtures.dart`, `lib/widgetbook/**/screens.dart`, nem arquivo de outra funcionalidade. Se precisar, pare nessa tarefa, relate e siga com as outras.
- Não edite `tasks.md`, `decisoes.md` nem os outros documentos da mudança: seis ondas rodam ao mesmo tempo e isso daria conflito. Diga no relatório quais tarefas ficaram feitas e que perguntas surgiram.
- Texto das frases: o das funções da onda 1. Não mude texto nem crie frase nova.
- Nenhuma rota HTTP nova, nenhum token ou estilo novo, nenhum literal de cor, tamanho, raio ou duração fora de `lib/core/theme`, nenhum widget Material 3 genérico. Overrides de Categoria A preservados: a onda acrescenta, não remove bloco, gesto nem animação.
- Com valores ocultos, sai só dinheiro e quantidade.
- Carregando, vazio e falha: o estado que a tela já tem, sem frase.
- Imagens de referência: as oficiais vêm do CI Linux. Não regenere imagem existente no Windows. Se uma imagem da sua tela vai mudar por causa da frase, liste no relatório.

## Verificação

Rode e relate com números: `flutter analyze` (0 problemas), `flutter test --exclude-tags golden` nos diretórios de teste da sua área e em `test/widgetbook` (10 minutos de limite por chamada; relate à parte falha que já existia), `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs`, `node tool/design/catalog_check.cjs`. `node tool/architecture/check.cjs` precisa de `js-yaml`; se faltar, diga que não rodou.

## Commits

Pequenos, no estilo do repositório (`feat(<área>): …`, `test: …`), cada um terminando com:

`Co-Authored-By: Claude Opus <noreply@anthropic.com>`

## Relatório

1. Ramo e commits. 2. Arquivos criados e alterados. 3. Tarefas feitas e não feitas, pelo número. 4. Resultado de cada verificação. 5. Imagens de referência que vão mudar. 6. Desvios, perguntas e o que for crítico. Diga com clareza o que não foi conferido.
