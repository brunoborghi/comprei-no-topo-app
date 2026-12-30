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
O ranking de top pagadores MUST seguir o ano escolhido na página, MUST permitir filtrar por classe e entre `Recebido` e `A receber`, e MUST permitir ordenar por valor, participação, meses, DY ou YoC. DY e YoC só entram na ordenação quando algum pagador tem o dado. A lista MUST paginar quando exceder o lote.

#### Scenario: Filtrar pagadores por classe
- **GIVEN** o ranking com pagadores de FIIs e Ações BR
- **WHEN** o usuário filtra a classe FIIs
- **THEN** só tickers de FIIs permanecem no ranking, reordenados pelo critério ativo

#### Scenario: Pagadores do que falta receber
- **WHEN** o usuário escolhe `A receber`
- **THEN** o ranking lista só os proventos ainda não pagos do ano, com o total `a receber`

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
O Extrato MUST separar os pagamentos a receber, no grupo `A receber`, das movimentações realizadas e MUST omitir do resumo os totais sem movimentação no período.

#### Scenario: Pagamento futuro
- **GIVEN** um rendimento com pagamento marcado para janeiro
- **WHEN** a pessoa abre o Extrato em dezembro
- **THEN** o rendimento aparece no grupo `A receber`, com contagem e soma próprias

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

### Requirement: Frase de abertura de Proventos
Proventos MUST abrir com uma frase que informa em quantos meses do ano houve renda e a variação contra o mesmo período do ano anterior, acima do total recebido. Ela MUST dizer "todos os meses" só com três meses ou mais contados no ano. A frase MUST NOT citar valor em reais.

#### Scenario: Renda em todos os meses
- **GIVEN** renda nos doze meses de 2026 e 23,5% a mais que em 2025
- **WHEN** Proventos é exibida
- **THEN** a frase informa renda em todos os meses e 23,5% acima de 2025

#### Scenario: Meses sem pagamento
- **GIVEN** renda em 9 dos 12 meses
- **WHEN** Proventos é exibida
- **THEN** a frase informa 9 de 12 meses

#### Scenario: Sem ano anterior comparável
- **WHEN** não há período equivalente no ano anterior
- **THEN** a frase traz só a contagem de meses

#### Scenario: Começo do ano
- **GIVEN** janeiro de 2027 com renda
- **WHEN** Proventos é exibida
- **THEN** a frase informa renda em 1 mês de 2027, e não em todos os meses

#### Scenario: Ano sem renda de quem já recebeu
- **GIVEN** proventos recebidos em 2026 e nenhum em 2027
- **WHEN** Proventos é exibida em 2027
- **THEN** a frase informa que não houve provento em 2027 até agora

#### Scenario: Carteira que nunca recebeu
- **WHEN** a carteira não tem provento recebido em ano nenhum
- **THEN** a frase é a do tom escolhido para a trilha sem provento

### Requirement: Caminhos de Proventos
Proventos MUST oferecer como caminhos, quando houver dado, a classe que mais paga quando ela passa de 50% da renda do ano, com destino no bloco de proventos por classe. A data do próximo pagamento MUST aparecer no indicador A receber e MUST NOT se repetir como caminho. O cartão do próximo degrau da renda MUST continuar como está.

#### Scenario: Próximo pagamento
- **GIVEN** um pagamento previsto para 05/01/2027
- **WHEN** Proventos é exibida
- **THEN** o indicador A receber mostra a data
- **AND** não há caminho com ela

#### Scenario: Classe que mais paga
- **GIVEN** FIIs com 58% da renda do ano
- **WHEN** Proventos é exibida
- **THEN** há um caminho com a classe e 58%, que leva ao bloco por classe

### Requirement: Frase de abertura do Extrato
O Extrato MUST abrir com uma frase que conta as movimentações e as divide por tipo, tirada dos totais do resumo. O que falta receber MUST aparecer como parte própria. A seção A receber fica na mesma tela, e por isso o Extrato MUST NOT ter caminho até ela. Um tipo com zero MUST NOT aparecer. Com filtro ativo, a frase MUST dizer que a contagem é do filtro.

#### Scenario: Sem filtro
- **GIVEN** 102 movimentações, com 8 compras, 91 proventos, 1 aporte e 2 pagamentos a receber
- **WHEN** o Extrato é exibido
- **THEN** a frase informa os cinco números, e as partes somam o total
- **AND** retiradas e vendas, que são zero, não aparecem

#### Scenario: Com filtro
- **GIVEN** um filtro que deixa 12 movimentações
- **WHEN** o Extrato é exibido
- **THEN** a frase informa 12 movimentações neste filtro

### Requirement: Soma da frase do Extrato
As partes da frase de abertura do Extrato MUST somar o total. Bonificação, desdobramento, grupamento, amortização e taxa MUST aparecer juntos, no fim, como "outras". Uma movimentação MUST NOT contar em duas partes. Sem nenhum outro tipo na lista, a frase MUST trazer só o total.

#### Scenario: Tipos sem nome na frase
- **GIVEN** 105 movimentações, com 8 compras, 91 proventos, 1 aporte, 2 pagamentos a receber, 2 desdobramentos e 1 taxa
- **WHEN** o Extrato é exibido
- **THEN** a frase termina com "e 3 outras", e as partes somam 105

#### Scenario: Só tipos sem nome
- **GIVEN** 3 desdobramentos e nenhuma outra movimentação
- **WHEN** o Extrato é exibido
- **THEN** a frase informa 3 movimentações, sem partes
