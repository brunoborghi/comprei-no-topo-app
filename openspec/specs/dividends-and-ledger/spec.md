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

### Requirement: Conferência do resumo ao lançamento
O detalhamento SHALL respeitar a base e o mês selecionados.

#### Scenario: Conferência de proventos
- **WHEN** a pessoa abre um total e volta do Extrato
- **THEN** recebido, anunciado e estimado continuam separados e o período permanece selecionado

#### Scenario: Navegação por mês e ano
- **WHEN** uma barra mensal ou uma ligação com mês abre o Extrato
- **THEN** aplicar mês e ano simultaneamente e preservar o período ao fechar o detalhe
- **AND** recalcular cartões e contagens usando os mesmos lançamentos filtrados da lista

#### Scenario: Conferência de lançamentos por pagador e mês
- **WHEN** a pessoa abre um pagador ou uma célula do mapa anual
- **THEN** listar eventos do mesmo conjunto consolidado usado no resumo e separar valores anunciados dos recebidos
- **AND** permitir chegar ao detalhe com data, classe, situação, valor e dados de origem disponíveis, respeitando a privacidade

#### Scenario: Dados incompletos
- **WHEN** não houver base comparável, retenção detalhada ou estimativa mensal
- **THEN** sinalizar a ausência sem extrapolar tributos ou apresentar crescimento artificial
- **AND** usar o skeleton oficial na primeira carga, preservar conteúdo na atualização e oferecer nova tentativa em falhas

#### Scenario: Comparação anual sem soma de provisões
- **WHEN** a pessoa consulta o resumo anual em tela estreita ou ampla
- **THEN** o cartão de recebimentos e o de valores a receber aparecem juntos antes das médias
- **AND** manter ano, comparação, anunciado, estimado indisponível e exclusão do total sem cortar os rótulos

### Requirement: Revisão e recuperação de lançamentos e arquivos
O app SHALL validar o lançamento antes do envio, permitir desistir antes da confirmação e comunicar o resultado de cada operação de arquivo.

#### Scenario: Entrada inválida ou cancelada
- **WHEN** faltar ticker obrigatório ou um arquivo estiver malformado
- **THEN** informar o problema e permitir corrigir ou escolher outro arquivo sem gravar
- **AND** descartar retornos tardios após cancelar a leitura

#### Scenario: Revisão antes de gravar
- **WHEN** a pessoa abrir um extrato nativo CSV ou XLSX ou um backup JSON
- **THEN** mostrar a prévia local com data, moeda, situação e quantidade de registros a incluir
- **AND** manter duplicatas e conflitos ignorados até uma escolha explícita

#### Scenario: Interrupção de lote
- **WHEN** um lote ficar sem confirmação
- **THEN** interromper os seguintes, identificar o lote e os totais anteriores, atualizar a carteira quando necessário e orientar a conferência no extrato

#### Scenario: Exportação local
- **WHEN** a pessoa solicitar CSV, XLSX ou JSON
- **THEN** identificar o formato e distinguir arquivo preparado, cancelamento comunicado pelo sistema e falha com nova tentativa

### Requirement: Direito a proventos, moeda e reconciliação
O consolidado SHALL ligar cada pagamento ao direito, à sua base monetária e à eventual contraparte manual, sem deduplicar apenas por data ou ticker.

#### Scenario: Um ativo foi vendido após a data de direito e recebeu duas parcelas em datas distintas
- **WHEN** um ativo foi vendido após a data de direito e recebeu duas parcelas em datas distintas
- **THEN** cada parcela mantém a quantidade histórica correta e não reaparece se já vinculada ao extrato

#### Scenario: A data de pagamento ou o câmbio de evento internacional está ausente
- **WHEN** a data de pagamento ou o câmbio de evento internacional está ausente
- **THEN** o evento não vira pagamento confirmado por data ex e o total em reais sinaliza cobertura incompleta

#### Scenario: Conferência de quantidade elegível
- **WHEN** o direito era de dez unidades, com valor unitário sintético de 2 BRL, retenção informada de 3 BRL e nenhuma outra despesa
- **THEN** a memória apresenta bruto de 20 BRL e líquido de 17 BRL mesmo que a posição atual esteja encerrada

### Requirement: Extrato paginado e totais auditáveis
A consulta SHALL separar página, agregado e cobertura real e conservar a mesma revisão e filtros em toda a navegação.

#### Scenario: A consulta corresponde a 501 entradas e a primeira página mostra apenas parte
- **WHEN** a consulta corresponde a 501 entradas e a primeira página mostra apenas parte
- **THEN** a soma de todas as páginas bate com o agregado e a exportação da mesma revisão sem arredondamento por página

#### Scenario: O cursor é aplicado a filtro, proprietário ou revisão diferente
- **WHEN** o cursor é aplicado a filtro, proprietário ou revisão diferente
- **THEN** o cliente recebe motivo de reinício, descarta respostas antigas e não mistura páginas

#### Scenario: Corte do extrato
- **WHEN** uma única operação relevante ao filtro está além dos 500 registros recentes
- **THEN** a busca integral e a exportação a incluem e não interpretam ausência na primeira página como carteira vazia

### Requirement: Resumo de proventos em ordem de uso
Proventos MUST apresentar primeiro o total recebido no ano e depois o valor a receber. O gráfico mensal MUST destacar o total do ano até a pessoa escolher um mês. Estimativas ausentes MUST NOT ocupar espaço no resumo.

#### Scenario: Mês corrente sem pagamento
- **GIVEN** um ano com proventos e o mês corrente sem pagamento
- **WHEN** a tela abre
- **THEN** o gráfico destaca o total do ano, não `R$ 0,00`

### Requirement: Comparação anual equivalente
A variação entre anos MUST comparar o mesmo intervalo dos dois anos e MUST informar esse intervalo. Se o ano corrente fizer parte da comparação, os dois anos MUST terminar no mesmo dia e mês. Sem base equivalente, a tela MUST mostrar `Sem comparação` com o motivo.

#### Scenario: Ano corrente em andamento
- **GIVEN** a data de hoje é 10 de março de 2026
- **WHEN** a pessoa compara 2026 com 2025
- **THEN** o percentual considera 1º de janeiro a 10 de março nos dois anos

#### Scenario: Dois anos encerrados
- **WHEN** a pessoa compara 2024 com 2023
- **THEN** o percentual considera de janeiro a dezembro nos dois anos

#### Scenario: Carteira mais nova que o período
- **GIVEN** a primeira movimentação ocorreu em novembro de 2025
- **WHEN** a pessoa compara 2026 com 2025
- **THEN** a tela mostra `Sem comparação` e informa quando a carteira começou

#### Scenario: Ano anterior sem proventos ou dados parciais
- **WHEN** o total anterior é zero ou os dados de proventos estão parciais
- **THEN** nenhum percentual aparece e a tela informa o motivo

### Requirement: Previstos separados de realizados
O Extrato MUST separar pagamentos previstos de movimentações realizadas e MUST omitir do resumo os totais sem movimentação no período.

#### Scenario: Pagamento futuro
- **GIVEN** um rendimento previsto para janeiro
- **WHEN** a pessoa abre o Extrato em dezembro
- **THEN** o rendimento aparece no grupo de previstos, com contagem e soma próprias

#### Scenario: Período sem aportes
- **WHEN** o período não tem aportes nem retiradas
- **THEN** o resumo não destaca `R$ 0,00` de aportes

### Requirement: Próximo degrau da renda em Proventos
A página de Proventos MUST mostrar o próximo degrau da trilha da renda, com o rótulo e o progresso em percentual, quando houver um. O cartão MUST levar à aba Renda da Travessia e MUST NOT aparecer quando não há próximo degrau. Quando a leitura dos degraus próprios falha e não há leitura anterior confirmada na sessão, o cartão MUST NOT aparecer: o próximo degrau da meta poderia pular um degrau próprio menor. Nesse caso a página MUST NOT mostrar aviso nem reservar espaço no lugar do cartão.

#### Scenario: Degrau em andamento
- **GIVEN** o próximo degrau "Mercado" em 25%
- **WHEN** a página de Proventos é exibida
- **THEN** o cartão mostra "Mercado" e 25%

#### Scenario: Todos os degraus cobertos
- **WHEN** todos os degraus estão cobertos
- **THEN** o cartão não aparece

#### Scenario: Falha na leitura dos degraus próprios
- **GIVEN** uma meta com degrau em andamento
- **WHEN** a leitura dos degraus próprios falha, sem leitura anterior na sessão
- **THEN** o cartão não aparece
- **AND** a página não mostra aviso nem espaço vazio no lugar dele

#### Scenario: Conta sem degraus próprios
- **GIVEN** uma meta com degrau em andamento e nenhum degrau próprio gravado
- **WHEN** a leitura dos degraus próprios termina com sucesso
- **THEN** o cartão mostra o próximo degrau da meta
