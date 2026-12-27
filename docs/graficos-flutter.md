# Gráficos do Comprei no Topo

Para experimentar os componentes com dados fictícios, execute `flutter run -d chrome -t lib/widgetbook/main.dart` na raiz do app e abra **05 Visualização → Gráficos**. Em **Addons**, varie a largura, o tema e a escala de texto.

## Resumo da carteira

![Patrimônio no tema claro e rentabilidade no escuro, com dados fictícios](graficos/carteira.png)

O cabeçalho destaca a série principal ou a série selecionada. A etiqueta à direita indica o percentual no fim do intervalo visível. A data no rodapé acompanha o ponto consultado. Séries esparsas recebem curvas suaves entre observações consecutivas. Séries densas mantêm segmentos retos e meses indisponíveis interrompem o traçado.

Compare as duas versões com os mesmos dados no celular em [Retorno](graficos/comparativo-retorno.png) e [Renda mensal](graficos/comparativo-renda.png).

## O que conferir

| Exemplo | Experimento | Resultado esperado |
| --- | --- | --- |
| [Retorno](graficos/retorno.png) | Selecione **10 anos** e mova o cursor. Clique em um mês, percorra outros e saia do gráfico. | As referências acompanham a mesma data. Ao sair, a leitura volta ao mês fixado. |
| [Retorno no celular](graficos/ibov-celular.png) | Toque em **IBOV** na legenda dos valores, depois arraste o gráfico na horizontal. | A linha se destaca sem mudar a escala. A leitura aparece acima do gráfico. Toque novamente na legenda para desfazer. |
| [Patrimônio](graficos/patrimonio.png) | Em **10 anos**, consulte agosto de 2022 e abra a lista de dados. | De julho a outubro de 2022 o patrimônio fica indisponível. Em agosto, o capital aplicado continua em R$ 722.400,00. A máscara protege as leituras e a lista. |
| [Renda mensal](graficos/renda-mensal.png) | Amplie os seis últimos meses. Arraste pelas colunas e depois toque em uma barra. | Só o toque ativa a seleção do mês original. No app, essa ação abre o extrato filtrado. |
| [Alocação](graficos/alocacao.png) | Clique em uma classe, passe por outra e retire o cursor. | O centro da rosca volta à seleção fixada. Classes sem participação não geram fatias. |

Com o foco na área do gráfico, use as setas horizontais para avançar ou voltar uma observação. Home e End vão ao primeiro e ao último registro. Enter aciona o mês em gráficos de renda mensal clicáveis. O zoom mantém a escala vertical do período completo. Uma linha da lista de dados também pode ser usada para selecionar o período.

## Implementação e testes

Os [componentes do app](../lib/core/widgets/cnt_analytical_charts.dart) continuam usando `fl_chart`. O [painel de leitura](../lib/core/widgets/cnt_chart_frame.dart) compartilha a mesma fonte de valores com o tooltip, a lista e a acessibilidade. A [área de desenho](../lib/core/widgets/cnt_chart_plot.dart) separa a pintura do cursor das séries. O TradingView do Mercado ao Vivo segue independente.

```sh
flutter test --no-pub test/core/widgets/cnt_analytical_charts_language_test.dart test/core/widgets/cnt_chart_integrity_test.dart test/core/widgets/cnt_chart_interaction_test.dart
flutter test --no-pub test/widgetbook/carbon_matrix_test.dart --dart-define=PHASE2_LIMITS=true --plain-name "05 Visualização / Gráficos"
```

O [teste de carga](../test/core/widgets/cnt_chart_interaction_test.dart) percorre 5.000 observações em seis séries. Ele confere se 40 movimentos atualizam a leitura e mantêm a instância do gráfico. A medição de quadros por segundo em aparelhos físicos exige execução em modo de perfil.
