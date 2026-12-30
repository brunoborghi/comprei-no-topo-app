## ADDED Requirements

### Requirement: Proventos e Extrato na largura toda
Proventos e Extrato MUST ocupar a largura inteira da área útil e refluir pela largura da área. A faixa de indicadores MUST respeitar a largura máxima por item. O gráfico mensal de Proventos MUST dividir a linha com o bloco vizinho em áreas largas, em vez de ocupar a linha sozinho. A tabela do Extrato MUST esticar até a margem direita.

#### Scenario: Proventos em 2560
- **WHEN** Proventos é exibido numa janela de 2560 px
- **THEN** o gráfico mensal divide a linha com o bloco seguinte
- **AND** os indicadores ficam alinhados à esquerda, sem se espalhar

#### Scenario: Extrato em 2560
- **WHEN** o Extrato é exibido numa janela de 2560 px
- **THEN** a tabela "Realizados" vai da margem esquerda à direita da área útil

### Requirement: Falha da carteira no Extrato
Quando a leitura da carteira falha e não há dado a mostrar, a mensagem de falha MUST ficar no meio da área da página, com o título no tamanho de página e a ação de tentar de novo. Em Proventos, onde as abas continuam à vista, o título MUST ficar no tamanho de seção.

#### Scenario: Falha sem dado na tela
- **WHEN** o Extrato é aberto e a leitura da carteira falha
- **THEN** a mensagem aparece no meio da área da página, com título de página e "Tentar de novo"

#### Scenario: Falha em Proventos
- **WHEN** Proventos é aberto e a leitura da carteira falha
- **THEN** as abas continuam à vista, e a mensagem usa o título de seção

### Requirement: Extrato vazio com ação
O Extrato sem registros MUST mostrar o vazio com o motivo e uma ação. Com filtro aplicado, a ação MUST limpar o filtro. Sem nenhum registro, a ação MUST levar ao registro.

#### Scenario: Filtro sem resultado
- **WHEN** a busca ou o grupo escolhido não tem registros
- **THEN** o vazio é o de filtro, com uma ação que limpa o filtro

#### Scenario: Carteira sem registros
- **WHEN** a carteira não tem nenhum registro
- **THEN** o vazio é o de primeiro uso, com a ação que abre o registro

### Requirement: Valores do histórico pelos componentes do sistema
O histórico da carteira e o painel do registro MUST mostrar dinheiro, variação, período e paginação pelos componentes do sistema (`CntAmount`, `CntDelta`, `CntDateRange` e o paginador), com a máscara de valores ocultos do próprio componente.

#### Scenario: Painel do registro com valores ocultos
- **WHEN** o painel de um registro é aberto com valores ocultos
- **THEN** valor, quantidade e preço unitário aparecem mascarados, com a mesma largura
- **AND** data, ativo e tipo continuam visíveis

#### Scenario: Data inválida no período
- **WHEN** a pessoa informa um período em que o início vem depois do fim
- **THEN** o erro aparece abaixo do campo, dizendo como corrigir

### Requirement: Provento a receber com um nome só
O provento ainda não pago MUST se chamar `A receber` em toda tela que o mostra, na legenda, na tabela de dados, no selo de situação e na leitura falada. Isso inclui os gráficos mensal e anual, o mapa anual, a faixa de meses, a escada de proventos por ação, a Visão geral e a Independência financeira. Uma soma que inclua estimativa MUST NOT se chamar `A receber`.

#### Scenario: Mesmo nome nos cartões e nos gráficos
- **GIVEN** um ano com proventos recebidos e proventos ainda não pagos
- **WHEN** a pessoa lê os gráficos de proventos, o mapa anual, a faixa de meses ou a escada de proventos por ação
- **THEN** a parte hachurada se chama `A receber`, o mesmo nome dos cartões, na legenda, na tabela de dados e na leitura falada
- **AND** `Previsto` e `Anunciado` não aparecem como nome desse valor

#### Scenario: Provento a receber fora de Proventos
- **GIVEN** uma carteira com pagamentos ainda não feitos
- **WHEN** a pessoa abre a Visão geral ou a Independência financeira
- **THEN** o cartão `Próximos proventos` sem um crédito em destaque diz `Total a receber`
- **AND** o indicador `Proventos a receber` da Visão geral não repete o nome na legenda
- **AND** a renda da carteira na Independência separa `Recebido em 12 meses` de `A receber`

## MODIFIED Requirements

### Requirement: Recebido do ano exclui proventos anunciados e duplicatas
O workspace `Proventos e Extrato` MUST calcular `Recebido` do ano-calendário, a média mensal derivada e o heatmap apenas com proventos `Pago` da série consolidada. Lançamentos ainda não pagos MUST aparecer em `A receber` e MUST NOT entrar no total recebido. O mesmo rendimento mensal de FII MUST aparecer uma única vez na célula do heatmap.

#### Scenario: Heatmap de FII sem rendimento duplicado
- **GIVEN** a carteira real em 2026 com posição de `HGRU11` e rendimento mensal oficial de junho a dezembro igual a `R$ 361,00`
- **WHEN** o usuário abre o `Mapa Anual (Heatmap)` no ano 2026
- **THEN** cada célula mensal de `HGRU11` nesse intervalo mostra o valor de um único pagamento, e não o dobro

#### Scenario: Anunciado de dezembro separado do recebido
- **GIVEN** proventos de `PETR4` e `BTLG11` com pagamento posterior à data atual e status `A Receber`
- **WHEN** o usuário visualiza os cards de `Proventos e Extrato` no ano corrente
- **THEN** esses valores somam em `A receber em` seguido do ano, o indicador `Recebido` do ano não os inclui e o heatmap não os trata como renda já paga

#### Scenario: Total recebido de 2026 após reconciliação
- **GIVEN** a carteira real reconciliada com a série canônica de proventos de 2026
- **WHEN** o usuário abre `Proventos e Extrato` com o filtro `Líquido` e o ano `2026`
- **THEN** o KPI `Recebido em 2026` fica na mesma ordem de grandeza dos pagamentos líquidos já efetuados, sem o excesso causado por FII duplicado ou por provento ainda não pago

### Requirement: Filtros do ranking de pagadores
O ranking de top pagadores MUST seguir o ano escolhido na página, MUST permitir filtrar por classe e entre `Recebido` e `A receber`, e MUST permitir ordenar por valor, participação, meses, DY ou YoC. DY e YoC só entram na ordenação quando algum pagador tem o dado. A lista MUST paginar quando exceder o lote.

#### Scenario: Filtrar pagadores por classe
- **GIVEN** o ranking com pagadores de FIIs e Ações BR
- **WHEN** o usuário filtra a classe FIIs
- **THEN** só tickers de FIIs permanecem no ranking, reordenados pelo critério ativo

#### Scenario: Pagadores do que falta receber
- **WHEN** o usuário escolhe `A receber`
- **THEN** o ranking lista só os proventos ainda não pagos do ano, com o total `a receber`

### Requirement: Conferência do resumo ao lançamento
O detalhamento SHALL respeitar a base e o mês selecionados.

#### Scenario: Conferência de proventos
- **WHEN** a pessoa abre um total e volta do Extrato
- **THEN** recebido, a receber e estimado continuam separados e o período permanece selecionado

#### Scenario: Navegação por mês e ano
- **WHEN** uma barra mensal ou uma ligação com mês abre o Extrato
- **THEN** aplicar mês e ano simultaneamente e preservar o período ao fechar o detalhe
- **AND** recalcular cartões e contagens usando os mesmos lançamentos filtrados da lista

#### Scenario: Conferência de lançamentos por pagador e mês
- **WHEN** a pessoa abre um pagador ou uma célula do mapa anual
- **THEN** listar eventos do mesmo conjunto consolidado usado no resumo e separar os valores a receber dos recebidos
- **AND** permitir chegar ao detalhe com data, classe, situação, valor e dados de origem disponíveis, respeitando a privacidade

#### Scenario: Dados incompletos
- **WHEN** não houver base comparável, retenção detalhada ou estimativa mensal
- **THEN** sinalizar a ausência sem extrapolar tributos ou apresentar crescimento artificial
- **AND** usar o skeleton oficial na primeira carga, preservar conteúdo na atualização e oferecer nova tentativa em falhas

#### Scenario: Comparação anual sem soma de provisões
- **WHEN** a pessoa consulta o resumo anual em tela estreita ou ampla
- **THEN** o recebido e o valor a receber aparecem juntos, antes das médias
- **AND** manter ano, comparação, valor a receber e o aviso de que ele fica fora do recebido, sem cortar os rótulos

### Requirement: Previstos separados de realizados
O Extrato MUST separar os pagamentos a receber, no grupo `A receber`, das movimentações realizadas e MUST omitir do resumo os totais sem movimentação no período.

#### Scenario: Pagamento futuro
- **GIVEN** um rendimento com pagamento marcado para janeiro
- **WHEN** a pessoa abre o Extrato em dezembro
- **THEN** o rendimento aparece no grupo `A receber`, com contagem e soma próprias

#### Scenario: Período sem aportes
- **WHEN** o período não tem aportes nem retiradas
- **THEN** o resumo não destaca `R$ 0,00` de aportes
