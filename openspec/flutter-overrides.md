# Flutter Local Overrides (Protegido contra sobrescrita)

Registre aqui ajustes manuais feitos diretamente no projeto Flutter (Repo B) que devem ser preservados durante /sync-openspec e /reconcile-flutter-changes.

## Alteracoes Manuais Ativas
- **Categoria A — UI/UX & Layout Multiplataforma (`lib/features/**/presentation/pages/`, `lib/features/**/presentation/widgets/`, `lib/core/widgets/app_shell.dart`, `lib/core/theme/`)**: Preservar 100% das melhorias manuais de UI/UX, responsividade mobile/tablet/desktop, gestos e animações ao reconciliar contratos de rede/auth/API.
- **Linguagem e experiência (`ux-experiencia-clara`)**: Preservar os nomes de `lib/core/copy/cnt_terms.dart`, a ajuda de `lib/core/widgets/cnt_term_help.dart` e "Registrar" no lugar de "Lançar". Textos do protótipo web não substituem estes.
- **Abas (`lib/core/widgets/cnt_tabs.dart`)**: A regra é do componente. Uma linha a 100%, com rolagem se não couber, à esquerda a partir de `768px` e em mais linhas com texto ampliado. As telas não definem quebra própria. As abas da página ficam presas ao topo, inclusive na Travessia (M-10).
- **Telas que abrem com a resposta**: Independência financeira (`fire_answer.dart`), Imposto de Renda em três etapas, Mercado com um só horário e "Opções do gráfico", Explorar com uma ação principal por ativo.
- **Visões e tabela (`ds-cume`, nomes de `termos-de-mercado`)**: Preservar a preferência Técnica ou Fundamentos (`lib/core/preferences/app_lens_preference.dart`), a ordem de blocos por visão na Visão geral e no Raio-X e o modo Tabela de Meus ativos (a partir de `1200px`, teclado, colunas por visão, painel ao lado a partir de `1440px`).
- **Ordem dos blocos (`organizar-telas`)**: Toda ordem e largura registrada neste arquivo é o **padrão** da tela, e não uma trava. A pessoa muda ordem, largura e blocos à vista no modo Organizar, e quem nunca organizou vê o padrão. Preservar o padrão em `<feature>_surfaces.dart` e os `id` dos blocos, que ficam gravados na conta.
- **Valores ocultos (`ds-cume`)**: A máscara cobre só dinheiro e quantidade. Percentuais continuam visíveis, por decisão do responsável. O preço médio escrito e a proporção do Magic Number ficam cobertos. No Imposto de Renda, o detalhe dos registros e os avisos do mês também somem, e copiar fica desligado (R-10). A projeção da Independência mostra só a forma das curvas, fora do zero (R-13, R-15), e a tela cobre também o prazo e a data de chegada. O mapa de Proventos cobre a intensidade das cores. As duas coberturas já existiam no app e foram aceitas pelo responsável em 02/01/2027.
- **Assinatura (`ds-cume`)**: `CntPinChart` não muda de desenho. Preservar o topo e os alfinetes nos dados reais (`CntSummitChart` e velas), os numerais de `CntAmount` e `CntDelta`, os cantos superelípticos, os textos de `lib/core/copy/cnt_voice.dart` e o realce das camadas flutuantes.
- **Entrada única dos grafismos da Travessia (`travessia-1-motor-e-retrospectiva`)**: `CntMonthDots`, `CntMiniBars`, `CntJourneyTimeline` e o palco `CntStoryStage` são desenhos próprios e animam uma vez, ao aparecer, por `CntEntrance`. Dado, ano, tema, rolagem e troca de aba não repetem a entrada. Na troca de aba só o conteúdo sobe levemente. É a exceção à regra de gráficos reativos sem animação, que continua valendo para `fl_chart`.
- **Linha da Travessia (`travessia-2-topos`)**: `CntJourneyChart` e as peças `CntCrossingFrame` do museu também entram uma vez só. O ponto de hoje de `CntJourneyChart` pulsa devagar: é o único laço, e some com movimento reduzido.
- **Tema das velas (`assets/charts/tv_chart.html`)**: As cores, o contador e "Restaurar escala" são do Flutter. A página não ganha controle nem cor própria. A roda rola a página em volta, e só amplia com Ctrl, Cmd ou pinça (M-06).
- **Largura total (`cume-todas-as-telas`)**: Toda tela vai de margem a margem e ganha colunas em tela larga (`CntPageScaffold`, `CntFlowGrid`). Não repor largura máxima de página. As exceções aprovadas estão em `docs/historico/design-system/padroes.md` 1.5.
- **Importar e Exportar (`cume-movimento`, P-04)**: O conteúdo troca direto, como nas outras abas, e cada aba mantém o que tinha. O gesto de arrastar entre as duas abas saiu, com autorização do responsável em 30/12/2026. Não repor `TabBarView`.
- **Barra lateral (`cume-movimento`, P-26)**: Ao recolher e abrir, os ícones ficam junto da margem esquerda, e o botão de recolher é um só: segue a borda direita e desce até ficar embaixo da marca. Nada troca de lugar num quadro. Alteração autorizada pelo responsável em 30/12/2026. Larguras, duração e curva não mudaram.
- **Cores da Travessia (`travessia-imersao`)**: A página e o cabeçalho sobre ela são violeta, lilás no claro, e cada aba tem um palco em gradiente. Direção "Imersão", escolhida pelo responsável em 01/01/2027. Não repor o grafite, não levar o gradiente a outras telas nem a mais de um bloco por aba. Os topos são dourados.
- **Avisos da carteira (`cume-todas-as-telas`)**: Sem conexão e com leitura falha, um aviso só (`PortfolioReadNotice`), com a hora da última leitura da carteira.

## Decisões do responsável sobre estes ajustes (29/12/2026)

As perguntas estão em `openspec/changes/archive/2026-12-30-cume-todas-as-telas/decisoes.md`, seção 3. A coluna da direita é o que está no código e deve ser preservado.

| # | Superfície | Decisão | No código |
|---|---|---|---|
| M-01 | Moldura | Corrigir a margem e o divisor, sem mudar o desenho | O cabeçalho usa a margem da página (`CntPageScaffold.marginFor`), e a barra lateral, `CntDivider` |
| M-02 | Meus ativos, Tabela | Uma linha com o valor no lugar dos três cards | `MarketSnapshotHeader.line` acima da barra |
| M-03 | Meus ativos, Tabela | Painel ao lado fixo | `480px` a partir de `1440px`. A tabela fica com a sobra |
| M-04 | Mercado | Só "Brasil no exterior" desce | Padrão, que a pessoa pode mudar. Vem depois das velas. A faixa de índices continua no topo |
| M-05 | Velas do Mercado | Acompanham a altura da janela, com mínimo e sem máximo | Mínimo de `460px`, ou `540px` com RSI ou MACD (R-09). Abaixo de `768px`, `380px` |
| M-06 | Velas | A roda rola a página, e Ctrl com a roda amplia | Vale no Mercado e no Raio-X |
| M-07 | Mercado | A tela cheia cobre também a moldura | Cobre a janela do app. Esc sai. Não aciona a do navegador |
| M-08 | Independência | Manter o andaime próprio e acertar a margem | A tela continua abrindo com a resposta, com a margem de `CntPageScaffold`. Ordem mudada em 30/12/2026 (R-22): "Renda da carteira" fica embaixo de "Resultado" e antes de "Composição do saldo", em toda largura. Só a falha sem carteira usa `CntPageScaffold`, no meio da tela (R-24) |
| M-09 | Travessia, Topos | Mais colunas, com mínimo de `300px` | Passa de quatro colunas só quando uma coleção tem mais de quatro peças |
| M-10 | Travessia | Abas presas ao topo | O cabeçalho do número fica abaixo delas |
| M-11 | Entrada | Manter o nome, a frase e a proporção das colunas | Exceção à prancha, em `padroes.md` 1.5 |
| M-12 | Visão geral | Pares de gráficos vizinhos, na ordem de cada visão | Padrão, que a pessoa pode mudar. Só quando cada card tem `720px` de área. Ordem mudada em 30/12/2026 (R-20): em Fundamentos, "Risco" vem logo depois de "Renda passiva", em toda largura. Os dois também formam par, mas só quando mostram os nomes completos e a ação na linha do título (R-28): `840px` por card em Fundamentos e `1072px` em Técnica. A ordem da Técnica não mudou |
| M-13 | Meus ativos, por classe | Todas as classes abertas | Todas começam abertas |
