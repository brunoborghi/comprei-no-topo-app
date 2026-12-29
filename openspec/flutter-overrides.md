# Flutter Local Overrides (Protegido contra sobrescrita)

Registre aqui ajustes manuais feitos diretamente no projeto Flutter (Repo B) que devem ser preservados durante /sync-openspec e /reconcile-flutter-changes.

## Alteracoes Manuais Ativas
- **Categoria A — UI/UX & Layout Multiplataforma (`lib/features/**/presentation/pages/`, `lib/features/**/presentation/widgets/`, `lib/core/widgets/app_shell.dart`, `lib/core/theme/`)**: Preservar 100% das melhorias manuais de UI/UX, responsividade mobile/tablet/desktop, gestos e animações ao reconciliar contratos de rede/auth/API.
- **Linguagem e experiência (`ux-experiencia-clara`)**: Preservar os nomes de `lib/core/copy/cnt_terms.dart`, a ajuda de `lib/core/widgets/cnt_term_help.dart` e "Registrar" no lugar de "Lançar". Textos do protótipo web não substituem estes.
- **Abas (`lib/core/widgets/cnt_tabs.dart`)**: A regra é do componente. Uma linha a 100%, com rolagem se não couber, à esquerda a partir de `768px` e em mais linhas com texto ampliado. As telas não definem quebra própria.
- **Telas que abrem com a resposta**: Independência financeira (`fire_answer.dart`), Imposto de Renda em três etapas, Mercado com um só horário e "Opções do gráfico", Explorar com uma ação principal por ativo.
- **Visões e tabela (`ds-cume`, nomes de `termos-de-mercado`)**: Preservar a preferência Técnica ou Fundamentos (`lib/core/preferences/app_lens_preference.dart`), a ordem de blocos por visão na Visão geral e no Raio-X e o modo Tabela de Meus ativos (a partir de `1200px`, teclado, colunas por visão, painel ao lado).
- **Valores ocultos (`ds-cume`)**: A máscara cobre só dinheiro e quantidade. Percentuais continuam visíveis, por decisão do responsável. O preço médio escrito e a proporção do Magic Number ficam cobertos.
- **Assinatura (`ds-cume`)**: `CntPinChart` não muda de desenho. Preservar o topo e os alfinetes nos dados reais (`CntSummitChart` e velas), os numerais de `CntAmount` e `CntDelta`, os cantos superelípticos, os textos de `lib/core/copy/cnt_voice.dart` e o realce das camadas flutuantes.
- **Entrada única dos grafismos da Travessia (`travessia-1-motor-e-retrospectiva`)**: `CntMonthDots`, `CntMiniBars`, `CntJourneyTimeline` e o palco `CntStoryStage` são desenhos próprios e animam uma vez, ao aparecer, por `CntEntrance`. Dado, ano, tema, rolagem e troca de aba não repetem a entrada. Na troca de aba só o conteúdo sobe levemente. É a exceção à regra de gráficos reativos sem animação, que continua valendo para `fl_chart`.
- **Linha da Travessia (`travessia-2-topos`)**: `CntJourneyChart` e as peças `CntCrossingFrame` do museu também entram uma vez só. O ponto de hoje de `CntJourneyChart` pulsa devagar: é o único laço, e some com movimento reduzido.
- **Tema das velas (`assets/charts/tv_chart.html`)**: As cores, o contador e "Restaurar escala" são do Flutter. A página não ganha controle nem cor própria.
