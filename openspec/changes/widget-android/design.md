# Design: Widget Android (app)

## Decisões do responsável

Respondidas em conversa, em 30/12/2026.

| # | Pergunta | Resposta |
|---|---|---|
| P-01 | Plataforma | Android. Uso pessoal por enquanto |
| P-02 | O que aparece primeiro | A variação do dia |
| P-03 | Um widget ou vários | Um só, que muda com o dia e o horário |
| P-04 | Depois do fechamento | Proventos a receber. Fato relevante depois, em outra mudança |
| P-05 | Direção visual | "Número e linha" (direção A do estudo) |
| P-06 | Cor do número principal | Colorido pelo sinal: `positive`, `negative`, e `textPrimary` no zero |

## D0. Quem desenha o widget

Pesquisado em 31/12/2026, em documentação e código-fonte. **Decisão técnica: desenho nativo em Kotlin**, com `Canvas`, numa imagem entregue ao widget pelo Glance.

| Pergunta | Achado | Fonte |
|---|---|---|
| O Flutter desenha o widget com o app fechado? | **Não.** A documentação do `home_widget` avisa que `renderFlutterWidget` "does not work when the App is fully in the background". O código exige `implicitView`, que não existe fora da tela. O pedido ao Flutter está aberto, sem versão prevista, e cita widget de tela inicial como motivo | [home_widget](https://github.com/ABausG/home_widget/blob/main/docs/features/render-flutter-widgets.mdx), [flutter#193085](https://github.com/flutter/flutter/issues/193085) |
| Texto nativo de widget aceita fonte própria? | **Não**, mas dá para desenhar o texto como imagem com a fonte do app, sem o app aberto. O `home_widget` faz isso desde a 0.10, lendo a fonte de `flutter_assets` | [home_widget, Custom Fonts](https://github.com/ABausG/home_widget/blob/main/docs/generator/custom-fonts.mdx) |
| O texto pronto do pacote serve para a Bricolage? | **Não.** Ele carrega o arquivo sem ajustar eixos, e o padrão do nosso é peso 800. O desenho próprio usa `setFontVariationSettings` (`wght` 600, `wdth` 96, `opsz` 36), que existe desde a API 26 | `HomeWidgetFonts.kt` 0.11.0, eixos lidos do arquivo da fonte, [Typeface.Builder](https://developer.android.com/reference/android/graphics/Typeface.Builder.html) |
| De quanto em quanto tempo atualiza? | WorkManager, no mínimo a cada **15 minutos**. `updatePeriodMillis` não desce de 30. App pouco usado é espaçado pelo sistema | [define-work](https://developer.android.com/develop/background-work/background-tasks/persistent/getting-started/define-work), [advanced](https://developer.android.com/develop/ui/views/appwidgets/advanced) |
| A troca das 10h e das 17h funciona sem rede? | **Sim**, por alarme. Sem a permissão de alarme exato, pode atrasar alguns minutos, o que é aceitável aqui | `HomeWidgetScheduler.kt` 0.11.0 |
| A sessão renova com o app fechado? | **Sim**, provado em aparelho (`prova.md`). `getIdToken(false)` renova o token vencido nos SDKs de web e iOS; a página do Android não diz a regra. O usuário pode vir nulo enquanto o SDK inicia | [FirebaseUser](https://firebase.google.com/docs/reference/android/com/google/firebase/auth/FirebaseUser), [manage-users](https://firebase.google.com/docs/auth/android/manage-users) |

Consequências:

- A tarefa periódica é um `Worker` em Kotlin: pega o token no SDK nativo do Firebase, lê a rota, guarda o retrato, desenha a imagem e atualiza o widget. Nenhum motor Flutter sobe.
- O app, quando aberto, só pede a mesma atualização ao código nativo. Há um desenho só, não dois.
- A imagem é desenhada no tamanho real do widget. O Android limita a memória de imagem de um widget a algo próximo de uma tela; um 4 × 2 fica longe disso.
- API mínima do widget: 26. Abaixo dela, o widget não é oferecido.

A prova em aparelho continua, menor: a sessão com o app fechado, e a nitidez e o ritmo de atualização no aparelho do responsável. O resultado vai para `prova.md`.

## D1. Anatomia (4 × 2)

Medidas do estudo, em px lógicos, todas da escala do Cume.

| Parte | Regra |
|---|---|
| Superfície | `canvas`, borda `borderSubtle` de 1, raio do sistema no Android 12 ou mais novo e 24 abaixo dele, preenchimento `x4` (16) |
| Cabeçalho | `CntBrandMark` no peso micro (18), rótulo do momento em `overline` (`textSecondary`), hora do dado em `caption` (`textTertiary`) |
| Número | Variação em `hero` de celular (36), `wdth` 96, cor por P-06. Sempre com sinal; menos tipográfico |
| Apoio | Valor em reais em `label`, `textSecondary` |
| Linha | 148 × 72. Série de 30 dias em `primary` com 2 px, nível do topo tracejado (`topLevel`) com o rótulo "TOPO" em `axis`, alfinete no maior patrimônio da janela, ponto de chegada (`CntSize.endDot`). Sem área, sem gradiente |
| Faixa | Divisor `borderFaint`, depois uma linha em `caption` com dois dados nas pontas |

As cores, medidas e estilos chegam ao Kotlin por um arquivo gerado de `openspec/contracts/design-tokens.json`, gravado por `tool/design/widget_tokens.cjs`, que no CI falha se ele ficar para trás. Nenhum valor é escrito à mão no Kotlin.

A linha segue o gráfico diário da Visão geral (`overview_history.dart`): alfinete no maior patrimônio. Diferença dela, decidida pelo responsável em 01/01/2027: o trecho estimado também é contínuo. Um só ativo sem cotação marca o dia inteiro, e no aparelho os 30 dias saíram tracejados, sem espaço para a legenda que a Visão geral tem. O estudo visual mostra o alfinete ao lado do topo; o certo é em cima dele. `CntPinChart` não serve de base: é a ilustração da entrada, sem dado real.

## D2. Momentos

O retrato da API traz `cards`, cada um com janela e prioridade. O widget mostra o cartão válido de maior prioridade no relógio do aparelho.

| Cartão | Número | Faixa |
|---|---|---|
| `agenda` | Variação do último pregão | Quem paga hoje, com o valor · data-com de hoje |
| `movers` | Variação do dia | Maior alta · maior queda, com seta |
| `income` | Variação do dia, fechada | A receber · próximo crédito, com a data |
| `week` | Variação da semana | Do topo · proventos da semana |
| `peak` | Variação do dia | Novo topo, com o valor |
| nenhum válido | Variação do último pregão lido | Do topo · data do topo |

- **Rótulo:** vem da data do número, não do cartão: "Hoje", "Ontem", o dia da semana ou a data. Na segunda-feira cedo ele diz "Sexta". Na semana, "Semana".
- **Hora:** a do último negócio no pregão, "Fechado" fora dele e, na semana, o dia do último pregão.
- **Toque na faixa:** passa para o próximo cartão e volta ao automático na próxima troca de janela. Com um cartão só, abre o app.
- **Troca de janela:** um alarme do aparelho redesenha, sem rede e sem acordar a tela. O Android pode atrasar até 10 minutos.

## D3. Estados

| Estado | O que aparece |
|---|---|
| Dado antigo | A hora vira "Dado das 14:30" ou "Dado de 29 dez, 17:55" em `warning`. O número continua |
| Buscando (widget recém-colocado) | "Carteira", travessão e "Buscando os dados" |
| Sem dado (sessão encerrada, ou falha sem retrato guardado) | "Sem dado", travessão e "Abra o app para atualizar". Sem linha |
| Zero | Número em `textPrimary`, sem sinal e sem cor de ganho nem de perda |
| Variação parcial (`day.partial`) | "parcial" em `warning`, ao lado do valor em reais |
| Valores ocultos | O dinheiro vira "R$ •••••". Percentual, ticker, data e linha ficam. Antes da primeira abertura do app com o widget, o dinheiro fica oculto |
| Tema | Segue o tema escolhido no app. Alto contraste usa as cores de alto contraste |

**Dado antigo** é a falta de notícia por uma hora. No pregão, conta do último negócio ou da última resposta da API, o que for mais velho. Fora dele, o retrato vale até a sessão mudar: `asOf` de sexta está certo no domingo.

## D4. Dados e atualização

- **Kotlin**, em `android/app/src/main/kotlin/.../widget/`: `WidgetSnapshot` (retrato), `WidgetDeck` (relógio), `WidgetFace` (textos), `WidgetDrawing` (imagem), `WidgetRefresh` (rede e guarda), `WidgetStore`, `WidgetWorker` e `HomeWidget`. Os quatro primeiros são funções puras do retrato e da hora.
- **Dart**, em `lib/app/home_widget_sync.dart`: só a ponte, por `MethodChannel`. O pacote `home_widget` não entrou: ele guardaria o saldo nas preferências, que vão para o backup do aparelho, e o que sobraria dele são quatro chamadas.
- Atualiza ao abrir o app, ao voltar para o primeiro plano e a cada 15 minutos, só com rede. Envia o `ETag` e aceita `304`. Falha tenta de novo até três vezes, com espera crescente.
- `401` ou `403` renova o token uma vez. Se persiste, o retrato é apagado.
- O retrato fica em `noBackupFilesDir`, com o titular. É apagado ao sair da conta, ao trocar de conta e ao remover o último widget.
- Toque no número: Visão geral.
- Os tamanhos seguem os que o aparelho anuncia. O número vai de 36 a 48 conforme a altura; na altura mínima, só ele fica.

## D5. Acessibilidade

A imagem leva como descrição a frase de leitura do momento, montada dos mesmos dados (por exemplo: "Hoje, carteira em alta de 1,24%, às 14:32. Maior alta WEGE3, maior queda PETR4."). Com valores ocultos, a frase não diz dinheiro. Alvos de toque: o widget inteiro tem duas áreas, ambas acima de 44.

## Perguntas em aberto

- **Q-03. Escala de texto.** Construído pela recomendação: aplica a escala do sistema, com teto de 130%.
- **Q-04. Valores ocultos próprios.** Hoje a proposta segue a preferência do app. Um interruptor só do widget pede uma tela de configuração. **Recomendação:** seguir o app nesta mudança.

Respondidas pela pesquisa de 31/12/2026: Q-01 (quem desenha), em D0. Q-02 (canto), pelo raio do sistema: 28 por padrão no Android 12, e o fabricante pode mudar. Q-05 (alfinete), no maior patrimônio, que a API já publica.
