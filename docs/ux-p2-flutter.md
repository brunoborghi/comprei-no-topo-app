# UX P2 · Análise e consulta no Flutter

Implementação da segunda etapa da [auditoria de UX](auditoria-ux-flutter-2026-12-24.md), após os [ajustes de conferência da carteira](ux-p1-flutter.md). As capturas deste documento são de exemplos isolados do Widgetbook com dados fictícios.

## Painéis e navegação

O [painel compartilhado](../lib/core/widgets/cnt_primitives.dart) substitui a largura fixa de 460 px. A regra fica nos [tokens Flutter](../lib/core/theme/app_theme.dart) e no [contrato visual](../openspec/contracts/design-tokens.json). Escolhemos metade da largura da janela para permitir a consulta de detalhes sem perder a referência da página de origem. O limite de 960 px evita linhas excessivamente longas em monitores grandes. A partir de 768 px o painel entra pela direita, ocupa a altura disponível e respeita a área segura. Em larguras menores, a folha inferior usa 90% da altura útil e acompanha o teclado.

| Janela | Painel comum | Histórico do extrato |
|---|---|---|
| 390 ou 767 px | Folha inferior | Folha inferior |
| 768 px | 560 px | 692 px |
| 1024 px | 560 px | 700 px |
| 1200 px | 600 px | 700 px |
| 1366 px | 683 px | 700 px |
| 1440 px | 720 px | 720 px |
| 1920 ou 2560 px | 960 px | 960 px |

O histórico solicita ao menos 700 px onde houver espaço. Nos painéis mais largos, a regra preserva pelo menos 76 px da janela de origem. A rota mantém o conteúdo montado quando muda de formato. O cabeçalho separa a ação de fechar do corpo rolável. Em telas estreitas, o Raio-X aberto por uma posição continua em tela cheia. A revisão de movimentação e a importação continuam usando diálogos no desktop. Os comandos exclusivos do celular, como Mais e as opções compactas do gráfico, permanecem na navegação móvel.

[Ver painel desktop](ux-p2/painel-desktop.png) · [Ver folha mobile](ux-p2/folha-mobile.png) · [Teste de mudança de largura](../test/widgetbook/adaptive_drawer_test.dart)

## Jornadas para conferir

| Local | Comportamento entregue | Como verificar |
|---|---|---|
| Meus Ativos | Filtro de dados de avaliação ausentes e cabeçalho fixo na lista ampla. | Filtrar posições com lacunas, abrir uma posição, voltar e limpar o filtro. |
| Explorar | Em largura suficiente, matriz de indicadores por ativo com períodos e unidades. No celular, escolha de um indicador por vez. Moedas diferentes ocultam métricas monetárias incompatíveis. | Comparar dois ativos, trocar de métrica, redimensionar, verificar datas confirmadas e valores indisponíveis. |
| Proventos → Extrato → Consultar histórico | Datas brasileiras com calendário e atalhos. Intervalos inválidos mantêm o formulário aberto. A busca e os filtros aplicados permanecem na mesma sessão do extrato. Situação separada por aba. | Selecionar o mês anterior, alternar Movimentos, Renda e Direitos e reabrir o painel. Verificar o motivo de indisponibilidade do CSV e os registros sem valor em reais. |
| Mercado e Notícias | Horário da cotação ou consulta junto ao preço, data da última vela junto ao fechamento. Notícias, calendário, Tesouro, faixa de referência e edição da curva usam o painel adaptativo. | Conferir cada detalhe, fechar pelo controle ou Esc e verificar a origem. |
| Conta e preferências | Conta conectada, carregamento da carteira e gravação das preferências têm mensagens próprias. | Comparar gravação pendente, local, confirmada e falha. |
| Risco e FIRE | A máscara cobre composição, métricas, notas, metas, simulações e gráfico da projeção. Prazos protegidos usam anos, sem símbolo de moeda. | Ocultar valores, verificar rótulos acessíveis e revelar novamente. As premissas públicas continuam consultáveis. |

Em filtros estreitos, a lista de filtros aplicados rola na horizontal com a ação de limpar ao lado. Com texto ampliado acima de 130%, os filtros podem ocupar mais de uma linha.

## Catálogo e referências

O catálogo principal tem nove grupos, 36 componentes e 54 exemplos. A [prévia P2](../lib/widgetbook/analysis_preview.dart) usa os componentes do produto. Para abrir o catálogo local, execute `flutter run -d chrome -t lib/widgetbook/main.dart`.

| Grupo e caso | Referência de comportamento do IBM Carbon |
|---|---|
| 03 Formulários · [Período do extrato](ux-p2/periodo-invalido.png) | [Date picker](https://www.carbondesignsystem.com/building-blocks/core/components/date-picker/guidelines) para calendário e entrada digitada |
| 05 Visualização · [Comparação desktop](ux-p2/comparador-desktop.png) e [mobile](ux-p2/comparador-mobile.png) | [Data table](https://www.carbondesignsystem.com/building-blocks/core/components/data-table/guidelines) para cabeçalhos, alinhamento e filtros |
| 07 Feedback · [Gravação de preferências](ux-p2/preferencias.png) | [Notification](https://www.carbondesignsystem.com/building-blocks/core/components/notification/guidelines) para retorno contextual |
| 08 Sobreposições · Painel adaptativo | [Modal](https://www.carbondesignsystem.com/building-blocks/core/components/modal/guidelines) para dimensionamento pelo conteúdo, cabeçalho e corpo rolável |

As proporções do painel são decisões do Comprei no Topo. A referência IBM orienta a interação e a hierarquia. A identidade visual segue os temas do Flutter.

## Verificação local

- `flutter analyze --no-pub` concluiu sem apontamentos.
- `flutter test --no-pub --dart-define=PHASE2_LIMITS=true` terminou com 1.717 testes aprovados, dois ignorados e nenhuma falha.
- A compilação de release do Flutter Web foi concluída em `build/ux-p2-web`.
- Os testes de widget verificaram a preservação do período ao redimensionar a janela entre 767 e 768 px e o fechamento por Esc. As capturas usam dados de exemplo do Widgetbook. A validação não incluiu dispositivos físicos nem uma conta real.

## Ajustes após a validação local

As [abas sublinhadas no desktop](ux-p2/abas-slider-desktop.png) distribuem a largura disponível. Quando o conteúdo ultrapassa o espaço, cada tela mantém sua opção de quebra de linha ou rolagem. No [celular](ux-p2/abas-slider-mobile.png), o controle de meta mantém a área de toque mesmo com o trilho de 2 dp. Os exemplos interativos estão em **02 Ações → Seleção, abas e foco**.

A faixa Carteira em Mercado organiza os ativos em linhas a partir de 768 px. Em telas menores, o gesto horizontal percorre as posições.

O ranking compara o último preço regular com o fechamento do pregão anterior na moeda de negociação. A API prioriza o fechamento anterior explícito. Se faltar, usa a barra diária anterior quando a última barra corresponde à sessão da cotação, no fuso da bolsa. O início da janela de cinco dias não serve de referência. O Flutter exclui variações sem base confirmada e deixa os saldos consolidados intactos no fechamento.

Os [minigráficos](ux-p2/minigraficos.png) usam de dois a cinco preços diários válidos em ordem cronológica do campo opcional `sparkline` em `GET /api/market/quotes`. O histórico é extraído da mesma resposta do provedor. A cor reflete a direção da série. A curva própria de um produto continua independente das cotações de bolsa. O exemplo fica em **05 Visualização → Gráficos → Minigráficos**.

As capturas do Widgetbook usam dados fictícios. Para conferir o ranking e as séries de posições reais, o app precisa consultar a versão atualizada da API.

Após esses ajustes, a suíte Flutter concluiu com 1.728 testes aprovados e dois ignorados. A análise estática ficou limpa. Passaram também 14 testes direcionados da API e cinco de contrato.
