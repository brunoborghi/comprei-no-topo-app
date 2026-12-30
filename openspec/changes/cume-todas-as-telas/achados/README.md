# Achados das 15 ondas: visão única

Resumo de `onda-2.md` a `onda-15.md`, da seção "Achados, Onda 1" de `tasks.md` e de `decisoes.md`. Escrito em 29/12/2026, no ramo `claude/cume-integracao`.

Como ler:

- Cada linha cita a onda de origem. O detalhe está em `onda-N.md` (onda 1: fim de `tasks.md`).
- Nada aqui foi conferido de novo no app. A única conferência feita foi uma busca de texto em `lib/` para achar o arquivo de cada texto da seção 3.
- Em 30/12/2026 a onda 16 conferiu no código o que a onda 15b fechou e marcou cada linha em negrito, no fim. As linhas sem marca continuam como estavam. O que segue aberto está em `docs/design-system/pendencias.md`.
- Os arquivos de achados foram escritos em momentos diferentes, antes da integração. Onde dois se contradizem, a linha diz.

## Contradições entre arquivos

| # | Assunto | Um diz | Outro diz | O que conferir |
|---|---|---|---|---|
| C1 | Nome de `/fire` na navegação | Onda 11: `AppDestination.fire` ainda diz "Simulador FIRE", e isso fica para a onda 15 | Onda 15: `AppDestination` já diz "Independência financeira", e "Simulador FIRE" continua só na busca | Os três testes que a onda 11 lista com o nome antigo, e `catalog_fixtures.dart`, que a onda 15 diz estar com o nome antigo **Resolvido: a navegação diz "Independência financeira". "Simulador FIRE" segue só como palavra da busca, em `cnt_terms_test.dart` e em `catalog_fixtures.dart`.** |
| C2 | "Ocultar valores" no cabeçalho | Onda 14: o cabeçalho ainda diz "Ocultar valores pessoais" | Onda 15: "Ocultar valores" vale no cabeçalho e na barra de comandos | A busca em `lib/` não acha mais "Ocultar valores pessoais". A nota da onda 14 parece vencida **Resolvido: vale a onda 15.** |
| C3 | Valor e indicadores na mesma linha | Onda 2: "hoje só esta usa" | Onda 6: o arranjo se repete em mais de uma tela e no catálogo | Quantas telas usam. A onda 1 pôs o limite em três para virar componente |
| C4 | Detalhe da posição (D8) | Onda 3: colunas por `CntStatStrip.itemMax` (392) | Onda 4: `CntFlowGrid` com mínimo de 320 (`CntPageScaffold.asideMin`) | Se são dois lugares (painel da lista e Raio-X) ou a mesma decisão com duas medidas **Resolvido: 392 nos dois lugares (R-07, 15b.14).** |
| C5 | Componente com "N/D" | Onda 1: `CntMarketData` | Onda 10: `CntMarketValue` | Se é a mesma peça. O arquivo citado pela onda 4 é `cnt_market_data.dart` |

## 1. Pedidos a `lib/core` (PR de fundamentos)

Ordenado pelo número de ondas. Pedidos do mesmo tipo no mesmo componente estão numa linha.

| # | Componente ou arquivo | O que falta | Ondas | Tela incompleta sem isso |
|---|---|---|---|---|
| 1 | `CntChartFrame`, `CntDividendLadder` (`cnt_dividend_ladder.dart:193`), `CntDriftChart`, `CntMarketData` / `CntMarketValue` (C5), `CntTreemap`, `CntFundamentalsBarChart` ("s/d") | Travessão no lugar de "N/D" e "s/d" (V-09) | 1, 4, 7, 9, 10, 11 (6) | Raio-X (escada, tarefa 4.5), Risco e metas, Panorama (Focus), Explorar (lista e gráfico "DY e ROE"), Independência **Fechado em 15b.1.** |
| 2 | Estado da carteira: `PortfolioView` e `PortfolioReadFailure.staleSince` (`lib/shared/portfolio/portfolio_read_status.dart`, fora de `lib/core`) | Guardar a hora da última leitura da carteira. Hoje só há `lastQuotesUpdatedAt`, que é a hora das cotações | 2, 6, 11, 13 (4) | Meus ativos, Extrato, Proventos (PE-13), Independência, Travessia: o aviso de dado antigo sai sem hora **Fechado em 15b.8: `PortfolioView.lastReadAt`.** |
| 3 | Componente novo: valor principal e indicadores na mesma linha (G-02 c) | Não há componente. Cada tela monta a composição | 1, 2, 6 (3) | Visão geral, Proventos, Extrato. Ver C3 |
| 4 | `CntFormat` | Casas iguais para "Dívida líquida" ao lado de receita (ou em `CntSmallMultiples`); volume compacto ("18,4 mi") e formato de índice; lista de meses de três letras | 4, 8, 6 (3) | Raio-X (4.5), Mercado (ME-17), Proventos (mapa anual) **"Dívida líquida" fechada em 15b.2. Volume, índice e meses seguem abertos.** |
| 5 | `CntDateField`, `CntSelectField` | Parâmetro `focusNode`. As telas envolvem o campo num `Focus` | 5, 12 (2) | Registro, Imposto: funciona, com contorno |
| 6 | `CntNotice` (e a mensagem padrão de `CntOfflineNotice`) | Limite de leitura de 680. As telas usam `CntReadingWidth` em volta | 12, 15 (2) | Imposto, Administração. Vale para toda tela com o aviso de conexão |
| 7 | Cabeçalho de camada em página cheia (TM-05, TM-24) | Não há componente comum. Há dois locais: o do fechamento (onda 13) e `_LayerPage` em `lib/app/cnt_command_bar.dart` (onda 15) | 13, 15 (2) | Travessia (fechamento do mês), consulta e calendário abertos pela barra |
| 8 | `CntTerm` | "Distância do topo" de `CntSummitChart` como termo com ajuda (VG-25, texto a aprovar); LPA, VPA, margem EBITDA e CAGR sem termo; Volatilidade anual e Beta com texto que fala da carteira | 2, 10 (2) | Visão geral, Explorar (comparador) |
| 9 | `PortfolioReadFailure` e `CntOfflineNotice` | A falha não diz se foi de conexão (VG-17). Sem conexão e com leitura falha, os dois avisos aparecem juntos, cada um com nova tentativa. `PortfolioReadFailure` não aceita tamanho (VG-15) | 2, 3 (2) | Toda tela com carteira. Pendências usa `CntLoadFailure` direto **Aviso único e causa fechados em 15b.9. O tamanho segue aberto.** |
| 10 | `CntFlowGrid` | Cards em par ficam com a mesma altura, e sobra espaço sob o mais baixo. A onda 6 relata o mesmo efeito (rosca e pagadores) como escolha | 2, 6 (2) | Visão geral, Proventos |
| 11 | `CntPageScaffold`: rodapé preso opcional (RI-27) | Não existe | 7 | Risco e metas: soma das metas (7.6) e ações das notas (RI-18) **Rodapé e soma das metas fechados em 15b.4. As ações das notas seguem no cabeçalho.** |
| 12 | `CntPageScaffold`: `aside` antes de `body` ao empilhar | `aside` vem sempre depois. `PanoramaSplit` faz a regra na tela | 9 | Panorama: taxas, totais do fluxo e tabela do Focus |
| 13 | `CntCorrelationMatrix` | A frase (`_board`) aparecer só com `CntReadings` quando não há célula em foco (RI-12); função pública para a largura da grade | 7 | Risco e metas (7.5) **Frase fechada em 15b.3. A largura pública segue aberta.** |
| 14 | `CntDriftChart` | Título padrão e coluna "Diferença" passarem a "Desvio" (V-02) | 7 | Risco e metas **Fechado em 16-f.** |
| 15 | `cnt_analytical_charts.dart`, `cnt_badge.dart`, `cnt_dividend_ladder.dart`, `cnt_heat_grid.dart` | "Anunciado" e "Previsto" passarem a "A receber" (V-01), com imagens novas | 6 | Proventos: a barra diz "Previsto" e os cartões dizem "A receber" **Fechado em 16-f.** |
| 16 | `CntInvestorFlowChart` | Um nome e um formato só (ME-31); expor as cores das séries (`_ordered` é privada) | 9 | Panorama, Fluxo B3 |
| 17 | `CntSectionCard.subtitle` | Limite de leitura. O Panorama usa `MarketSourceLine` | 9 | Panorama |
| 18 | `CntDialog` | Cabeçalho e ações presos, e largura que muda com o conteúdo (AT-34) | 5 | Registro continua em `Dialog` |
| 19 | `CntNumberField` | Ação dentro do campo; `suffix` só aceita texto (AT-35) | 5 | Registro: "Usar preço atual" fica abaixo do campo |
| 20 | `CntQuoteTile.row` | Tirar o `FittedBox` preso a 2/5 da linha (ME-09) | 8 | Mercado: cenário "Preço na lista da carteira" |
| 21 | `CntChartTheme` | Alturas nomeadas das velas, 460 e 380 (ME-11) | 8 | Mercado |
| 22 | `CntPagedList` | Aceitar grupos (D9) | 6 | Extrato: mês preso ao topo |
| 23 | `CntFilterBar` | Constante pública para o limite de 460 da busca | 6 | Extrato e Mapa repetem o número |
| 24 | `CntQueryPanel` | Aceitar a causa da falha (EX-09) | 10 | Explorar, aba Buscar ativos |
| 25 | `CntFundamentalsBarChart` | DY com duas casas fixas; a tela usa uma (EX-03) | 10 | Explorar, comparador **Sem objeto: a tela usa duas casas (R-06).** |
| 26 | `CntFireProjectionChart` | Com `isMasked`, ainda escreve o ano da chegada e desenha a meta | 11 | Independência usa `_MaskedProjection` **Fechado em 15b.17.** |
| 27 | `CntSliderField` | Variante para valores ocultos | 11 | Independência usa `_MaskedSlider` |
| 28 | `CntPreferenceSwitch` | Estado de erro | 12 | Imposto: residência fiscal e "Incluir este informe" |
| 29 | Opção de seleção | Ícone de estado (EX-50). O "✓" está escrito no rótulo | 12 | Imposto, informes |
| 30 | `cnt_income_stairs.dart` (`:228`, `:710`) | `CntMotion` no lugar de `Curves.easeOut` e `Curves.easeInOut` (DS-43) | 13 | Travessia (13.5) **Fechado em 15b.5.** |
| 31 | `cnt_journey_timeline.dart` | Em 2560 a data fica a mais de 1.500 px do título | 13 | Travessia, lista de marcos |
| 32 | `CntDivider` | Cor e variante de moldura | 15 | Barra lateral usa `_ChromeDivider` |
| 33 | `CntSearchField` | Variante sem borda e papel `command` (TM-25) | 15 | Barra de comandos mudou de desenho **Fechado em 15b.6: `CntSearchField.command`.** |
| 34 | `CntSelectField` | Tamanho `sm` (`telas.md` 15) | 15 | Revisão da importação |
| 35 | `CntLoadFailure` | Mais de uma ação secundária | 15 | Falha da IA: "Cancelar importação" fica abaixo |
| 36 | `CntEmptyPortfolioState` | Usar `CntLinkCard` nas opções (VG-21) | 2 | Vazio da carteira |
| 37 | `CntReturnsTable` | Largura máxima da faixa interna | 2 | Pendências, histórico de rentabilidade |
| 38 | `CntVoice.newSummit` | Entregar título e apoio separados | 2 | Visão geral |
| 39 | `CntAllocationBar` | Esqueleto do modo `compact` | 3 | Meus ativos desenha o próprio |

Fora de `lib/core`, pedido pelas ondas para o mesmo PR ou sem dono:

| Arquivo | O que falta | Ondas |
|---|---|---|
| `test/support/cume_widths.dart` | `cumeProblems` e `testCume` só enxergam `CntCardSurface`, `CntDataGrid` e `CntMetricGrid`. Incluir `CntDataRow` (3) ou aceitar o bloco da tela como parâmetro (8). As ondas 5 e 14 também não usam `testCume`, por serem camadas ou telas fora da moldura | 3, 8 (e 5, 14) |
| `lib/shared/portfolio/portfolio_filters.dart` | Espaços escritos no código (VG-28). Chave "Datas-Com", quando a lista diz "Data-com" (ME-26) | 2, 9 **"Data-com" fechado em 15b.18. VG-28 segue aberta.** |
| `tool/charts/tv_chart_check.cjs` | Casos de roda, Ctrl + roda, Esc e mudança de largura | 8 |
| `lib/app/position_chart.dart` | Passar `name` e `onEscape` à ponte das velas | 8 |
| `lib/features/assets/domain/services/position_insights.dart` | "Ativo e peso" no menu "Ordenar" virar "Ativo" | 3 **Fechado em 15b.18.** |
| `lib/features/portfolio/presentation/bloc/portfolio_commands.dart` | "Metas de alocação salvas." virar "Metas salvas" (D7) | 7 **Fechado em 15b.11.** |
| `explore_catalog_bloc.dart` | Campo com a causa da falha em Fundos (EX-09) | 10 |
| `PriceAlertsState` | Separar erro de salvar, excluir e carregar (EX-05) | 10 |
| Estado do calendário (Panorama) | Guardar quando a agenda foi lida | 9 |
| `lib/widgetbook/analysis_preview.dart`, `test/core/widgets/filter_controls_test.dart` | Deixar de usar `LedgerDateRange`, que a tela não usa mais | 6 |
| Contrato da API | Publicar os valores de Origem e Situação (D6) e os de classe aceitos no filtro do histórico | 6 |

## 2. Decisões para o responsável

Uma linha por escolha feita sem decisão escrita, ou que desvia de uma decisão.

| Onda | O que foi feito | Alternativa |
|---|---|---|
| 1 | Coluna lateral desce com texto acima de 130% só com `fill: true` (VG-10) | Valer para todas as telas |
| 1 | Inventário do `material_check.cjs` regravado maior, com 7 controles em `lib/app` e 37 no catálogo | Corrigir os controles antes de regravar |
| 1 | `cumePending` no lugar de `skip`. Teste verde não quer dizer tela conferida | Nenhuma citada |
| 1 | Nove pranchas mudaram, porque cada componente tem uma só | Prancha nova por variante, como o texto da onda previa |
| 2 | Primeiro bloco de cada visão no `body`, ao lado da coluna lateral. Os outros oito em `after` | Todos em `after`, com um vão sob o gráfico |
| 2 | Pares de M-12: em Técnica a atribuição fica sozinha | Par com a alocação |
| 2 | Em 1440 os indicadores usam o rótulo curto ("Investido", "Proj. 12m", "YoC"). Seletor de visão abaixo do valor | Nome completo, como em 1920 |
| 2 | VG-22: `CntRecord` com `CntSize.logoMd` | `CntAssetCell`, que não recebe setor nem peso |
| 3 | Exceção a G-02 em 1440: "Distância do topo" fica abaixo do saldo. Fica ao lado em 1200, 1920 e 2560. Vem dos mínimos 480 e 340 | Ao lado em 1440, com o valor abreviado ("214,9 mil") **R-05: fica assim.** |
| 3 | "% da carteira" virou coluna de 96. Os mínimos da tabela subiram 96 (1026, 1356 e 1626) | Manter na segunda linha da posição |
| 3 | Cotação, custo e resultado em reais em branco na linha da classe | Mostrar as somas, que têm bases diferentes |
| 3 | Fundo da classe aberta saiu | Manter o fundo |
| 3 | Tabela ocupa no mínimo 60% da altura ou 12 linhas, o maior (AT-13) | Outro mínimo |
| 3 | Detalhe da posição: colunas por `CntStatStrip.itemMax` (392). Ver C4 | Medida nova **R-07: 392 nos dois.** |
| 4 | Detalhe da posição no Raio-X: mínimo de 320 (D8). Ver C4 | 392, como a onda 3 **R-07: 392 nos dois.** |
| 4 | Risco do ativo usa `CntTerm.quedaMaximaMensal` (AT-29) | "Queda máxima" sem a ressalva mensal |
| 4 | Uma só nova tentativa por falha do perfil, no preço ou no aviso do cabeçalho | Botão em cada bloco |
| 4 | Teste "BBAS3 sem perfil" mudou: falha de rede mostra falha, e não "Análise indisponível" | Manter o teste antigo |
| 5 | Campo vazio só é cobrado ao enviar | Cobrar ao sair do campo |
| 5 | Data e taxas, tipo e classe, código e categoria em uma coluna. Quantidade e preço, curva e taxa seguem em par | Manter todos em par |
| 5 | Ação de Produtos sem código no fim do formulário | Presa ao rodapé |
| 5 | Registro e Produtos sem aviso próprio de conexão | Aviso na camada |
| 5 | Salvar produto com a lista sem ler não foi bloqueado | Bloquear, que seria regra nova |
| 6 | Valor e indicadores lado a lado a partir de 960. 6 + 6 e 4 + 8 quando oito colunas guardam a tabela de pagadores. Resumo e "A receber" do Extrato dividem a linha a partir de 1200 | Outras medidas (G-01 não dá número) |
| 6 | "Frequência e média" sempre aberta ao lado da grade. Recolhível abaixo de 1400 | Recolhível sempre |
| 6 | Rosca com a lista da tela (PE-05) | `showList` do componente, que junta classes em "Outros" e não filtra |
| 6 | Valor unitário com as mesmas casas em todas as linhas, de duas a seis | Casas por linha |
| 6 | `CntDelta` só no valor principal da Análise | No histórico, que não traz variação |
| 7 | Barra e legenda das metas param em 392. O inventário sugeria 5 + 7. Onde a tabela não chega a 860 (1440), a legenda fica em cima e sobra espaço à direita | 5 + 7, com coluna de cerca de 900 px em 2560 **R-11: fica assim.** |
| 7 | Correlação: par com as amostras em 1440 e 1920, três blocos em 2560. Limite entre lista e grade conta uma coluna a menos | Regra anterior |
| 7 | Amostras abertas e em páginas ao lado da correlação. Sozinhas, fechadas | Sempre fechadas |
| 7 | Soma das metas é região viva no fim do card | Rodapé preso (D4), que depende de `lib/core` **Fechado em 15b.4: rodapé preso durante a edição.** |
| 7 | "Cancelar" e "Salvar notas" ficaram no cabeçalho | Rodapé (RI-18), que pede `MODIFIED` **Fechado na onda 16: rodapé preso durante a edição (`onda-16-g.md`).** |
| 7 | Um título para falha de leitura e de gravação das notas | Dois títulos, com o estado separando |
| 8 | Altura mínima das velas é 460 também com RSI ou MACD. Era 540 | 540 com indicadores. M-05 não distingue **R-09: 540 com indicadores.** |
| 8 | "Brasil no exterior" passa de quatro colunas para quantas couberem. Há mais consultas | Manter quatro |
| 8 | Tela cheia cobre a janela do app, sem acionar a do navegador | Acionar a do navegador, que M-07 não pede |
| 9 | Divisão por seção (D6): ver a tabela em `onda-9.md`. No Focus, 4 + 8 só em 2560 | 4 + 8 também em 1920 |
| 9 | Títulos dos gráficos do Focus ficaram em `heading()` (ME-28) | Dois `CntSectionCard`, que desalinham |
| 9 | Tabela do Tesouro com páginas (ME-32) | Lista inteira |
| 9 | Dois testes compartilhados mudaram: `displayed_copy_test.dart` e `news_selic_raiox_drawer_test.dart` | Manter |
| 10 | Larguras mínimas (D7): filtros 299, cartões do comparador 216, condição e preço do alerta 269, alertas em duas colunas 520. A onda diz que 520 é a escolha menos direta | O responsável pode trocar qualquer uma |
| 10 | Tabela volta a aparecer com texto grande quando a área comporta | Lista acima de 114%, como antes |
| 10 | DY com uma casa em lista, fundos, filtros e comparador (EX-03). `padroes.md` 4.1 não cita o DY | Duas casas, como no gráfico **R-06: duas em tudo.** |
| 10 | Valor de mercado com uma casa no comparador | Duas, como antes **R-06: duas.** |
| 11 | Mínimos: 320 nos cartões do Magic Number, 720 no resultado ao lado da renda, `itemMax` nos indicadores | Outras medidas |
| 11 | Projeção e Magic Number continuam calculados no `build` | Tirar do `build`. O desenho deixa fora **Fechado em 15b.16.** |
| 12 | Larguras mínimas (D7): modalidades 320, cascatas 720, texto e lista do resumo 680, meses 136 com até 12 colunas | Outras medidas |
| 12 | Durante a atualização do mesmo ano, o relatório anterior só serve para ler | Permitir editar, simular, copiar e gerar |
| 12 | Falha na atualização do mesmo ano tira o relatório anterior da tela | Manter o relatório. Os testes do bloc exigem tirar |
| 12 | Falha da primeira consulta não mostra o seletor de ano | Mostrar |
| 12 | Detalhe de cada registro e avisos do mês ficam ocultos, por serem texto livre da API | Mostrar **R-10: fica assim.** |
| 12 | Máscara da hora aceita segundos (D9) | Só hora e minuto |
| 13 | Topos em 1200 com a barra aberta: de três colunas de 289 para duas de 442 | Três, abaixo do mínimo de 300 |
| 13 | Topos passa de quatro colunas só quando uma coleção tem mais de quatro peças | Sempre encher a largura |
| 13 | Trocar de aba com a página rolada leva ao começo da aba | Manter a posição |
| 13 | Hábitos: as três sequências viram coluna lateral, de 320 a 392 | Uma coluna |
| 13 | Bola de neve: cada card para em 392 | Dividir a largura toda |
| 13 | TM-11: desenhos locais mantidos | `CntMonthStrip` e `CntSplitBar`, que não servem |
| 14 | Boas-vindas com movimento reduzido aparecem paradas e somem depois de 1,56 s. Antes não apareciam | Não mostrar: devolver `&& !reduceMotion` a `greet`, em `auth_login_gate.dart`, e o teste **R-04: não aparecem.** |
| 14 | Foco depois de pular vai ao primeiro controle da tela, que é da moldura | Primeiro controle da página |
| 14 | O portão não remonta mais a tela por baixo | Estrutura anterior |
| 14 | Apoio da entrada passou de 520 para 680 (TM-12) | 520 |
| 14 | `auth_account_button.dart` mudou, fora da lista de arquivos da onda | Não tocar |
| 15 | Barra de comandos usa `CntSearchField` como é: poço, borda e 14 px, no lugar do campo liso de 17 px | Esperar a variante (TM-25) **R-08: voltou ao campo liso.** |
| 15 | `CntSelectField` no tamanho comum, até 392, na revisão da importação | Tamanho `sm` |
| 15 | Prancha de `CntCommandBar` não foi regravada | Regravar no CI, no Linux |

## 3. Textos novos para ler

O arquivo vem do achado quando ele cita. Onde está "busca", o achado não cita o arquivo, e o caminho foi achado por busca do texto em `lib/`.

| Onda | Texto | Arquivo |
|---|---|---|
| 1 | Ajudas de ROIC, margem líquida, dívida líquida/EBITDA, liquidez corrente, desvio da meta, ocultar valores e queda máxima por mês | `lib/core/copy/cnt_terms.dart` (busca) |
| 1 | "Do topo" em `CntTerm.distanciaDoPico` (V-04) | `lib/core/copy/cnt_terms.dart` (busca) |
| 2 | Rótulos curtos "Investido", "Proj. 12m", "YoC". Já existiam em `CntTerm` | `CntTerm` |
| 2 | Ajuda de "Distância do topo": não escrita, espera aprovação (VG-25) | `lib/core/widgets/charts/cnt_summit_chart.dart` |
| 3 | Título da coluna do nome e coluna "% da carteira" | Não citado. "% da carteira" aparece em vários arquivos |
| 5 | "Curva de juros" e "Taxa". Nomes das categorias | `lib/features/assets/presentation/widgets/custom_products_overlay.dart` e `quick_composer_sheet_custom.dart` (busca) |
| 5 | "CDI (13,15%) e IPCA (4,50%)": texto antigo, pode estar vencido | Produtos sem código. Arquivo não citado |
| 7 | "Desvio da meta" | `lib/core/copy/cnt_terms.dart` (busca) e `AllocationGaps` |
| 7 | "Não foi possível confirmar as notas da conta" | `lib/features/risk_cerrado/presentation/pages/risk_cerrado_page_notes.dart` (busca) |
| 7 | "Metas de alocação salvas.": recomendação é "Metas salvas" (D7), não trocado | `lib/features/portfolio/presentation/bloc/portfolio_commands.dart` **Trocado em 15b.11.** |
| 9 | "Cópia local", "Dados de Mercado", "Banco Central e Tesouro Nacional" (V-08) | `lib/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart` |
| 9 | "Data-com" | `lib/features/market_news/presentation/pages/news_focus_page_calendar.dart` (busca) |
| 9 | Aviso de dado antigo do calendário, sem hora | Não citado |
| 10 | "Liquidez", no lugar de "Liquidez média financeira" | Não citado |
| 11 | "Mostre os valores para editar" | `lib/features/explore_fire_tax/presentation/pages/fire_simulator_page_controls.dart` (busca) |
| 11 | "Por mês, no cenário base" | `fire_simulator_page_kpis.dart` (busca) |
| 11 | Linhas de "Premissas do cálculo" | `fire_simulator_page_result.dart` (busca) |
| 11 | Frase do aviso sem conexão | Não citado **R-12: a frase própria saiu.** |
| 12 | Mensagens de campo do Imposto | Não citado. A tela é `tax_report_page.dart` |
| 13 | "Fechar roteiro" | `lib/features/journey/presentation/widgets/journey_closing_flow.dart` (busca) |
| 13 | "Tempo de travessia", "Marcos", "Topos superados", "Constância" | `lib/features/journey/presentation/widgets/journey_header.dart` (busca) |
| 14 | "Movimentações", "Posições", "Versão 128", "Metas" no lugar de "Revisão" | `lib/features/auth/presentation/widgets/account_portfolio.dart` (busca) |
| 14 | "neste dispositivo", quando o resto da conta diz "neste aparelho": não trocado | `account_preference_status.dart` **Trocado em 15b.18.** |
| 15 | "A cópia de segurança que permite desfazer a exclusão ainda não está pronta. Atualize a carteira para continuar." | `lib/features/ai_import_export/presentation/widgets/portfolio_reset_card.dart` (busca) |
| 15 | "A API não respondeu. Cotações, proventos e análises podem não atualizar. Verifique de novo em alguns minutos." | `lib/features/admin/presentation/pages/admin_panel_page.dart` (busca) |
| 15 | "Verificando acesso à administração": mantido | `admin_panel_page.dart` (busca) |
| 15 | "Registrar compra, venda, aporte ou provento" e "Ocultar valores" | `lib/app/cnt_command_bar.dart` |
| 15 | "Independência financeira" e "Independência" (celular) | `AppDestination`, em `lib/core/navigation/app_destination.dart` (busca) |
| 15 | "Cancelar importação" | `lib/features/ai_import_export/presentation/widgets/smart_import_tab.dart` (busca) |

## 4. Requisitos não cumpridos ou cumpridos em parte

| Tarefa ou lacuna | Onda | Situação e motivo |
|---|---|---|
| 1.5, V-09 | 1 | Em parte. Travessão só em `CntSmallMultiples`. "N/D" segue em cinco componentes **Fechada em 15b.1.** |
| VG-15, VG-16, VG-17 | 2 | Abertas. Dependem de `portfolio_read_status.dart` **VG-16 e VG-17 fechadas em 15b.8 e 15b.9. VG-15 segue aberta.** |
| VG-21, VG-25, VG-28 | 2 | Abertas. Arquivos fora da onda. VG-25 espera texto |
| 4.5 | 4 | Em parte. Faltam as casas de "Dívida líquida" e o "N/D" da escada, em `lib/core` **Fechada em 15b.1 e 15b.2.** |
| AT-17 | 4 | Aberta. Cabeçalho do Raio-X segue dentro do card |
| AT-25 | 4 | Aberta. Velas com 320, sem `CntChartTheme.heightFor` |
| AT-26 | 4 | Aberta. Abas rolam com o conteúdo |
| AT-27 | 4 | Aberta. `AnimatedSwitcher`, e não `CntLensFade` |
| AT-28 | 4 | Aberta. `portfolio_assets_dividends_depth_test.dart` fixa o título |
| AT-33 | 4 | Aberta. O texto da prancha não está no repositório |
| AT-34 | 5 | Aberta. `CntDialog` não serve ao registro |
| AT-35 | 5 | Aberta. `CntNumberField` não aceita ação |
| PE-13 | 6 | Aberta. O estado não guarda a hora da leitura **Fechada em 15b.8.** |
| D6, lista fechada de Origem e Situação | 6 | Aberta. O contrato declara texto livre |
| D9, mês preso no Extrato | 6 | Aberta. A recomendação é não prender agora |
| V-01 no núcleo | 6 | Em parte. Os cartões dizem "A receber". Gráficos e grade de `lib/core` dizem "Anunciado" e "Previsto" **Fechado em 16-f.** |
| 7.5 | 7 | Metade. O nome mudou. A frase da Correlação depende de `lib/core` (RI-12) **Fechada em 15b.3.** |
| 7.6 | 7 | Metade. Falta o rodapé preso para a soma das metas (RI-27, D4) **Fechada em 15b.4.** |
| RI-18 | 7 | Aberta. Depende de `MODIFIED` e do rodapé preso **Fechado na onda 16: ações no rodapé e `MODIFIED` escrito. Ver `onda-16-g.md`.** |
| D7, "Metas salvas" | 7 | Aberta. O texto vem de `portfolio_commands.dart` **Fechada em 15b.11.** |
| ME-09 | 8 | Em parte. A coluna cresceu. Preço longo em 1440 ainda sai menor **Fechado na onda 16: ver `onda-16-g.md`.** |
| ME-11 | 8 | Aberta. 460 e 380 seguem escritos na tela |
| ME-17 | 8 | Em parte. Datas em `CntFormat`. Volume e índice não |
| ME-20 | 8 | Aberta. Não corrigido nem investigado |
| ME-26 | 9 | Em parte. O filtro ainda mostra "Datas-Com" **Fechada em 15b.18.** |
| ME-28 | 9 | Aberta. Títulos do Focus em `heading()` |
| ME-31 | 9 | Aberta. Nomes e casas do fluxo divergem entre gráfico e totais |
| ME-34, ME-37, D8 (Resumo do dia) | 9 | Com a onda 15. O Panorama só posiciona o cartão |
| Hora do dado antigo no calendário | 9 | Aberta. O estado não guarda a leitura da agenda |
| EX-09 | 10 | Aberta em Buscar ativos e em Fundos. Faltam `CntQueryPanel` e um campo no bloc |
| EX-05 | 10 | Em parte. A tela separa a origem do erro pelo que ela pediu |
| V-05, EX-21 | 11 | Ver C1. A onda 11 deixou a navegação para a 15, e a 15 diz que fez **Resolvido, ver C1.** |
| Hora do dado antigo na Independência | 11 | Aberta. Mesmo motivo de PE-13 **Fechada em 15b.9.** |
| EX-49, EX-51, EX-58, EX-59 | 12 | Fora das tarefas 12.x |
| EX-50 | 12 | Aberta. Falta o ícone de estado na opção |
| 13.5, DS-43 | 13 | Aberta. O arquivo é de `lib/core` **Fechada em 15b.5.** |
| TM-05 | 13 | Em parte. Só o rótulo "Fechar roteiro" ficou igual |
| Hora do dado antigo na Travessia | 13 | Aberta. `staleSince` não foi usado **Fechada em 15b.9.** |
| TM-24 | 15 | Em parte. `_LayerPage` é local |
| TM-25 | 15 | Aberta. Falta a variante de `CntSearchField` **Fechada em 15b.6.** |
| Tamanho `sm` na revisão da importação (`telas.md` 15) | 15 | Aberta. Falta em `CntSelectField` |
| 15.7 | 15 | Em parte. Falta conferir o aviso de conexão em todas as rotas **Fechada em 15b.7.** |

## 5. Possíveis defeitos antigos encontrados

Vistos no código e não corrigidos.

| Onda | Defeito | Onde |
|---|---|---|
| 5 | Salvar produto pode ficar preso em "Salvando…": `_onCustomProductSaved` não limpa `errorMessage`. Segunda falha com a mesma mensagem não emite estado. Visto na leitura, sem teste | `portfolio_commands.dart` **Reproduzido e corrigido em 15b.10.** |
| 5 | Com a lista sem ler, a conferência de código repetido usa lista vazia | Produtos sem código |
| 5 | Taxas fixas no texto, que podem estar vencidas | Produtos sem código |
| 4 | `PortfolioAssetEntity.pricingLabel` termina sempre em "BRL". O Raio-X corrige só no cabeçalho | Entidade da carteira |
| 4 | Resposta 404 das velas chega como falha de rede. "Sem velas" só aparece com resposta sem preços | Raio-X |
| 3 | Sem conexão e com leitura falha, dois avisos com duas novas tentativas | `cnt_offline_notice.dart`, `PortfolioReadFailure` **Corrigido em 15b.9.** |
| 3 | Esqueleto de `CntAllocationBar` no modo `compact` é mais alto que a legenda | `cnt_allocation_bar.dart` |
| 3 | O catálogo ainda monta uma composição antiga "Meus ativos", sem a página | `widgetbook/main.dart` **A composição não está mais em `widgetbook/main.dart`.** |
| 1 | Controles do Material que já existiam: 7 em `lib/app` e 37 no catálogo | `lib/app`, `lib/widgetbook` |
| 7 | O estado das notas não separa falha de leitura e de gravação | Risco e metas |
| 8 | Preço num `FittedBox` preso a 2/5 da linha | `cnt_quote_tile.dart` |
| 8 | Dica da telha mostra o símbolo da fonte ("^BR20") | "Brasil no exterior" |
| 8 | Sem `name`, o resumo das velas do Raio-X sai sem o nome do ativo | `lib/app/position_chart.dart` |
| 9 | Gráfico e totais do fluxo com nomes e casas diferentes | `CntInvestorFlowChart` |
| 10 | Erro de gravação de uma visita anterior aparece com "Tentar de novo", que só recarrega | `PriceAlertsState` |
| 10 | Texto de Volatilidade anual e Beta em `CntTerm` fala da carteira, e não de um ativo | `CntTerm` |
| 11 | Com valores ocultos, `CntFireProjectionChart` escreve o ano da chegada e desenha a meta | `lib/core` **Corrigido em 15b.17.** |
| 11 | Projeção e Magic Number calculados no `build` | Independência **Corrigido em 15b.16.** |
| 12 | "✓" escrito no rótulo dos informes | Imposto |
| 12 | Linha de registro em 2560: nome e valor em pontas opostas | Imposto |
| 13 | Data a mais de 1.500 px do título em 2560 | `cnt_journey_timeline.dart` |
| 14 | "neste dispositivo" numa peça, "neste aparelho" no resto da conta | `account_preference_status.dart` **Corrigido em 15b.18, e em Arquivos na 16-f.** |
| 6 | `LedgerDateRange` sem uso pela tela | Catálogo e um teste ainda usam |
| 15 | Papel `command` de `CntTextStyles` ficou sem uso | `lib/core/theme` **Em uso desde 15b.6.** |

## 6. Para a onda 16

Citam a onda 16 ou uma tarefa 16.x:

| Origem | O que fazer |
|---|---|
| 15 | Conferir o aviso de conexão em todas as rotas, com tudo integrado (resto de 15.7) **Fechado em 15b.7.** |
| 8 | Atualizar `graficos.md`, `acessibilidade.md`, `pendencias.md` ("Roda do mouse", preço da lista) e `openspec/flutter-overrides.md`, que descrevem o comportamento anterior **Feito em 16.4.** |
| 6 | `MODIFIED` de V-01 em `dividends-and-ledger` (16.6). A especificação vigente ainda pede "Anunciado" **Feito em 16.6.** |
| 14 | Registrar em `padroes.md` a exceção M-11 **Feito em 16.4.** |
| 14 | No catálogo, "Entrada" (`widgetbook/main.dart`) repete as histórias "Entrada e acesso" e "Conta". `CatalogWelcomePreview` ainda é usado pela história nova |

Fechamento sem onda citada no achado:

| Origem | O que fazer |
|---|---|
| 7 | `MODIFIED` do cenário "Edição de notas no mobile", para RI-18 **Feito em 16.6, com as ações onde o código as põe.** |
| 15 | Gerar no CI a prancha de `CntCommandBar`, clara e escura. O artefato `golden-diff` só sai quando a pilha chegar à `main` |
| 11, 15 | Testes com o nome antigo de `/fire` (`privacy_mask_text_and_shell_test.dart`, `shell_command_keyboard_test.dart`, `cnt_terms_test.dart`) e `catalog_fixtures.dart`. Ver C1 |
| 3 | Tirar a composição antiga "Meus ativos" do catálogo e encurtar o nome da história "Meus ativos, tela" |
| 6 | Em 1440 não houve medição. `docs/design-system/pendencias.md` continua valendo para essa largura |
| 1 | Controles do Material em `lib/app` cabiam na onda 15. O achado da onda 15 não diz se saíram |
| 4, 9 | Cartão da IA no Raio-X e Resumo do dia no Panorama ficaram com a onda 15. O achado da onda 15 não cita nenhum dos dois |

## 7. Não verificado

| O quê | Ondas | Observação |
|---|---|---|
| Aparelho real | 11, 12, 14 | Nenhuma onda conferiu |
| Leitor de tela (TalkBack, VoiceOver) | 11, 12, 14 | A ação de pular as boas-vindas foi conferida só na árvore de semântica dos testes |
| Ponteiro com leitor de tela na Web (ME-20) | 8 | Não investigado |
| Navegadores | nenhuma | Nenhum achado cita conferência em navegador. A onda 8 só diz que a tela cheia não aciona a do navegador |
| Capturas de tela | nenhuma | Nenhum achado cita capturas. A tarefa 16.7 (capturas de 2560) está aberta |
| Imagens de referência | 1, 15 | Onda 1 comparou no Windows. As versionadas são as do Linux. A de `CntCommandBar` não foi regravada |
| Quadros em 1440 | 6 | Não medido |
| Quadros em 2560 | 6 | Medido só em Proventos e Extrato, com a máquina rodando outros testes. Tempo de abertura não medido. A causa da queda do maior quadro é provável, não verificada |
| Quadros das outras telas | nenhuma | Só a onda 6 traz medição. A tarefa 16.5 está aberta |
| Roda, Ctrl + roda, Esc e mudança de largura nas velas | 8 | Conferidos com uma cópia do verificador fora do repositório. O CI não cobre |
| Aviso de conexão em todas as rotas | 15 | Só dá para conferir depois da integração **Conferido em 15b.7.** |
| Defeito de "Salvando…" | 5 | Visto na leitura do código, sem teste **Reproduzido em teste em 15b.10.** |
| Servidor recusa código repetido de produto | 5 | Não conferido |
| Histórias do catálogo que não abrem o destino | 3, 4, 10, 12, 9 | Raio-X e Registro (3), "Registrar" (4), "Ver gráfico" e toque no alerta (10), painéis do Imposto sem história (12), Resumo do dia sem o botão da IA (9) |
| Áreas com `cumePending` | 1 | Teste verde não quer dizer tela conferida **Nenhum teste usa mais `cumePending`.** |
| Margem direita em telas sem card | 3, 5, 8, 14 | Essas ondas não usam `testCume` direto. Cada uma percorre os 32 casos de `cumeCases` com conferência própria |
