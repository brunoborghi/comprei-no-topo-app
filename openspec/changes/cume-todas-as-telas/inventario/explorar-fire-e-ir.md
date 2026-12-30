# Inventário e lacunas: Explorar ativos, Independência financeira e Imposto de Renda

Abreviações: `P/` é `lib/features/explore_fire_tax/presentation/pages/`. `W/` é `lib/features/explore_fire_tax/presentation/widgets/`. `telas` é `openspec/changes/archive/2026-12-28-ds-cume/telas.md`. `padroes` é `docs/design-system/padroes.md`.
Não há prancha própria para estas telas. A referência é `telas` 11, 12 e 13, `padroes` e as pranchas Componentes e Graficos.
As três telas não compartilham arquivo de apresentação. Podem ser três ondas em paralelo.
`test/golden` não tem imagem de tela inteira de nenhuma das três. Só cobre componentes.

## Superfícies

"Categoria A" marca o que `openspec/flutter-overrides.md` nomeia. Páginas e widgets também estão na proteção geral do mesmo arquivo.

### Explorar ativos

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
|---|---|---|---|---|---|
| Página com quatro abas fixas | `/explorar?tab=&ticker=` | `P/explore_page.dart`, `P/explore_page_headers.dart` | CntPageScaffold, abas | Sem imagem | Sim: abas |
| Buscar ativos | `?tab=buscador` | `P/explore_page_screener.dart`, `W/explore_screener.dart`, `W/explore_asset_list.dart` | CntFilterBar, tabela, CntPager | História em `lib/widgetbook/explore_pilot.dart` | Sim: uma ação principal por ativo |
| Painel de filtros | mesma | `W/explore_filters.dart` | deslizantes com campo, CntTermHelpButton | História | Não |
| Menu "Mais ações" do ativo | mesma | `W/explore_asset_list.dart` | menu Cnt | Com a história da lista | Sim |
| Fundos imobiliários | `?tab=fiis` | `P/explore_page_funds.dart` | tabela, CntNotice, CntLoadFailure | Não | Não |
| Comparador | `?tab=comparador` | `P/explore_page_comparison.dart`, `_metrics`, `_cards`, `W/asset_comparison.dart` | CntCardSurface, CntEmptyState, CntSelect | Só `AssetComparison`, em `analysis_preview.dart` | Não |
| Bandeja de comparação | abas de lista | `P/explore_page_selection.dart` | botões e fichas Cnt | Não | Não |
| Alertas de preço: formulário | `?tab=alertas` | `P/explore_page_alerts.dart`, `P/explore_page_catalog_field.dart` | CntNumberField, campo com sugestões | Não | Não |
| Alertas de preço: lista | `?tab=alertas` | `P/explore_page_alerts.dart` | CntRangeBar, CntCardSurface | Não | Não |
| Confirmação de excluir alerta | diálogo | `P/explore_page_alerts.dart` | diálogo Cnt | Não | Não |
| Aviso "Alerta salvo." | aviso | `P/explore_page_alerts.dart` | aviso Cnt | Não | Não |
| Raio-X do ativo | painel, ou página no celular | `P/explore_page.dart:198-235` | showCntRightDrawer | Área do Raio-X | Sim, em outra área |
| Ajuda de termo | painel | vários | showCntTermHelp | Componente | Não |
| Carregando | todas as abas | arquivos acima | CntShapedSkeleton | Só a busca tem história | Não |
| Atualizando, parcial, lista vencida | busca e fundos | arquivos acima | CntRefreshMark, CntNotice | Só a busca tem história | Não |
| Falha | todas as abas | arquivos acima | CntLoadFailure, CntNotice em alertas | Só a busca tem história | Não |
| Vazio e vazio por filtro | todas as abas | arquivos acima | CntEmptyState | Só a busca tem história | Não |

### Independência financeira

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
|---|---|---|---|---|---|
| Página | `/fire` | `P/fire_simulator_page.dart` | CntEqualHeightRow, CntDivider, CntBadge. Não usa CntPageScaffold | Sem imagem nem história | Sim |
| Resposta | mesma | `W/fire_answer.dart` | progresso Cnt | Não | Sim: abre com a resposta |
| Indicadores | mesma | `P/fire_simulator_page_kpis.dart` | CntStatStrip, CntMaskedValue | Só vazio, em `loading_page_preview.dart` | Sim |
| Parâmetros | mesma | `P/fire_simulator_page_controls.dart` | deslizantes, campos, CntTermHelpButton | Não | Sim |
| Projeção | mesma | `P/fire_simulator_page_projection.dart` | CntFireProjectionChart, segmentado | Componente do gráfico | Não |
| Resultado no ano | mesma | `P/fire_simulator_page_result.dart` | CntWaterfall | Componente | Não |
| Renda da carteira | mesma | `P/fire_simulator_page_income.dart` | CntStatStrip | Não | Não |
| Magic Number | mesma | `P/fire_simulator_page_magic.dart` | CntCardSurface, progresso | Não | Não |
| Painel "Editar valores" | painel sm | `P/fire_simulator_page.dart:247-264`, `_controls` | showCntRightDrawer | Não | Não |
| Painéis "Detalhes dos proventos" e "Premissas do cálculo" | painel | `_income`, `_result` | showCntRightDrawer | Não | Não |
| Momento da meta alcançada | sobre a tela | `P/fire_simulator_page.dart` | CntMoment | Componente | Não |
| Carregando e atualizando | mesma | `P/fire_simulator_page.dart` | esqueletos nos indicadores | Parcial | Não |
| Falha sem dado e com dado antigo | mesma | `P/fire_simulator_page.dart:86-98` | CntLoadFailure | Não | Não |
| Vazio do Magic Number | mesma | `_magic.dart:33-37` | nenhum, texto solto | Não | Não |
| Valores ocultos | mesma | `W/fire_answer.dart`, `_projection`, `_magic`, `_controls` | frases no lugar da estrutura | Não | Sim: máscara |

### Imposto de Renda

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
|---|---|---|---|---|---|
| Página e escolha do ano | `/ir` | `P/tax_report_page.dart` | CntPageScaffold, TaxPeriodCard | Só `TaxPeriodCard` vazio | Sim: três etapas |
| Etapa 1: meses e cálculo do mês | mesma | `P/tax_dashboard.dart`, `P/tax_balance.dart`, `P/tax_assessment.dart` | CntStepHeading, CntWaterfall, lista de pares | Componentes | Sim |
| Etapa 2: bens e rendimentos | mesma | `P/tax_report_page.dart`, `P/tax_ledger.dart` | CntStepHeading, CntFilterBar | Não | Sim |
| Etapa 3: resumo e arquivo | mesma | `P/tax_export.dart` | CntStepHeading, botões | Não | Sim |
| Links oficiais | mesma | `P/tax_dashboard.dart:244` | CntNotice, CntButton.ghost | Não | Não |
| Painel "Conferir informes" | painel lg | `P/tax_forms.dart`, `P/tax_draft.dart` | showCntRightDrawer, CntTextField | Não | Não |
| Painel "Ajustes fiscais", quatro abas | painel lg | `P/tax_settings.dart`, `P/tax_inputs.dart` | abas, CntActionBar | Não | Não |
| Painel "Simulação mensal" | painel sm | `P/tax_scenario.dart` | CntActionBar | Não | Não |
| Painel "Textos para a declaração" | painel sm | `P/tax_copy_drawer.dart`, `P/tax_copy.dart` | CntPager.compact, CntEmptyState | Não | Não |
| Documento PDF | arquivo | `P/tax_document.dart` | nenhum, biblioteca de PDF | Não | Não |
| Carregando | mesma | `P/tax_dashboard.dart` | CntShapedSkeleton | Não | Não |
| Falha | mesma | `P/tax_report_page.dart:406-424` | CntLoadFailure | Não | Não |
| Ano sem seções e ano sem calendário | mesma | `P/tax_report_page.dart` | CntEmptyState | Não | Não |
| Valores ocultos | mesma | `P/tax_report_page.dart:724-731` | CntEmptyState masked | Não | Sim: máscara |
| Consulta que mudou com painel aberto | painéis | `P/tax_report_page.dart:361-363, 510, 568` | texto solto | Não | Não |

Provas da entrega anterior, que não são imagem de referência: `openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda8/8.6` e `8.6-ir`.

## Lacunas

### Explorar ativos

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|---|
| EX-01 | Comparador | vocabulario | TELA | `P/explore_page_comparison_metrics.dart:69`, `:141-150`, `:157-224`: "R$", "bi", "+", "%" e "x" montados à mão | `CntFormat` é o único formatador (`padroes` 4.1) | Usar `brlCompact`, `percent` e `multiple`. Manter o número de casas |
| EX-02 | Comparador | vocabulario | TELA | mesmo arquivo `:73` "Liquidez média financeira", `:212` "CAGR Receitas (5a)", `:220` "CAGR Lucros (5a)" | Um nome por conceito e só a primeira palavra em maiúscula (`padroes` 4.2) | Mesmo nome de "Liquidez" da aba de fundos. Minúscula em "receitas" e "lucros" |
| EX-03 | Lista e comparador | vocabulario | TELA | DY com 2 casas em `_metrics.dart:178` e 1 em `W/explore_asset_list.dart:65` | Mesma precisão para a mesma medida (`padroes` 4.1) | Uma regra só, conforme `padroes` 4.1 |
| EX-04 | Comparador | a11y | TELA | `W/asset_comparison.dart:163`: nome da medida em texto simples. `P/explore_page_comparison_metrics.dart` não usa `CntTerm` | Ajuda na primeira ocorrência do termo (`padroes` 4.2) | Ligar DY, P/L, P/VP, EV/EBITDA, ROE e valor de mercado ao `CntTerm` que já existe |
| EX-05 | Alertas | estados | TELA | `P/explore_page_alerts.dart:153-167`: a mesma nota atende falha de carga, de salvar e de excluir, sempre com "Recarregar alertas" | Falha de carga usa `CntLoadFailure` (`padroes` 2) | Separar: `CntLoadFailure` na carga, nota perto da ação ao salvar ou excluir |
| EX-06 | Comparador e alertas | estados | TELA | `P/explore_page_comparison.dart:57-62`, `P/explore_page_alerts.dart:194-199`: `CntEmptyKind.unavailable` antes de a pessoa começar | `unavailable` diz que a fonte não tem o dado. `first` convida a começar (`lib/core/widgets/cnt_empty_state.dart:8-22`). `telas` 11 pede a cena de paciência, que `first` não desenha | Decisão D10 |
| EX-07 | Fundos | estados | TELA | `P/explore_page_funds.dart:166-171`: aviso de lista vencida sem ação. A busca oferece "Atualizar lista" no aviso | Aviso com a ação que resolve (`padroes` 2) | Repetir a ação no aviso. O botão do cabeçalho continua |
| EX-08 | Fundos | estados | TELA | `P/explore_page_funds.dart:125-126`: lista parcial só aparece no subtítulo | Parcial tem aviso próprio (`padroes` 2) | Usar a mesma nota da busca |
| EX-09 | Comparador e fundos | estados | TELA | `P/explore_page_comparison.dart:29-32`, `P/explore_page_funds.dart:173-176`: `CntLoadFailure` sem `cause` | A falha diz o que houve (`padroes` 2) | Passar a causa quando o estado a tiver |
| EX-10 | Todas as abas | estados | DS | Nenhum aviso de falta de conexão nesta área | `CntNotice` no topo quando sem conexão (`padroes` 2) | Resolver uma vez na moldura, na onda 1 |
| EX-11 | Página e comparador | token | TELA | `P/explore_page.dart:198` (768), `W/asset_comparison.dart:92` (768), `P/explore_page_comparison_cards.dart:13-17` (900 e 520) | Quebras vêm de `CntBreakpoint` | Trocar 768 pelo token. 900 e 520 são medidas do bloco: nomear no próprio arquivo |
| EX-12 | Cards da busca, fundos e comparador | responsivo | TELA | `W/explore_screener.dart:94`, `P/explore_page_funds.dart:183`, `P/explore_page_comparison_cards.dart:51, 65, 93, 179`: recuo fixo `x4` | O padrão do card usa `cntDensity.cardPadding` (`lib/core/widgets/cnt_card.dart:98-104`) | Remover o recuo fixo onde o card for `CntCardSurface`. Nos demais, ler a densidade |
| EX-13 | Formulário de alerta | hierarquia | TELA | `P/explore_page_alerts.dart:103-121`: três campos lado a lado a partir de 840 | Uma coluna. Dois lado a lado só para um par (`padroes` 3) | Decisão D4 |
| EX-14 | Lista de ativos | largura | TELA | `W/explore_asset_list.dart:229`: ações com 188 fixos e colunas por proporção | Conteúdo em 100% da largura, sem números distantes do nome | Ver "Largura" |
| EX-15 | Filtros | largura | TELA | `W/explore_filters.dart:158-168`: para em duas colunas | 3+3+3+3 é divisão aceita (`padroes` 1.1) | Quatro filtros numa linha. Limiar é D7 |
| EX-16 | Comparador | largura | TELA | `W/asset_comparison.dart:123`: nome com 200 fixos. `P/explore_page_comparison_cards.dart:28-35`: grade até quatro, com vagas vazias | Conteúdo em 100% da largura | Nome proporcional, e cards ocupam as vagas livres |
| EX-17 | Lista de alertas | largura | TELA | `P/explore_page_alerts.dart`: uma coluna, `CntRangeBar` na largura toda | 6+6 é divisão aceita (`padroes` 1.1) | Duas colunas. Limiar é D7 |
| EX-18 | Fundos, comparador, alertas | estados | TELA | Sem história em `lib/widgetbook` | História em 390, 768, 1200 e 1440 no grupo Telas (`padroes` 7) | Criar histórias com os estados da tabela acima |

### Independência financeira

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|---|
| EX-19 | Página | componente | TELA | `P/fire_simulator_page.dart:323-396`: rolagem, margens e espaços próprios. Margem para em 24 | Toda página é `CntPageScaffold` (`telas` regra 1). Margem 32 a partir de 1440 (`padroes` 1.1) | Migrar para `lead`, `body` e `status`, sem mudar a ordem dos blocos |
| EX-20 | Falha sem dado | estados | TELA | `P/fire_simulator_page.dart:92-98`: rolagem com recuo de 16 | Falha de página no andaime, tamanho `page` | Usar `status: error` |
| EX-21 | Cabeçalho | hierarquia | TELA | `P/fire_simulator_page.dart:339-342`: segundo título de página, "Independência financeira", sob "Simulador FIRE" da moldura | O título mora no cabeçalho da moldura (`padroes` 1.3) | Um título só. O nome é D1 |
| EX-22 | Parâmetros e projeção | hierarquia | TELA | `P/fire_simulator_page.dart:368-372`: divisão 4:7 e vão de 32 | 4:7 deve migrar para divisão aceita, com vão de 24 (`padroes` 1.1) | 4+8, com os parâmetros no lado menor. É a 8+4 espelhada |
| EX-23 | Carregando | estados | TELA | `P/fire_simulator_page.dart:378-393`: resultado, renda e Magic Number não existem durante a carga | O esqueleto tem a forma do conteúdo (`padroes` 2) | Esqueleto por bloco |
| EX-24 | Valores ocultos | estados | TELA | `W/fire_answer.dart:120-133`, `_projection.dart:35-39`, `_magic.dart:31-32`, `_controls.dart:97`: frase no lugar da estrutura, e os deslizantes somem | A estrutura fica, com máscaras (`padroes` 2) | Decisão D2. A máscara é Categoria A |
| EX-25 | Magic Number vazio | estados | TELA | `P/fire_simulator_page_magic.dart:33-37`: texto solto | `CntEmptyState` | Trocar, tamanho `section` |
| EX-26 | Editar valores | estados | TELA | `P/fire_simulator_page.dart:247-264`: painel sem `unsaved`. `_controls.dart:205, 251`: erro só ao enviar | "Descartar alterações?" e validação ao sair do campo (`padroes` 3) | Passar `unsaved` e validar também ao sair |
| EX-27 | Editar valores | a11y | TELA | `P/fire_simulator_page_controls.dart:230`: `requestFocus` direto | `focusInvalidField` rola até o campo (`padroes` 3) | Trocar a chamada |
| EX-28 | Detalhes dos proventos | componente | TELA | `P/fire_simulator_page_income.dart:55-77`: um texto só, datas sem `CntFormat`, "em N parcelas" sem singular | Pares em `CntKeyValueList` | Trocar por lista de pares e plural correto |
| EX-29 | Premissas do cálculo | componente | TELA | `P/fire_simulator_page_result.dart:58-73`: um texto só | Mesma regra | Lista de pares, e a prosa em `CntReadingWidth` |
| EX-30 | Indicador de renda | componente | TELA | `P/fire_simulator_page_kpis.dart:59-62`: texto montado em `CntMaskedValue` | Dinheiro em `CntAmount` | Trocar |
| EX-31 | Colunas do Magic Number | a11y | TELA | `P/fire_simulator_page.dart:387-391`: limiares 1200 e 700 ignoram a escala do texto | Texto a 200% sem corte (`padroes` 6) | Multiplicar pela escala, como `W/asset_comparison.dart:90` |
| EX-32 | Celular | responsivo | TELA | `P/fire_simulator_page.dart:373-377`: controles depois da resposta e dos indicadores, sem nada fixo | Resumo visível ou de fácil alcance ao ajustar (`openspec/specs/explore-fire-and-tax/spec.md:64`) | Decisão D5 |
| EX-33 | Frases de apoio | largura | TELA | `P/fire_simulator_page.dart:354`, `W/fire_answer.dart:158-160`, `_magic.dart:34`: sem limite de leitura | `CntSize.readingMax` vale para prosa | Envolver em `CntReadingWidth` |
| EX-34 | Magic Number | largura | TELA | `P/fire_simulator_page.dart:387-391`: máximo de três colunas | 3+3+3+3 (`padroes` 1.1) | Quatro colunas. Limiar é D7 |
| EX-35 | Período da projeção | largura | TELA | `P/fire_simulator_page_projection.dart:28`: `expand: true` | Controle do tamanho do conteúdo | Expandir só no celular |
| EX-36 | Projeção e resultado | largura | DS | `lib/core/theme/cnt_chart_theme.dart:122-137`: altura para em 320 a partir de 720 de largura | Nenhuma referência define altura maior | Decisão D6 |
| EX-37 | Página inteira | estados | TELA | Sem história em `lib/widgetbook` | Grupo Telas (`padroes` 7) | História: carregada, carregando, falha, oculta, sem fundos |

### Imposto de Renda

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|---|
| EX-38 | Cabeçalho | hierarquia | TELA | `P/tax_report_page.dart:99-107`: "Imposto de 2026" em `pageTitle` sob o título da moldura | `padroes` 1.3 pede um título. A spec exige "Imposto de 2026" | Decisão D8 |
| EX-39 | Falha | estados | TELA | `P/tax_report_page.dart:406-424`: a escolha do ano está em `lead`, que some no erro. O ano pedido fica no estado, e só dá para repetir o mesmo | A pessoa consegue sair da falha | Levar a escolha do ano para `controls` |
| EX-40 | Atualizando | estados | TELA | `presentation/bloc/tax_report_bloc.dart`, `_load`: emite estado sem relatório a cada nova consulta e conferência | Preservar o relatório durante atualizações (`openspec/specs/explore-fire-and-tax/spec.md:201`) | Separar "atualizando" de "sem dado", com `CntRefreshMark`. Trocar de ano continua com esqueleto |
| EX-41 | Valores ocultos | estados | TELA | `P/tax_report_page.dart:724-731`: um vazio no lugar das três etapas | Estrutura com máscaras (`padroes` 2) | Decisão D2 |
| EX-42 | Painéis sem consulta | estados | TELA | `P/tax_report_page.dart:361-363, 510, 568`: texto solto | `CntEmptyState` | `masked` com "Mostrar valores", ou `unavailable` se o relatório mudou |
| EX-43 | Painéis de edição | componente | TELA | `P/tax_settings.dart:450-461`, `P/tax_forms.dart:183-192`, `P/tax_scenario.dart:145-151`: ações rolam com o conteúdo | Ação principal presa ao rodapé (`padroes` 3) | `footer` do painel com `CntActionBar(footer: true)` |
| EX-44 | Painéis de edição | a11y | TELA | `P/tax_forms.dart:370-414`: `_TaxField` sem erro. Uma nota no fim em `P/tax_settings.dart:445-448`, `P/tax_forms.dart:194-197`, `P/tax_scenario.dart:152-155` | Erro sob o campo e foco no primeiro inválido (`padroes` 3) | Dar `error` ao campo e usar `focusInvalidField`. A regra de validação não muda |
| EX-45 | Ajustes: movimento | componente | TELA | `P/tax_settings.dart:397`: "Data (AAAA-MM-DD)" digitada | `CntDateField` | Trocar. O formato gravado continua |
| EX-46 | Informes: hora | componente | DS | `P/tax_forms.dart:340`: hora em texto "HH:mm" | O sistema não tem campo de hora | Decisão D9 |
| EX-47 | Informes e ajustes | a11y | TELA | `P/tax_forms.dart:357-365`, `P/tax_settings.dart:293, 398`: valor e quantidade sem teclado numérico | Teclado certo por tipo (`padroes` 3) | Definir o teclado. Manter `CntTextField`, que separa vazio de zero |
| EX-48 | Ajustes: busca | componente | TELA | `P/tax_settings.dart:236-246`: busca em campo comum | `CntSearchField` | Trocar |
| EX-49 | Envio de arquivo | componente | TELA | `P/tax_forms.dart:128-132`, `P/tax_settings.dart:326-330`: só um botão | `CntFileDrop` | Trocar. O botão continua dentro dele |
| EX-50 | Opções de seleção | vocabulario | DS | `P/tax_forms.dart:162, 254`: "✓" escrito no rótulo | Estado por ícone com texto, não por caractere | Opção de `CntSelect` com ícone de estado |
| EX-51 | Ajuda de importação | vocabulario | TELA | `P/tax_settings.dart:338-345`: "grant/buy/sell/expire" e exemplo JSON sem estilo. `P/tax_forms.dart:351`: "(document:código)" | Texto em português e estilo do tema | Explicar em português. O código fica no exemplo. Bloco de código não existe no DS |
| EX-52 | Meses em frases | vocabulario | TELA | `P/tax_report_page.dart:266-279`: "Revisar Jan" | Mês abreviado em minúscula (`padroes` 4.1) | Minúscula no meio da frase |
| EX-53 | Separadores | vocabulario | TELA | `P/tax_report_page.dart:503`, `P/tax_ledger.dart:298, 345`: "·" com espaço duplo | "·" com um espaço, como na prancha Componentes | Um espaço de cada lado |
| EX-54 | Vendas do mês | componente | TELA | `P/tax_ledger.dart:330-347`: linha concatenada e valor em `Text` | Dinheiro em `CntAmount`, dado tabular em colunas | Linha com colunas e `CntAmount` |
| EX-55 | Vazios | estados | TELA | `P/tax_ledger.dart:118-127` (nota), `P/tax_settings.dart:248`, `P/tax_forms.dart:247` (texto) | `CntEmptyState` | Trocar. `filtered` quando houver filtro |
| EX-56 | Textos para a declaração | estados | TELA | `P/tax_copy_drawer.dart:108-122`: sem resultado, usa `unavailable`, e o paginador recebe zero páginas | `filtered` com "Limpar filtros" | Trocar e esconder o paginador |
| EX-57 | Meses carregando | estados | TELA | `P/tax_dashboard.dart:219-223`: 6 ou 2 colunas, alturas de 600 e 200. A grade real usa 6, 4, 3 ou 2 (`:20, 62-65`) | O esqueleto não muda de forma ao carregar | Usar a mesma conta de colunas |
| EX-58 | Remover direito ou crédito | estados | TELA | `P/tax_forms.dart:291-296`, `P/tax_settings.dart:404-412`: some sem volta | "Desfazer" (`padroes` 2) | Aviso com "Desfazer" enquanto o rascunho está aberto |
| EX-59 | Copiar texto | a11y | TELA | `P/tax_copy_drawer.dart:153-182`: só troca ícone e rótulo | "Copiado" é anunciado (`docs/design-system/acessibilidade.md`, roteiro do imposto) | Região viva no botão |
| EX-60 | PDF | token | DS | `P/tax_document.dart`: 3 corpos (81, 189, 745), 2 raios (242, 733), 8 recuos (88, 96, 106, 108, 127, 180, 729, 730). A soma confere com o verificador | `telas` 13 manda manter | Decisão D3 |
| EX-61 | Meses | largura | TELA | `P/tax_dashboard.dart:20-21`: no máximo 6 colunas | A spec pede usar a largura disponível | Incluir 12 em `_columns`, com a regra que já existe |
| EX-62 | Cálculo do mês e resumo | largura | TELA | `P/tax_balance.dart:56-70`, `P/tax_export.dart:50`: listas limitadas a 680, com vazio à direita | 4+4+4 é divisão aceita | Modalidades lado a lado. Limiar é D7 |
| EX-63 | Notas e explicações | largura | TELA | `P/tax_balance.dart:187-195, 302-305`, `P/tax_ledger.dart:342`: prosa sem limite | `CntSize.readingMax` | `CntReadingWidth` |
| EX-64 | Página e painéis | estados | TELA | Só `TaxPeriodCard` vazio tem história | Grupo Telas (`padroes` 7) | História da página e dos quatro painéis |

## Largura acima de 1440

Conta usada: janela, menos 252 da barra lateral, menos 64 de margens. Em 1920 sobram 1604. Em 2560 sobram 2244. Com a barra recolhida em 76, são 1780 e 2420.
Hoje o teto de 1680 só pesa em Explorar e no imposto, e com a barra aberta só depois de 1996. A tela de independência não usa o andaime e já ocupa tudo.

### Explorar ativos
- Estica bem: abas, barra de filtros, tabela de fundos (`tableMinWidth: 1000`), gráfico de DY e ROE na horizontal.
- Precisa refluir: filtros de 2 para 4 colunas (EX-15), coluna do nome e cards do comparador (EX-16), alertas de 1 para 2 colunas (EX-17).
- Lista de ativos: as colunas crescem por proporção e o número se afasta do nome. A coluna do nome deve absorver a sobra, e as numéricas devem ficar juntas à direita (EX-14).
- Precisa de decisão: altura do gráfico (D6) e limiares (D7).

### Independência financeira
- Estica bem: projeção, faixa de indicadores.
- Precisa refluir: 4+8 (EX-22), Magic Number de 3 para 4 colunas (EX-34), período sem esticar (EX-35), prosa com limite (EX-33).
- Fica esparso: renda da carteira com dois indicadores na linha toda, e cascata de quatro etapas com barra máxima de 72. Saída sem medida nova: resultado e renda em 6+6 na mesma linha. Isso muda a posição de um bloco. Entra em D7.
- Precisa de decisão: altura do gráfico (D6).

### Imposto de Renda
- Estica bem: faixa de quatro indicadores, etapas.
- Meses: 12 colunas pedem 12 × 136 + 11 × 8 = 1720. Em 1920 com a barra aberta continua em 6, e com ela recolhida os 1780 bastam. Em 2560 passa a 12. A conta não desconta recuos internos da etapa (EX-61).
- Precisa refluir: modalidades e listas de 680 (EX-62).
- Lançamentos: título à esquerda e valor na outra ponta. Em 2244 a leitura da linha se perde. EX-54 resolve com colunas.
- Precisa de decisão: limiar das modalidades (D7).

## Arquivos que a onda tocaria

### Onda Explorar
- `lib/features/explore_fire_tax/presentation/pages/explore_page*.dart`
- `lib/features/explore_fire_tax/presentation/widgets/asset_comparison.dart`, `explore_asset_list.dart`, `explore_filters.dart`, `explore_screener.dart`
- `lib/widgetbook/explore_pilot.dart` e uma história nova por aba
- Testes: `test/features/explore_fire_tax/{alert_confirmation,asset_comparison,explore_loading_and_roe_filter}_test.dart`, `test/widgetbook/explore_pilot_test.dart`

### Onda Independência
- `lib/features/explore_fire_tax/presentation/pages/fire_simulator_page*.dart`
- `lib/features/explore_fire_tax/presentation/widgets/fire_answer.dart`
- `lib/widgetbook`: história nova
- Testes: `test/features/explore_fire_tax/{fire_assumptions,fire_progress_unification}_test.dart`, `test/widgetbook/onda8_planejamento_capture.dart`

### Onda Imposto
- `lib/features/explore_fire_tax/presentation/pages/tax_*.dart`
- `lib/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart`, só para EX-40
- `lib/widgetbook`: história nova
- Testes: `test/features/explore_fire_tax/{tax_assessment,tax_report_bloc}_test.dart`, `test/features/{tax_copy,tax_supplement,tax_workspace}_test.dart`, `test/widgetbook/onda8_ir_capture.dart`

### Testes comuns às três: ponto de conflito entre ondas paralelas
- `test/features/explore_fire_tax_product_test.dart` (360, 390, 1200 e 1440)
- `test/features/ux_market_planning_wave_test.dart`
- `test/features/explore_fire_tax/risk_fire_ir_back_and_type_test.dart`
- `test/features/privacy/personal_figures_mask_test.dart`
- `test/core/copy/displayed_copy_test.dart`
- `lib/widgetbook/loading_page_preview.dart`

Nos testes desta área não encontrei caso em 1920 nem em 2560. Cada onda cria os seus, em arquivo próprio.

## Decisões do responsável

| # | Pergunta | Opções | Recomendação |
|---|---|---|---|
| D1 | Qual o nome da tela `/fire`? | a) "Independência financeira" na moldura e na navegação. b) "Simulador FIRE" nos dois | a). É o nome em português, e o título repetido da página sai |
| D2 | Com valores ocultos, o que aparece na independência e no imposto? | a) Manter as frases de hoje. b) Estrutura com máscaras, sem edição. c) Manter e só acrescentar "Mostrar valores" onde falta | b), por seguir `padroes` 2. Mexe na máscara, que é Categoria A, e a pendência já está em `pendencias.md`. Sem resposta, fazer só c) |
| D3 | Os 13 literais do PDF ficam? | a) Ficam, como `telas` 13 diz. b) Viram constantes de impressão com nome no tema | a) nesta mudança. O papel tem escala própria |
| D4 | O formulário de alerta mantém três campos na linha? | a) Mantém, como exceção para formulário de uma linha. b) Uma coluna, com par só em condição e preço | b), por seguir `padroes` 3 |
| D5 | No celular, a resposta fica visível enquanto se ajusta? | a) Resumo fixo de uma linha. b) Resposta curta repetida junto aos parâmetros. c) Como está | b). Não cobre a tela nem muda a ordem dos blocos |
| D6 | O gráfico ganha altura acima de 1440? | a) Quarta faixa em `CntChartTheme`, com largura e altura definidas por você. b) Mantém 320 | a). Vale para todas as áreas. Os dois números são seus |
| D7 | A partir de que largura entram 4 filtros, 4 cards de Magic Number, 2 colunas de alertas, 3 modalidades e resultado ao lado de renda? | a) Um limiar único do sistema. b) Largura mínima por item, como na grade de meses. c) Sem mudança | b). Respeita o texto ampliado. As larguras mínimas são suas |
| D8 | No imposto, qual título fica? | a) A moldura mostra "Imposto de 2026". b) Os dois, como hoje. c) O da página vira título de seção | c). A frase exigida pela spec continua na tela |
| D9 | O sistema ganha campo de hora? | a) `CntTimeField` na onda 1. b) Mantém texto com máscara e erro sob o campo | b). Há um só uso nesta área |
| D10 | Que vazio usar em comparador e alertas ainda não iniciados? | a) `first`, que troca a cena para a de início. b) `unavailable`, com a cena que `telas` 11 pede | a). O sentido é convidar a começar |

Alinhamento de spec, sem decisão visual: `openspec/specs/explore-fire-and-tax/spec.md:110` pede `—` para campo ausente. O código e `telas` usam "N/D". O delta deve atualizar a frase.

Continuam sem revisão em `docs/design-system/pendencias.md`: critérios de "feito" e selos do imposto, simulação ao soltar o deslizante, momento só com meta confirmada, barra de 52 semanas no alerta e confirmação ao excluir alerta.

Fora do design system, só registro: a projeção é calculada no `build` (`P/fire_simulator_page.dart:288`), e o Magic Number também (`_magic.dart:68-72`). O `AGENTS.md` proíbe. Não entra nesta mudança.

## Não verificado
- Nada foi renderizado. As conclusões de largura vêm da leitura do código e de conta.
- Leitor de tela, texto a 200%, contraste e aparelho real.
- Prints do responsável em tela grande: não chegaram a esta tarefa.
- Formato real das datas de proventos na independência.
- Se o catálogo de Explorar informa a hora do dado. O estado do bloc não guarda essa hora.
- Se os estados de Explorar têm uma causa pronta para passar em EX-09.
- `catalog_check.cjs` e `flutter test` não foram executados. `literals_check.cjs` e `material_check.cjs` passaram.
