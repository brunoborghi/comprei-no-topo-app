# Sobras de espaço em 2560: opções para decidir

Li o código do ramo `claude/cume-16-fechamento` e olhei as capturas de 2560 e de 1440 no tema escuro. Nada foi alterado nem executado. As alturas e distâncias são estimativas tiradas das capturas, com dados do catálogo, e não de teste do layout proposto.

Em 2560 com a barra lateral aberta, a área útil tem 2.244 px. Em 1440, cerca de 1.124.

**Três limites já decididos valem para todas as opções:**

- Cards na mesma linha têm a mesma altura (especificação `shell-and-design-system`). Quem é mais baixo sobra embaixo.
- Indicadores param em 392 (G-02). Texto para em 680.
- A ordem de leitura é a mesma em toda largura. Trocar a ordem em 2560 troca também em 1440.

| # | Decisão | Recomendação | Tamanho |
|---|---|---|---|
| 1 | Visão geral: "Renda passiva" e "Risco" pela metade | Pôr os dois lado a lado | Médio |
| 2 | Cards mais baixos que o vizinho | Recompor os casos | Médio |
| 3 | Vazio ao lado da composição (Imposto e Independência) | Preencher a coluna | Médio |
| 4 | Nome longe do valor | Corrigir as três listas | Médio |
| 5 | Mensagem de falha em lugares diferentes | No meio, quando é tudo o que há na tela | Pequeno |
| 6 | Cartões de índice do Mercado | Ocupar a linha toda | Pequeno |
| 7 | Último item sozinho na linha | Corrigir só o Magic Number | Pequeno |
| 8 | Título do Focus 11 px mais baixo | Alinhar | Pequeno |
| 9 | Textos da IA, formulário de alerta e Administração | Deixar como está | Nenhum |

---

## 1. Visão geral: "Renda passiva" e "Risco" ocupam só a metade esquerda

**Causa.** Cada card tem três indicadores, que param em 392 (`overview_lens_cards.dart:428` e `overview_sections_risk.dart:53`). Eles somam 1.176 px. Os dois cards ficam sozinhos na linha, porque só gráficos vizinhos formam par (`OverviewBlock.rows`, em `overview_lens_blocks.dart:34`).

**A. Lado a lado, em 6 + 6.**
- Em 2560: uma linha só, com três indicadores de cerca de 355 px em cada card. A sobra some e a página perde uns 200 px de altura.
- Em 1440: continuam um embaixo do outro. Na visão Fundamentos, "Risco" sobe para logo depois de "Renda passiva".
- Usa: `CntFlowGrid`, com o mínimo que os pares de gráficos já usam (720 mais o preenchimento).
- Risco: muda a ordem dos blocos em Fundamentos, que é protegida (Categoria A e M-12). "Risco" fica mais longe de "Risco × retorno". Na visão Técnica os dois já são vizinhos, e a ordem não muda.
- Tamanho: médio.

**B. Indicadores dividem a linha toda.**
- Em 2560: cada indicador fica com cerca de 735 px. Os números se espalham.
- Em 1440: igual a hoje.
- Risco: contraria G-02. É o que a decisão quis evitar.
- Tamanho: pequeno.

**C. Deixar como está.** Pode ser o certo: segue G-02, mantém a ordem protegida e o card vazio é baixo (cerca de 170 px).

**Recomendação: A.** Elimina as duas sobras com uma regra que já existe. O custo é aceitar a mudança de ordem em Fundamentos.

---

## 2. Cards mais baixos que o vizinho

**Causa comum.** `CntEqualHeightRow` estica todos até a altura do maior. O conteúdo do menor acaba antes. São quatro casos com esta causa e um que é só do exemplo.

| Card | Trecho | O que mudaria na opção A |
|---|---|---|
| Risco: "Volatilidade" | `risk_cerrado_page.dart:242`. Em área larga, "Volatilidade" e "Retorno ajustado ao risco" ficam lado a lado e usam só a metade de cima | Um embaixo do outro, como já é em 1440. Ocupam cerca de 270 dos 290 px |
| Risco: "Maiores exposições" | `risk_cerrado_page_exposure.dart:23`, com `take(5)`. Os vizinhos têm até nove linhas | Mostrar 7 posições no lugar de 5. **Pede número.** Pela captura, sete cabem na altura de hoje em 2560. Em 1440 a sobra é menor, e falta confirmar |
| Proventos: "Proventos por classe" | `dividends_ledger_page_layout.dart:283`. Divide a linha com a lista de pagadores, bem mais alta | Mensais, anuais e classes numa linha (4 + 4 + 4). Pagadores na largura toda. Com a rosca ao lado da legenda, como hoje, a sobra diminui. Com a rosca em cima, some, mas é preciso mudar a regra de 480 que decide isso |
| Visão geral: "Risco × retorno por classe" | `overview_lens_cards.dart:117`. O vizinho tem duas leituras em cima e duas linhas embaixo | Pôr as leituras do vizinho lado a lado. A sobra cai de cerca de 200 para cerca de 110 px, mas não some |
| Visão geral: "Maiores altas e quedas" | `overview_sections_ranking.dart:94`. A lista vai até cinco. O exemplo só tem duas altas e duas quedas | Nada. Com cinco de cada, a sobra não existe |

**A. Recompor os quatro casos, como na tabela.**
- Em 2560: os cards terminam perto do fim do conteúdo.
- Em 1440: "Maiores exposições" passa a ter 7 linhas, e "Rentabilidade contra índices" fica uns 90 px mais baixo. O resto não muda. Em 1440, "Volatilidade" segue com uns 125 px de sobra.
- Usa: `CntEqualHeightRow`, a divisão 4 + 4 + 4 de `padroes.md` 1.1 e as linhas que Proventos já monta em `_Layout`.
- Risco: a especificação de Risco diz "cinco maiores posições" e precisa mudar. Em Proventos, com muitas classes a legenda pode passar da altura dos gráficos. Fazer depois de corrigir o estouro da Correlação, que aumenta a altura daquela linha.
- Tamanho: médio.

**B. Cada card com a própria altura.**
- Em 2560 e em 1440: a sobra sai de dentro do card e vira fundo da página. As bordas de baixo ficam desalinhadas.
- Risco: contraria a especificação de alturas iguais e vale para todas as telas.
- Tamanho: médio.

**C. Deixar como está.** Pode ser o certo: a altura igual é regra aprovada, e a sobra muda com a carteira de cada pessoa.

**Recomendação: A.** Aproveita o espaço sem mexer na regra de alturas iguais. Se quiser só o que mais rende, faça Volatilidade e Proventos por classe.

---

## 3. Vazio ao lado da composição

**Causa.** Nas duas telas, um gráfico alto divide a linha com um bloco curto, em `CntFlowGrid` de duas colunas.

- **Imposto** (`tax_balance.dart:266`): à direita só há quatro itens fechados, em duas linhas. Sobram cerca de 385 px. Só acontece em mês com uma modalidade no gráfico. Com duas, os gráficos ocupam a linha.
- **Independência** (`fire_simulator_page.dart:424`): "Resultado" traz indicadores e gráfico, e "Renda da carteira" é curta. Sobram cerca de 500 px.

**A. Preencher a coluna.**
- Imposto em 2560: os quatro itens ficam em uma coluna, e o da modalidade do gráfico já vem aberto, com a conta linha a linha. Ocupa quase a altura do gráfico.
- Independência em 2560: "Resultado" e "Renda da carteira" ficam empilhados à esquerda, e "Composição do saldo" à direita. A sobra cai para cerca de 165 px, e a página encurta uns 175 px.
- Em 1440: Imposto não muda. Na Independência, "Renda da carteira" passa a vir antes de "Composição do saldo".
- Usa: `CntDisclosure`, `CntFlowGrid` e o mínimo de 720 que as duas telas já usam.
- Risco: na Independência muda a ordem de um bloco protegido (M-08). No Imposto, abrir e redimensionar não pode perder o que a pessoa fechou.
- Tamanho: médio.

**B. Estreitar a coluna curta, em 8 + 4.**
- Em 2560: o gráfico fica com cerca de 1.490 px e a coluna vazia com cerca de 730. A sobra é mais estreita, mas tem a mesma altura.
- Em 1440: igual a hoje.
- Risco: quatro ou cinco barras ficam muito espalhadas.
- Tamanho: pequeno.

**C. Deixar como está.** Pode ser o certo: no Imposto, o vazio é o lugar onde os itens abrem.

**Recomendação: A.** O espaço passa a mostrar a conta e a renda, e não só fica menor.

---

## 4. Nome longe do valor em listas largas

**Causa.** O nome fica à esquerda, o valor à direita, e só o meio cresce.

| Lista | Trecho | Distância hoje | O que mudaria na opção A |
|---|---|---|---|
| Imposto: registros | `tax_ledger.dart:202` e `:310` | Cerca de 2.000 px | Duas colunas de registros, com mínimo de 720. Distância de cerca de 750 px |
| Explorar: Buscar | `explore_asset_list.dart:296`. Acima da área de 1440, só a coluna do nome cresce, de propósito | Cerca de 1.300 px | Todas as colunas crescem juntas, na proporção de 1440. Distância de cerca de 550 px. Vale também para Fundos imobiliários |
| Travessia: marcos | `cnt_journey_timeline.dart`, `_Entry` | Mais de 1.500 px | A linha do marco para em 680, e a data fica perto do título |

**A. Corrigir as três, como na tabela.**
- Em 1440: Imposto e Explorar não mudam. Na Travessia, a data vem cerca de 200 px para a esquerda.
- Em 1920: o Imposto também passa a duas colunas.
- Usa: `CntFlowGrid` com 720, a proporção de colunas que o Explorar já tem e `CntReadingWidth`.
- Risco: no Imposto, abrir um registro aumenta também a linha do vizinho, e a lista paginada precisa aceitar colunas. No Explorar, os números ficam mais longe uns dos outros, o contrário do que a onda 10 escolheu. A lista da Travessia é um componente comum e pode mudar imagens de referência. À direita dos marcos continua vazio.
- Tamanho: médio (Imposto médio, os outros dois pequenos).

**B. Só Explorar e Travessia.**
- Em 2560: as duas listas mudam como na tabela. O Imposto fica como está.
- Em 1440: só a Travessia muda, como em A.
- Risco: os mesmos dessas duas listas.
- Tamanho: pequeno.

**C. Deixar como está.** Pode ser o certo: nome à esquerda e valor à direita é o padrão de tabela, e a linha divisória guia o olho.

**Recomendação: A.** É a sobra que mais atrapalha a leitura, sobretudo no Imposto, onde se confere valor por valor.

---

## 5. Mensagem de falha: no alto em umas telas, no meio em outras

**Causa.** `CntPageScaffold`, com o estado de erro, ocupa a altura da tela e centraliza. Meus ativos (`assets_page.dart:312`) e Independência (`fire_simulator_page.dart:92`) põem a mensagem direto na rolagem, e ela fica no alto.

Vi mais duas telas com a mensagem no alto: Imposto e Travessia. O tamanho do título também varia: grande em Visão geral, Pendências, Independência e Imposto, e menor nas outras.

**A. No meio e com título grande, quando a falha é tudo o que há na tela.**
- Em 2560 e em 1440: Meus ativos e Independência passam para o meio, e o Imposto também quando ainda não há ano para escolher. Risco, Proventos, Extrato e Meus ativos ganham o título grande.
- Ficam no alto a Travessia, que mantém o próprio título, e o Imposto quando o seletor de ano está à vista.
- Usa: `CntPageScaffold` com `status: error` e `CntStateSize.page`.
- Risco: baixo. Testes que medem a posição podem mudar.
- Tamanho: pequeno.

**B. No alto em todas.**
- Em 2560 e em 1440: a mensagem fica perto do cabeçalho, com a tela vazia embaixo.
- Risco: muda o componente comum e também os estados vazios. A especificação pede que a falha de Pendências ocupe a área da página.
- Tamanho: pequeno.

**C. Deixar como está.** Pode ser o certo: a falha é rara, e a mensagem é clara nos dois lugares.

**Recomendação: A.** É a regra que a maioria das telas da carteira já segue.

---

## 6. Mercado: os cartões de índice param antes da direita

**Causa.** Cada cartão para em 392 (`live_market_macro_strip.dart:181`). Os cinco somam 1.992 px de 2.244. O limite foi escolhido por você na decisão D3 do Mercado e em G-02.

**A. Ocupar a linha toda quando há cinco ou mais.**
- Em 2560: cinco cartões de cerca de 442 px, alinhados com a borda direita.
- Em 1440: igual a hoje. A diferença só aparece quando a área passa de 1.992 px.
- Usa: a quantidade padrão da faixa, que já é cinco. Com menos de cinco, continua o limite de 392.
- Risco: vira exceção a G-02, a registrar em `padroes.md` 1.5.
- Tamanho: pequeno.

**B. Seis índices por padrão.**
- Em 2560: seis cartões de cerca de 367 px enchem a linha.
- Em 1440: não cabem seis no mínimo de 184, e a faixa passa a rolar para o lado. **Pede número** e a escolha do sexto índice.
- Risco: quem já personalizou a faixa não vê a mudança.
- Tamanho: pequeno.

**C. Deixar como está.** Pode ser o certo: segue o que você decidiu, e o espaço recebe mais um índice de quem personalizar a faixa.

**Recomendação: A.** O cartão tem fundo próprio, e a falha à direita parece um cartão faltando.

---

## 7. Último item sozinho na linha

**Causa.**
- **Magic Number** (`fire_simulator_page_magic.dart:45`): até quatro colunas. Com cinco ativos, fica 4 + 1.
- **Raio-X** (`security_raiox_pane_position.dart:107`): sete indicadores em três colunas dão 3 + 3 + 1. Em 1440 são duas colunas, e o sétimo também fica sozinho.

**A. Corrigir só o Magic Number.**
- Em 2560: 3 + 2, com cartões de cerca de 740 px. Com sete ativos, 4 + 3.
- Em 1440: igual a hoje, que já é 3 + 2.
- Usa: `cntEvenColumns`, que o Imposto já usa.
- Risco: baixo. Os cartões ficam mais largos.
- Tamanho: pequeno.

**B. Corrigir os dois.**
- Em 2560: além do Magic Number, "% da carteira" vai para a legenda de "Saldo" no Raio-X. Seis indicadores fecham em 3 + 3.
- Em 1440: o Raio-X fecha em 2 + 2 + 2.
- Risco: o peso na carteira perde destaque. Ativos em dólar já têm três linhas nessa legenda.
- Tamanho: pequeno.

**C. Deixar como está.** Pode ser o certo: a quantidade de ativos muda, e uma última linha incompleta é comum em grade.

**Recomendação: A.** O Magic Number se resolve com uma função que já existe. No Raio-X, o ganho não paga a perda de destaque do peso.

---

## 8. Panorama: título do Focus cerca de 11 px mais baixo

**Causa.** "Projeções do Boletim Focus" tem um botão na linha e nenhum subtítulo, e o título fica no meio da altura do botão (`news_focus_page_focus.dart:184`). Os vizinhos têm título e subtítulo e começam no topo (`focus_charts.dart`).

**A. Usar como subtítulo a frase que já existe.** "Selecione um indicador para comparar as projeções por ano." sobe para baixo do título.
- Em 2560: os três títulos devem ficar na mesma linha, a confirmar em captura. A tabela sobe um pouco.
- Em 1440: a mesma frase, em cima da fonte. Os blocos já ficam empilhados.
- Usa: `subtitle` de `CntSectionCard`.
- Risco: o subtítulo não tem limite de 680. Conferir com texto a 200%.
- Tamanho: pequeno.

**B. Alinhar pelo topo no componente de card.**
- Em 2560 e em 1440: muda o cabeçalho de todo card com botão e sem subtítulo.
- Risco: altera telas que estão certas e várias imagens de referência.
- Tamanho: médio.

**C. Deixar como está.** Pode ser o certo: são 11 px, só visíveis quando os três blocos dividem a linha.

**Recomendação: A.** Corrige sem tocar no componente comum.

---

## 9. Textos da IA, formulário de alerta e Administração: vazio à direita

**Causa.**
- **Textos da IA** (`ai_market_briefing_card.dart:242`): o texto para em 680. A captura vem de uma página do catálogo. No app, o "Resumo do dia" fica numa coluna de cerca de 730 px, ao lado das notícias, e a análise do ativo fica no painel do Raio-X, de no máximo 960. O vazio da captura não aparece no uso real.
- **Alertas** (`explore_page_alerts.dart:126`): o formulário para em 680, com um campo por linha e um par. É a decisão D4 do Explorar.
- **Administração** (`admin_panel_page.dart:101`): são só três dados, cada um com até 392.

**A. Deixar como está.**
- Em 2560 e em 1440: nada muda.
- Por que pode ser o certo: texto não deve passar de 680, formulário segue a regra de uma coluna, e a Administração não tem mais dado para mostrar.
- Tamanho: nenhum.

**B. Alertas em 4 + 8: formulário à esquerda, lista à direita.**
- Em 2560: some o vazio ao lado do formulário, e a lista sobe. O formulário é mais baixo que a lista e passa a sobrar embaixo, como na decisão 2.
- Em 1440: igual a hoje, se a divisão só valer quando o formulário tem 680.
- Risco: troca uma sobra por outra.
- Tamanho: médio.

**C. Alertas com os três campos numa linha.**
- Em 2560: o formulário ocupa o card todo, em uma linha.
- Em 1440: os três campos também cabem lado a lado.
- Risco: desfaz a decisão D4 e a regra de formulários de `padroes.md` 3.
- Tamanho: pequeno.

**Recomendação: A.** Nos três casos, o vazio vem de uma regra que melhora a leitura.

---

## Ordem sugerida, se tudo for aprovado

1. Corrigir antes o estouro da Correlação (`CntEqualHeightRow`), que muda a altura da linha de Risco.
2. Fazer as pequenas: 5, 6, 7 e 8.
3. Fazer 2, 3 e 4, que são por tela.
4. Fazer a 1 depois da investigação de quadros da Visão geral (R-16), para não misturar as causas.

Aprovar a opção A em 1, 3 ou 6 pede registro: ordem de blocos em `flutter-overrides.md` (1 e 3) e exceção em `padroes.md` 1.5 (6). A 2 pede ajuste na especificação de Risco.
