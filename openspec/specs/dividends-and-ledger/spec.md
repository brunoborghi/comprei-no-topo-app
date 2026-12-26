# Capability: Proventos, Indicadores de Renda e Extrato

## Purpose
Consolida toda a renda passiva recebida (Dividendos, JCP, Rendimentos de FIIs) com comparativos ano a ano (YoY), Yield on Cost vs Dividend Yield, ranking de pagadores, matriz mensal e extrato completo filtrável de movimentações.

## Requirements

### Requirement: Análise Comparativa de Proventos
The `Proventos e Extrato` workspace MUST display 12m received income, monthly average, YoY growth, YoC vs DY, annual projection, unified FIRE coverage, multi-year comparison chart, top payers ranking, class distribution, and monthly dividend heatmap (`heat0`–`heat5`) adapted for mobile readability.

#### Scenario: Heatmap legível no mobile sem ruído visual
- GIVEN the user opens `Mapa Anual (Heatmap)` on a mobile viewport (`< 768px`)
- WHEN the monthly dividend matrix renders
- THEN months without dividends MUST render as clean neutral cells (without repeating `N/D` text in every empty cell)
- AND the total `Recebido` column MUST remain completely visible without clipping the currency value.

#### Scenario: Filtragem de extrato por grupo e busca textual
- GIVEN the user switches to the `Extrato` tab and filters by group (`Negociação`, `Renda`, `Fluxo externo`, `Custo`) or ticker search
- WHEN the filter state updates
- THEN the ledger MUST update synchronously displaying dates formatted in `dd/MM/yyyy` and distinct semantic icons/colors differentiating buys/contributions, dividends/income, and sells/withdrawals.

### Requirement: Recebido do ano exclui proventos anunciados e duplicatas
O workspace `Proventos e Extrato` MUST calcular `Recebido` do ano-calendário, a média mensal derivada e o heatmap apenas com proventos `Pago` da série consolidada. Lançamentos `A Receber` MUST aparecer em `Anunciado` e MUST NOT entrar no total recebido. O mesmo rendimento mensal de FII MUST aparecer uma única vez na célula do heatmap.

#### Scenario: Heatmap de FII sem rendimento duplicado
- **GIVEN** a carteira real em 2026 com posição de `HGRU11` e rendimento mensal oficial de junho a dezembro igual a `R$ 361,00`
- **WHEN** o usuário abre o `Mapa Anual (Heatmap)` no ano 2026
- **THEN** cada célula mensal de `HGRU11` nesse intervalo mostra o valor de um único pagamento, e não o dobro

#### Scenario: Anunciado de dezembro separado do recebido
- **GIVEN** proventos de `PETR4` e `BTLG11` com pagamento posterior à data atual e status `A Receber`
- **WHEN** o usuário visualiza os cards de `Proventos e Extrato` no ano corrente
- **THEN** esses valores somam em `Anunciado`, o card `Recebido` do ano não os inclui e o heatmap não os trata como renda já paga

#### Scenario: Total recebido de 2026 após reconciliação
- **GIVEN** a carteira real reconciliada com a série canônica de proventos de 2026
- **WHEN** o usuário abre `Proventos e Extrato` com o filtro `Líquido` e o ano `2026`
- **THEN** o KPI `Recebido em 2026` fica na mesma ordem de grandeza dos pagamentos líquidos já efetuados, sem o excesso causado por FII duplicado ou por provento ainda não pago

### Requirement: Seletor de anos e comparação livre
A análise de Proventos MUST oferecer todos os anos com dado consolidado, inclusive anteriores a 2025. O usuário MUST poder comparar quaisquer dois anos disponíveis, no modo anual e no modo mensal. Séries sintéticas de demonstração MUST NOT substituir a série consolidada quando ela existir.

#### Scenario: Abrir um ano anterior a 2025
- **GIVEN** a série consolidada contém proventos de 2023 e 2024
- **WHEN** o usuário abre `Proventos e Extrato`
- **THEN** 2023 e 2024 aparecem no seletor de ano
- **AND** escolher 2023 atualiza KPIs, heatmap, classe e ranking para esse ano

#### Scenario: Comparar dois anos quaisquer
- **GIVEN** dados de 2022 e 2025
- **WHEN** o usuário escolhe comparar 2022 com 2025
- **THEN** o gráfico mensal e o anual mostram as duas séries reais desses anos

### Requirement: Proventos por classe a partir da renda recebida
O card `Proventos por Classe` MUST somar a renda recebida do ano selecionado agrupada por classe. A projeção por DY MUST NOT ser a fonte desse card. Se não houver renda recebida no ano, o card MUST mostrar empty state honesto.

#### Scenario: Classe com pagamentos no ano
- **GIVEN** FIIs e Ações BR pagaram proventos no ano selecionado
- **WHEN** o card de classe renderiza
- **THEN** cada classe mostra o total recebido e o percentual sobre o total do ano
- **AND** o card não fica vazio só porque `dy12m` está ausente

### Requirement: Filtros do ranking de pagadores
O ranking de top pagadores MUST permitir filtrar por classe, período e status recebido/anunciado, e MUST permitir ordenar por valor, participação, DY ou YoC. A lista MUST paginar quando exceder o lote.

#### Scenario: Filtrar pagadores por classe
- **GIVEN** o ranking com pagadores de FIIs e Ações BR
- **WHEN** o usuário filtra a classe FIIs
- **THEN** só tickers de FIIs permanecem no ranking, reordenados pelo critério ativo

### Requirement: Extrato e heatmap paginados
O extrato e o heatmap de Proventos MUST paginar listas longas com pager em `>= 768px` e lazy load em `< 768px`, preservando filtros de grupo, mês e busca.

#### Scenario: Extrato com mais de um lote
- **GIVEN** um extrato filtrado com 45 lançamentos no desktop
- **WHEN** a aba Extrato renderiza
- **THEN** a primeira página mostra 20 lançamentos e o total 45 permanece visível

### Requirement: Heatmap e cobertura FIRE sob privacidade
Com privacidade ativa, cada célula com valor do heatmap de Proventos MUST mascarar o montante recebido. O percentual de cobertura FIRE em Proventos MUST ser o mesmo percentual e o mesmo nome usados na Visão Geral e no Simulador FIRE.

#### Scenario: Heatmap mascarado
- **GIVEN** privacidade ativa e um heatmap com células pagas
- **WHEN** o mapa anual renderiza
- **THEN** o valor da célula não aparece em claro
- **AND** a célula vazia continua neutra

#### Scenario: Mesmo FIRE da home
- **GIVEN** a mesma carteira e a mesma meta
- **WHEN** o usuário compara Proventos com a Visão Geral
- **THEN** o percentual de cobertura FIRE é idêntico
- **AND** as duas telas não usam o mesmo rótulo para coberturas diferentes

### Requirement: Histórico vinculado à consulta e à sessão
O histórico SHALL preservar filtros, ordem, totais e cobertura de cada consulta de movimentos, renda ou direitos. A paginação SHALL aceitar apenas respostas da mesma revisão e do mesmo identificador.

#### Scenario: Respostas fora de ordem
- **WHEN** o investidor troca o filtro com uma consulta em andamento
- **THEN** somente a resposta correspondente ao filtro atual pode aparecer
- **AND** repetir uma intenção de paginação em curso não cria nova leitura

#### Scenario: Consulta desatualizada
- **WHEN** a página tem outra revisão ou outro identificador, ou a API responde 409
- **THEN** o painel descarta a consulta e oferece reinício

### Requirement: Exportação privada e integral
A gravação SHALL ocorrer uma única vez para uma exportação completa, autorizada e da consulta exibida.

#### Scenario: Saída ou privacidade durante exportação
- **WHEN** o usuário fecha o painel, troca de sessão ou ativa a máscara enquanto aguarda o arquivo
- **THEN** nenhuma resposta atrasada pode ser salva

#### Scenario: Cobertura e quantidade
- **WHEN** a resposta tem cobertura parcial ou quantidade diferente da consulta exibida
- **THEN** o arquivo não é gravado e os valores desconhecidos não viram zeros
