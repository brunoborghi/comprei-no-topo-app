# Capability: Meus Ativos, Raio-X Fundamentalista e Previdência/Outros (Curva Anualizada)

## Purpose
Gerencia a carteira de posições, o Raio-X fundamentalista (múltiplos, DRE 5 anos, Graham, Bazin, Checklist 0–100, Análise IA), o catálogo de produtos não mapeados (Previdência Privada VGBL/PGBL, renda fixa customizada) e o Lançamento Rápido com curva de juros anualizada.

## Requirements

### Requirement: Mestre-Detalhe Responsivo de Ativos
On Desktop and tablet (`>= 768px`), `Meus Ativos` MUST display the filterable asset list at full available content width, with filters arranged above the list. Selecting an asset MUST open the `SecurityRaioXPane` in a right-side drawer, half the window wide, from `720px` to `960px`. On Mobile (`< 768px`), tapping an asset MUST drill into a full-screen detail view with a back navigation header. A lista MUST mostrar todas as posições do filtro atual, sem paginação. Ticker, saldo e metadados da linha MUST usar a escala tipográfica da identidade, sem tamanhos hardcoded abaixo desse piso.

#### Scenario: Valuation Graham e Bazin em Dart puro (Domain)
- GIVEN a security has `lpa > 0` and `vpa > 0`
- WHEN the Domain `ComputeValuationUseCase` executes
- THEN `grahamPrice` MUST equal `sqrt(22.5 * lpa * vpa)` and `grahamMarginPct = ((grahamPrice - price) / price) * 100`
- AND GIVEN average 5-year DPS (`avgDps5y > 0`) and desired DY (`desiredDyPct`, default `6%`)
- THEN `bazinPrice` MUST equal `avgDps5y / (desiredDyPct / 100)`.

#### Scenario: Lista em largura total no desktop
- **GIVEN** o usuário abre `Meus Ativos` em um viewport `>= 768px`
- **WHEN** a tela renderiza
- **THEN** a lista de ativos ocupa a largura útil do conteúdo, sem coluna fixa de 370px ao lado do Raio-X
- **AND** os filtros ficam acima da lista, em uma faixa horizontal
- **AND** a lista não pagina e não mostra as faixas `Outros Ativos` nem `Importar / Exportar`, que continuam no `⌘K` e no menu da conta

#### Scenario: Raio-X em drawer no desktop
- **GIVEN** a lista full-width visível no desktop
- **WHEN** o usuário seleciona um ativo
- **THEN** o Raio-X abre no drawer direito, com metade da janela, de `720px` a `960px`, e a lista continua montada por baixo

#### Scenario: Raio-X ao lado da Tabela
- **GIVEN** o modo Tabela numa janela a partir de `1440px`
- **WHEN** o usuário abre um ativo
- **THEN** o Raio-X aparece ao lado, com `480px`, e a tabela fica com o resto da largura

### Requirement: Lançamento de Previdência Privada / Outros com Curva Anualizada
The Quick Composer MUST offer a dedicated `Previdência e outros` mode allowing the user to select or register a `CustomProduct` (VGBL, PGBL, Renda Fixa Customizada, Fundo, Outro) and MUST always require and record an annualized `YieldCurveConfig` (`prefixado`, `pct_cdi`, `ipca_plus`, `cdi_plus`) on every transaction.

#### Scenario: Capitalização composta automática por curva de juros
- GIVEN a user records a contribution of `R$ 10.000,00` on a past date with curve `ipca_plus` at `6.5%` (effective annual rate `((1 + ipcaRef) * (1 + 0.065) - 1)`)
- WHEN the Domain `AccrueYieldCurveUseCase` computes the current balance
- THEN it MUST apply daily compounding from contribution date to today and generate the asset's growth sparkline without querying stock exchanges.

### Requirement: Atalho de Importação e Desfazer (Undo)
Recording a transaction MUST update `transactions` and recalculate affected `assets` weights immediately, exposing an Undo action that restores the previous snapshot.

#### Scenario: Registro de compra atualizando preço médio
- GIVEN an asset exists with `quantity = 100` and `avgPrice = 30.00`
- WHEN the user records a `Compra` of `100` shares at `40.00`
- THEN `quantity` MUST become `200`, `avgPrice` MUST become `35.00`, portfolio weights MUST sum to `100%`, and the updated asset and transaction MUST sync to Firestore when signed in.

### Requirement: Portfolio Assets Grouped by Asset Class with Class Summaries
The Portfolio (Carteira) screen SHALL group assets by asset class by default, presenting an expandable summary header per class with class color indicator, asset count, total class value, portfolio weight percentage, and class return (`R$` and `%`), while offering a quick toggle to switch between grouped and flat list views.

#### Scenario: Viewing the Portfolio grouped by asset class
- **WHEN** the user opens the Portfolio (Carteira) screen with assets across multiple classes
- **THEN** assets are organized under expandable class headers showing each class's total value, percentage of portfolio, and consolidated return, computed directly from the active portfolio snapshot

#### Scenario: Collapsing or expanding an asset class group
- **WHEN** the user taps an asset class header
- **THEN** the group toggles its expanded asset list while keeping the class summary metrics visible

### Requirement: Clean Portfolio Top Bar Without Redundant Payers Tab
The Portfolio top bar SHALL NOT display the standalone `Carteira / Pagadores` segmented tab; filtering by dividend-paying assets SHALL instead be available as an optional filter inside the Filters panel.

#### Scenario: Viewing the Portfolio header controls
- **WHEN** the user opens the Portfolio screen
- **THEN** the `Pagadores` segmented tab is absent from the top bar and dividend-payer filtering remains accessible inside the `Filtros` panel

### Requirement: Rentabilidade de classe listada exibida a partir do BFF corrigido
O cabeçalho de classe em `Meus ativos` MUST exibir o resultado sobre o custo das classes listadas (`FIIs`, `Ações BR`, `Stocks EUA`, `BDRs`, `Cripto`) a partir de `classSummaries`, e a rentabilidade conforme `Rentabilidade da classe pelo resumo gerencial`, com `classSummaries` como fonte quando o relatório não traz `managementScope.classes`. Os dois números MUST permanecer distintos quando divergirem. O cliente MUST NOT recalcular TWR.

#### Scenario: Cabeçalho de FIIs após reconciliação
- **GIVEN** um snapshot consolidado em que a classe `FIIs` tem resultado sobre o custo negativo e rentabilidade positiva
- **WHEN** o usuário abre `Meus ativos` agrupado por classe
- **THEN** o cabeçalho de `FIIs` mostra os dois números vindos da API, cada um com o próprio sinal

### Requirement: Movimentações do Raio-X paginadas
A lista de movimentações do ativo no Raio-X MUST paginar pelo contrato de plataforma: pager em `>= 768px` e lazy load em `< 768px`. O cabeçalho MUST continuar mostrando o total de lançamentos.

#### Scenario: Ativo com muitas movimentações
- **GIVEN** um ativo com 35 lançamentos
- **WHEN** o usuário abre o Raio-X no desktop
- **THEN** a primeira página mostra 10 movimentações e o pager permite avançar
- **AND** o título informa o total 35

### Requirement: Hidratação de ativo recém-incluído
Ao registrar compra, aporte ou importar um ticker listado ainda ausente da carteira, o app MUST buscar cotação, logo, perfil de mercado e eventos corporativos desse ticker e MUST disparar a reconciliação da carteira. Enquanto a hidratação ocorre, a posição MUST aparecer com estado de sincronização explícito.

#### Scenario: Primeira compra de um ticker novo
- **GIVEN** uma carteira sem `TAEE11`
- **WHEN** o usuário registra a primeira compra desse ticker
- **THEN** a posição entra na lista e o app busca cotação, perfil e eventos de `TAEE11`
- **AND** Proventos, calendário e DY passam a poder usar os eventos hidratados após a reconciliação

### Requirement: Linha de posição com sparkline e valores à direita
Na linha de uma posição, logo, ticker e nome MUST ficar à esquerda, com o nome antes da cotação. O sparkline visível MUST formar com saldo, resultado sobre o custo e rentabilidade um único grupo ancorado à direita, sem ocupar o meio do vão. A linha MUST NOT usar `Var.` e `Rent.`. A data da cotação MUST aparecer somente quando diferir da informada no topo da lista.

#### Scenario: Sparkline alinhado à direita no desktop
- **GIVEN** `Meus ativos` em um viewport `>= 768px` com uma posição que tem sparkline
- **WHEN** a lista renderiza a linha
- **THEN** o sparkline fica imediatamente à esquerda do saldo e dos resultados
- **AND** o grupo de sparkline e valores encosta na borda direita da linha
- **AND** o ticker e o nome ocupam o espaço restante à esquerda

#### Scenario: Viewport estreito sem sparkline
- **GIVEN** a largura da tela é menor que `420px`
- **WHEN** a linha da posição renderiza
- **THEN** o sparkline não aparece
- **AND** saldo, resultado sobre o custo e rentabilidade permanecem alinhados à direita

#### Scenario: Cotação de outro dia
- **GIVEN** uma posição com cotação anterior à do restante da lista
- **WHEN** a linha renderiza
- **THEN** a data aparece como informação secundária abaixo do nome

### Requirement: Raio-X sem fundamento inventado
O Raio-X MUST mostrar preço, DY, P/L, P/VP, ROE, margem, LPA, VPA, Graham, Bazin e DRE somente quando o perfil, a cotação ou o demonstrativo trouxerem o dado. Campo ausente MUST aparecer como `—`. A UI MUST NOT completar múltiplo, preço ou série com constante, divisor fixo ou semente do ticker.

#### Scenario: BBAS3 sem fallback local
- **GIVEN** o Raio-X de `BBAS3` aberto e o perfil sem um múltiplo
- **WHEN** a aba de valuation ou indicadores renderiza
- **THEN** o múltiplo ausente aparece como `—`
- **AND** DY, P/L, P/VP, Graham e Bazin não usam `5,5`, `9,2` ou `1,38` como substituto

#### Scenario: DRE só com demonstrativo
- **GIVEN** o ativo não tem série de DRE no demonstrativo
- **WHEN** o usuário abre a visão de resultados
- **THEN** a UI mostra estado vazio
- **AND** não desenha barras crescentes geradas no cliente

### Requirement: Lista vazia com próximo passo
Quando a carteira ou o filtro de `Meus Ativos` não tiver posição, a tela MUST explicar o vazio e MUST oferecer importar, lançar ou abrir Explorar. A copy MUST NOT tratar o vazio só como busca sem resultado.

#### Scenario: Carteira sem ativos
- **GIVEN** o usuário autenticado ainda não tem posição
- **WHEN** abre `Meus Ativos`
- **THEN** vê ação para importar, lançar ou explorar
- **AND** a mensagem não se limita a `Nenhum ativo encontrado.`

### Requirement: Peso, DY e datas da carteira em pt_BR
Peso e DY da linha de `Meus Ativos` MUST usar vírgula decimal. Movimentações do Raio-X MUST mostrar a data em `dd/MM/yyyy`. O drawer do Raio-X MUST medir metade da janela, de `720px` a `960px`.

#### Scenario: Linha e Raio-X com formato brasileiro
- **GIVEN** uma posição com peso e DY e um lançamento no Raio-X
- **WHEN** a lista e o drawer renderizam no desktop
- **THEN** o peso aparece como `31,3%`
- **AND** a data do lançamento aparece como `dd/MM/yyyy`
- **AND** o drawer mede metade da janela, de `720px` a `960px`

### Requirement: Compras marcadas por alfinetes
O gráfico de valor de uma posição e o gráfico de velas do ativo MUST marcar cada compra do titular na data em que ocorreu. A compra MUST ser classificada como "perto da máxima" quando o preço pago está no terço superior da faixa entre a mínima e a máxima das 52 semanas anteriores à data da compra.

#### Scenario: Compra perto da máxima
- **GIVEN** uma compra cujo preço está no terço superior da faixa de 52 semanas anterior
- **WHEN** o gráfico é exibido
- **THEN** o alfinete dessa compra usa o tom reservado ao alfinete
- **AND** a leitura de compras a inclui na contagem "perto da máxima"

#### Scenario: Compra anterior ao histórico de preços
- **GIVEN** uma compra em data anterior à primeira vela disponível
- **WHEN** a leitura de compras é calculada
- **THEN** a compra fica fora da contagem
- **AND** a leitura informa quantas compras foram avaliadas

#### Scenario: Muitas compras no período
- **GIVEN** mais de 24 compras no período visível
- **WHEN** o gráfico é exibido
- **THEN** alfinetes vizinhos são agrupados em um só, com a contagem

### Requirement: Raio-X em duas lentes
O Raio-X de ações, fundos imobiliários, BDRs, ETFs e ações do exterior MUST oferecer as visões Técnica e Fundamentos. A visão MUST mudar a ordem dos blocos e a aba inicial, e MUST NOT ocultar dados.

#### Scenario: Lente Negócio em ação
- **WHEN** o Raio-X de uma ação abre com a visão Fundamentos
- **THEN** a ordem é: Valuation, preço-teto, Dividendos, Resultados em dez anos, qualidade
- **AND** o gráfico de preço continua disponível em outra aba

#### Scenario: Ativo sem lente
- **WHEN** o Raio-X é de renda fixa, Tesouro ou cripto
- **THEN** o seletor de visão não aparece

### Requirement: Origem do indicador
Cada bloco de fundamentos do Raio-X MUST informar a data da coleta e, quando conhecida, a fonte. Indicador indisponível MUST mostrar travessão e o motivo, nunca zero.

#### Scenario: Indicador indisponível
- **GIVEN** um indicador que a fonte não informa
- **WHEN** o bloco é exibido
- **THEN** o valor aparece como travessão, com o motivo
- **AND** o bloco continua dizendo de quando são os dados

### Requirement: Número mágico de fundo imobiliário
O Raio-X de fundo imobiliário MUST mostrar quantas cotas fazem o rendimento mensal comprar uma cota: 1.200 dividido pelo rendimento em 12 meses, em porcento, arredondado para cima, o que equivale ao preço da cota dividido pelo provento mensal médio. Com valores ocultos, a quantidade que falta e a proporção já alcançada MUST ficar cobertas.

#### Scenario: Menos de 12 meses de proventos
- **GIVEN** um fundo com menos de 12 meses de proventos conhecidos
- **WHEN** o bloco é exibido
- **THEN** o número não é calculado
- **AND** o bloco informa quantos meses faltam

### Requirement: Continuidade entre lista e ativo
A consulta SHALL preservar a origem e identificar cobertura parcial.

#### Scenario: Detalhe e retorno
- **WHEN** a pessoa filtra Meus Ativos ou Explorar, consulta um detalhe e volta
- **THEN** classe, filtros e posição são restaurados. Métricas disponíveis têm prioridade e ausências são explícitas

#### Scenario: Filtro sem correspondência
- **WHEN** existe custódia e nenhuma posição corresponde à pesquisa
- **THEN** permitir remover a consulta ou todos os critérios sem sugerir uma nova operação
- **AND** manter o modo de exibição selecionado e impedir que totais globais sejam apresentados como valores do subconjunto

#### Scenario: Operação contextual e privacidade
- **WHEN** a pessoa escolhe lançar pela linha de um ativo
- **THEN** abrir o formulário com ticker e classe da posição, sem confirmar ou salvar ao abrir
- **AND** ao ocultar valores na lista, mascarar saldo, custo, quantidade e resultado em dinheiro
- **AND** manter à vista peso, variação e rentabilidade, que são percentuais

### Requirement: Consulta de mercado e detalhe por perfil
A experiência de Explorar SHALL manter o contexto de pesquisa, distinguir indisponibilidade de zero e usar o skeleton oficial durante a primeira carga de cada região.

#### Scenario: Catálogos independentes
- **WHEN** a pessoa alterna entre Buscador, FIIs, Comparador e Alertas durante uma consulta
- **THEN** cada área deve preservar seus critérios e mostrar o carregamento apenas enquanto aguarda os dados necessários
- **AND** oferecer nova tentativa em caso de falha e indicar a cobertura parcial do radar

#### Scenario: Comparação com lacunas
- **WHEN** os ativos selecionados têm indicadores incompletos
- **THEN** priorizar os indicadores disponíveis, identificar ausências e exigir ao menos dois valores válidos para destacar um vencedor
- **AND** impedir gráficos ou pontuações baseados em zeros substitutos

#### Scenario: Detalhamento e alerta contextual
- **WHEN** a pessoa abre o Raio-X de um ativo fora da carteira
- **THEN** apresentar dados apropriados à classe e à moeda e permitir o retorno à pesquisa
- **AND** ao iniciar um alerta, preencher o ticker, limpar o alvo anterior e só confirmar após sucesso do serviço

#### Scenario: Paginação anterior ao filtro de classe
- **WHEN** o fornecedor pagina fundos antes da classificação em FIIs
- **THEN** percorrer as páginas indicadas pelo total bruto, inclusive depois de uma página filtrada vazia, respeitando o limite da API
- **AND** contar tickers únicos e informar o limite se atingido

#### Scenario: Indicadores por fonte
- **WHEN** houver uma seleção de ações brasileiras
- **THEN** complementar os perfis com demonstrações identificadas, descartar séries de referência e excluir o ROIC estimado do dump
- **AND** permitir consultar indicadores ausentes e tentar novamente sem dar vitórias a campos informativos

### Requirement: Raio-X de ativo declarativo dirigido pelo contrato BFF (`displayProfile`)
O `SecurityRaioXPane` no aplicativo Flutter MUST renderizar cabeçalho, faixa de posição, métricas e abas estritamente conforme o `displayProfile` e os campos calculados retornados pelo BFF, proibindo fallbacks sintéticos no cliente (como `dy = 5.5%`, `lpa` ou `vpa` estimados a partir do preço, ou `Nota` calculada para classes não elegíveis).

#### Scenario: Raio-X de Renda Fixa ou Previdência / Outros
- **WHEN** o usuário abre o Raio-X de um ativo com `displayProfile.profileKind == "fixed_income"` (ex.: `RDB-EXEMPLO` ou `PREV-EXEMPLO`)
- **THEN** o cabeçalho exibe a classe, sem preço unitário e sem `Nota`
- **AND** a posição exibe `Saldo bruto`, `Valor investido`, `Rentabilidade`, `Rendimento líquido` (`R$` e `%`) e `Saldo líquido estimado`, com `Indexador` e `Taxa contratada` quando há curva (sem `Preço médio` e sem `YoC`)
- **AND** o plano em cotas exibe `Cotas`, `Cota do plano` e `Competência` no lugar da curva
- **AND** apenas a aba `Movimentações` é exibida (sem Valuation, Checklist, IA, demonstrativos ou Proventos)

#### Scenario: Raio-X de Tesouro Direto
- **WHEN** o usuário abre o Raio-X de um ativo com `displayProfile.profileKind == "treasury"` (ex.: `TESOURO-IPCA45`)
- **THEN** o cabeçalho exibe o PU atual em `R$`, sem `Nota`
- **AND** a posição exibe `Saldo bruto`, `Valor investido`, `Rentabilidade`, `Rendimento líquido` (`R$` e `%`), `Títulos`, `PU médio`, `PU atual` e `Saldo líquido estimado`
- **AND** apenas a aba `Movimentações` é exibida

#### Scenario: Raio-X de Cripto ou ETF
- **WHEN** o usuário abre o Raio-X de um ativo com `displayProfile.profileKind == "crypto"` ou `"etf"`
- **THEN** o cabeçalho exibe o preço na moeda nativa e a variação do dia, sem `Nota`
- **AND** a posição exibe `Quantidade`, `Preço médio` na moeda nativa, `Saldo` com o custo, `Resultado sobre o custo` (`R$` e `%`) e `% da carteira`
- **AND** o painel omite Valuation, preço-teto, Checklist fundamentalista, demonstrativos e IA fundamentalista
- **AND** a criptomoeda exibe só a aba `Movimentações`, e o ETF, `Técnica`, `Fundamentos`, `Proventos` e `Movimentações`

### Requirement: Variação diária posicionada no cabeçalho junto ao preço principal
Para ativos com `displayProfile.hasDailyChange == true`, o `SecurityRaioXPane` MUST exibir a variação diária (`dailyChangePct`) ao lado do preço principal no cabeçalho do ativo, e MUST NOT exibir a variação diária dentro de `Minha posição`. Na consulta de mercado, sem posição na carteira, a variação diária MUST NOT aparecer.

#### Scenario: Visualização de variação do pregão em Renda Variável
- **GIVEN** um ativo de Renda Variável com `currentPrice = 111.08`, `avgPrice = 121.87` e `dailyChangePct = -2.60`
- **WHEN** o usuário abre o Raio-X do ativo
- **THEN** `−2,60%` é exibido ao lado de `R$ 111,08` no cabeçalho, com `hoje`
- **AND** `Minha posição` exibe `Preço médio` (`R$ 121,87`) sem a variação diária

### Requirement: Formatação coerente de moeda nativa (`US$` vs `R$`) no Raio-X de Stocks EUA
Para ativos com `currency == "USD"`, o `SecurityRaioXPane` MUST formatar preço principal, `PM`, `Atual`, `Saldo Nativo` e `Custo Nativo` em dólar (`US$`), exibindo a posição consolidada e o custo convertido em reais (`R$`) com indicação clara do câmbio aplicado.

#### Scenario: Visualização de Stock EUA (`ACME`) no Raio-X
- **GIVEN** o ativo `ACME` com `currency = "USD"`, `avgPrice = 8.00`, `currentPrice = 12.00`, `fxRate = 5.00` e `balanceBrl = 6000.00`
- **WHEN** o usuário abre o Raio-X de `ACME`
- **THEN** `PM` é exibido como `US$ 8,00`, `Atual` é exibido como `US$ 12,00` (nunca `R$ 8,00` ou `R$ 12,00`), e a posição consolidada em reais é exibida em `R$` junto ao retorno real calculado pelo BFF

### Requirement: Exibição simultânea de Variação e Rentabilidade (TWR) na Carteira e no Raio-X
`Meus ativos` e o Raio-X MUST exibir o resultado sobre o custo e a rentabilidade como números distintos, a partir dos campos calculados pela API, sem recalcular TWR no cliente. A origem da rentabilidade de cada ativo MUST seguir `Origem da rentabilidade por ativo`, e a de cada classe, `Rentabilidade da classe pelo resumo gerencial`.

#### Scenario: Cabeçalho de classe e linhas de ativo
- **WHEN** o usuário visualiza a lista agrupada por classe em `Meus ativos`
- **THEN** o cabeçalho do grupo e cada linha mostram o saldo, o resultado sobre o custo e a rentabilidade, claramente diferenciados

#### Scenario: Métricas no Raio-X do ativo
- **WHEN** o usuário abre o Raio-X de qualquer ativo
- **THEN** o painel mostra o resultado sobre o custo e a rentabilidade acumulada recebidos da API

### Requirement: Origem da rentabilidade por ativo
`Meus ativos` e o Raio-X MUST exibir a rentabilidade do ativo a partir de `managementScope.instruments` quando o relatório trouxer o bloco, e a partir do acumulado da série estrita quando não trouxer. O app MUST NOT recalcular a rentabilidade nem substituí-la pela variação sobre o custo.

#### Scenario: Relatório com resumo por ativo
- **GIVEN** um relatório com `managementScope.instruments`
- **WHEN** a carteira é lida
- **THEN** cada ativo recebe `linkedPct`, a qualidade e o motivo de bloqueio do seu registro, casado pelo ticker sem espaços e em maiúsculas
- **AND** o valor da série estrita é ignorado para esse ativo

#### Scenario: Relatório anterior à mudança
- **GIVEN** um relatório sem `managementScope.instruments`
- **WHEN** a carteira é lida
- **THEN** a rentabilidade por ativo é a mesma de antes desta mudança

### Requirement: Qualidade e motivo da rentabilidade no Raio-X
O Raio-X MUST indicar quando a rentabilidade do ativo é estimada e, quando ela está indisponível, MUST informar o motivo recebido da API.

#### Scenario: Rentabilidade estimada
- **GIVEN** um ativo com qualidade `estimated`
- **WHEN** o usuário abre o Raio-X
- **THEN** o texto da rentabilidade termina em "· Estimada"

#### Scenario: Rentabilidade indisponível com motivo
- **GIVEN** um ativo sem rentabilidade e com motivo de bloqueio
- **WHEN** o usuário abre o Raio-X ou o detalhe da linha em `Meus ativos`
- **THEN** o motivo aparece em português, com o mesmo texto usado na tabela de rentabilidade da carteira

#### Scenario: Modo privacidade
- **GIVEN** valores ocultos
- **WHEN** o usuário abre o Raio-X
- **THEN** a rentabilidade em percentual continua à vista
- **AND** o resultado em dinheiro fica mascarado

### Requirement: Posição sem preço identificada
Posição ou classe sem valor disponível MUST mostrar `Sem preço` no lugar do saldo e MUST NOT exibir `R$ 0,00`. Quando a classe tiver parte dos valores, o total MUST indicar quantas posições ficaram de fora.

#### Scenario: Classe inteira sem preço
- **GIVEN** a única posição de renda fixa não tem taxa nem saldo informado
- **WHEN** a pessoa abre Meus ativos por classe
- **THEN** a classe mostra `Sem preço` e o caminho para informar o saldo

### Requirement: Rentabilidade sem substituição
A interface MUST NOT exibir o resultado sobre o custo no lugar de uma rentabilidade ausente, qualquer que seja o método informado. A média da classe MUST desconsiderar rentabilidades ausentes.

#### Scenario: Rentabilidade ausente
- **GIVEN** uma posição com rentabilidade nula e método `unavailable`
- **WHEN** a linha e o Raio-X são exibidos
- **THEN** a rentabilidade aparece como indisponível e o resultado sobre o custo permanece com o próprio nome

### Requirement: Raio-X orientado ao conteúdo
O Raio-X MUST usar abas com nomes curtos: `Técnica`, `Fundamentos`, `Proventos` e `Movimentações`. MUST abrir na aba da visão escolhida e, no ativo sem visão, na primeira aba que existir. A falta de dados de análise MUST ser explicada sem siglas.

#### Scenario: Ativo sem dados de análise
- **GIVEN** um ativo sem lucro ou patrimônio por ação
- **WHEN** a pessoa abre o Raio-X com a visão Fundamentos
- **THEN** a aba `Fundamentos` aparece selecionada
- **AND** quando nenhum método de preço-teto pode ser calculado, a aba informa quais dados faltam por extenso

### Requirement: Registro guiado pelo tipo
O formulário MUST usar o tipo da operação no título e no botão. A classe MUST vir preenchida quando o ativo for reconhecido e MUST continuar editável.

#### Scenario: Compra de ativo reconhecido
- **WHEN** a pessoa escolhe `HGLG11` em uma compra
- **THEN** a classe `FIIs` vem preenchida e editável
- **AND** o título e o botão exibem `Registrar compra`

### Requirement: Travessia das compras perto da máxima no Raio-X
O Raio-X MUST mostrar, para cada compra perto da máxima, se o preço já superou o valor pago e em quanto tempo, ou há quanto tempo a compra está abaixo dele. O cálculo MUST usar as velas que o Raio-X já carrega, sem requisição nova.

#### Scenario: Compra superada
- **GIVEN** uma compra perto da máxima que ficou 14 meses abaixo do preço pago e hoje está acima
- **WHEN** o bloco de compras do Raio-X é exibido
- **THEN** a compra traz "Superada em 14 meses"

#### Scenario: Compra em travessia
- **GIVEN** uma compra perto da máxima com o preço atual abaixo do pago
- **WHEN** o bloco de compras é exibido
- **THEN** a compra traz "Em travessia há" seguido do tempo decorrido

#### Scenario: Compra que nunca ficou abaixo
- **GIVEN** uma compra perto da máxima cujo preço nunca fechou abaixo do pago
- **WHEN** o bloco de compras é exibido
- **THEN** a compra não traz situação de travessia

### Requirement: Primeira dobra de Meus ativos
Meus ativos MUST abrir com o valor principal fora de card, seguido dos indicadores de apoio e depois da lista. A tela MUST NOT apresentar o valor principal como um de vários cards iguais. A margem lateral MUST ser a do andaime de página em toda largura.

#### Scenario: Abertura da tela
- **WHEN** Meus ativos é exibido com a carteira carregada
- **THEN** o valor total aparece uma vez, no papel de valor principal, antes de qualquer card

#### Scenario: Janela de 2560
- **WHEN** Meus ativos é exibido numa janela de 2560 px
- **THEN** a lista ocupa a largura toda da área, com margem lateral de 32 px

### Requirement: Falha da carteira em Meus ativos
Quando a leitura da carteira falha e não há dado a mostrar, a mensagem de falha MUST ficar no meio da área da página, com o título no tamanho de página e a ação de tentar de novo.

#### Scenario: Falha sem dado na tela
- **WHEN** Meus ativos é aberto e a leitura da carteira falha
- **THEN** a mensagem aparece no meio da área da página, com "Tentar de novo"

### Requirement: Estados distintos no Raio-X
O Raio-X MUST distinguir carregando, falha e ausência de dado no preço, nas velas e em cada bloco de fundamentos. Uma aba MUST NOT ficar em branco: sem dado, mostra o vazio com o motivo.

#### Scenario: Consulta de mercado sem gráfico ao vivo
- **WHEN** o Raio-X abre como consulta de mercado para um ativo sem gráfico ao vivo
- **THEN** a visão Técnica mostra o estado de indisponível com o motivo, e não uma área em branco

#### Scenario: Falha no preço
- **WHEN** a consulta do preço falha
- **THEN** o cabeçalho mostra a falha com a ação de tentar de novo, e não o travessão de dado ausente

#### Scenario: Velas carregando
- **WHEN** as velas ainda não chegaram
- **THEN** a área do gráfico mostra o esqueleto, com a mesma altura do gráfico

### Requirement: Falha de Produtos sem código
A lista de Produtos sem código MUST distinguir falha de leitura de lista vazia.

#### Scenario: Leitura falha
- **WHEN** a leitura dos produtos falha
- **THEN** a lista mostra a falha com "Tentar de novo"
- **AND** a mensagem "Nenhum produto cadastrado" não aparece

### Requirement: Tabela sem maiúsculas forçadas
Os títulos de coluna da Tabela e de toda grade de dados MUST usar só a primeira letra em maiúscula. O controle que revela colunas escondidas MUST ser alcançável pelo teclado.

#### Scenario: Título de coluna
- **WHEN** a Tabela é exibida
- **THEN** nenhum título de coluna aparece todo em maiúsculas

#### Scenario: Colunas escondidas pelo teclado
- **WHEN** a pessoa navega pela Tabela com Tab numa largura em que há colunas escondidas
- **THEN** o controle que revela as colunas escondidas recebe foco, com o anel de foco do sistema

### Requirement: Frase de abertura de Meus ativos
Meus ativos MUST abrir com uma frase que nomeia a maior classe e o peso dela na carteira, acima do patrimônio.

#### Scenario: Várias classes
- **GIVEN** Ações BR com 43,5% da carteira, a maior classe
- **WHEN** Meus ativos é exibida
- **THEN** a frase informa Ações BR e 43,5%
- **AND** o patrimônio continua em destaque abaixo dela

#### Scenario: Uma classe só
- **WHEN** a carteira tem uma classe só
- **THEN** a frase informa que toda a carteira está nessa classe

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** Meus ativos é exibida
- **THEN** a frase é a mesma

### Requirement: Frase de abertura do Raio-X
O Raio-X de um ativo da carteira MUST abrir com a distância entre o saldo da posição e o topo dela, e MUST dizer que o topo é o da posição. MUST acrescentar a compra em travessia mais antiga, quando houver. Com a posição no topo e uma compra em travessia, a frase MUST trazer só a travessia. O Raio-X de um ativo fora da carteira MUST NOT mostrar frase de abertura.

#### Scenario: Posição abaixo do topo com compra em travessia
- **GIVEN** uma posição 7,9% abaixo do topo e uma compra em travessia há 3 meses
- **WHEN** o Raio-X é aberto
- **THEN** a frase informa que a posição está 7,9% abaixo do topo e a travessia de 3 meses

#### Scenario: Posição no topo
- **GIVEN** uma posição no topo desde 30 de novembro, sem compra em travessia
- **WHEN** o Raio-X é aberto
- **THEN** a frase informa que a posição está no topo desde essa data

#### Scenario: Posição no topo com compra em travessia
- **GIVEN** uma posição no topo e uma compra em travessia há 7 meses
- **WHEN** o Raio-X é aberto
- **THEN** a frase informa só a travessia de 7 meses

#### Scenario: Ativo fora da carteira
- **WHEN** o Raio-X de um ativo sem posição é aberto
- **THEN** não há frase de abertura

### Requirement: Compra em travessia leva aos Topos
Na lista de compras do Raio-X, a linha de uma compra em travessia MUST levar à aba Topos da Travessia. A linha de uma compra superada MUST continuar como texto.

#### Scenario: Toque na compra em travessia
- **GIVEN** uma compra em travessia há 3 meses
- **WHEN** a pessoa toca a linha no Raio-X
- **THEN** a aba Topos da Travessia é aberta
- **AND** o formulário de compra não é aberto

### Requirement: Caminhos de Meus ativos
Meus ativos MUST oferecer como caminhos, quando houver dado, o número de compras em travessia, com destino na aba Topos, e a maior posição quando ela passa de 25% da carteira, com destino no Raio-X dela.

#### Scenario: Maior posição acima do limite
- **GIVEN** uma posição com 34% da carteira
- **WHEN** Meus ativos é exibida
- **THEN** há um caminho com o código e 34%, que abre o Raio-X

#### Scenario: Contagem de travessia indisponível
- **WHEN** a contagem de compras em travessia ainda não foi calculada
- **THEN** esse caminho não aparece nem reserva espaço
