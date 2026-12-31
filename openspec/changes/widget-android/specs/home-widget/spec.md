# Delta: home-widget

## ADDED Requirements

### Requirement: Widget de tela inicial com a variação do dia
O app SHALL oferecer no Android um widget de tela inicial 4 × 2 que mostra a variação da carteira em display, com sinal e cor pelo sinal, o valor em reais, a linha dos últimos 30 dias com o nível do topo e o ponto de chegada, e a hora do dado, lidos do retrato publicado pela API.

#### Scenario: Pregão em alta
- **GIVEN** um retrato com `day.pct` positivo e o pregão aberto
- **WHEN** o widget é desenhado
- **THEN** o número aparece com o sinal de mais em `positive`, o rótulo é "Hoje" e a hora é a de `asOf`

#### Scenario: Queda
- **GIVEN** um retrato com `day.pct` negativo
- **WHEN** o widget é desenhado
- **THEN** o número aparece com o menos tipográfico em `negative`

#### Scenario: Zero
- **GIVEN** um retrato com `day.pct` igual a zero
- **WHEN** o widget é desenhado
- **THEN** o número aparece em `textPrimary`, sem cor de ganho nem de perda

#### Scenario: O app não calcula
- **GIVEN** um retrato sem `day`
- **WHEN** o widget é desenhado
- **THEN** o número é um travessão e nenhuma variação é derivada no aparelho

### Requirement: Faixa que muda com o momento
O widget SHALL mostrar na faixa inferior o cartão válido de maior prioridade no relógio do aparelho, entre os que o retrato traz, e SHALL trocar de cartão na virada da janela sem depender de rede.

#### Scenario: Depois do fechamento
- **GIVEN** um retrato com o cartão `income` válido às 18:00
- **WHEN** o relógio do aparelho marca 18:00
- **THEN** a faixa mostra o total a receber e o próximo crédito, com ticker e data

#### Scenario: Virada sem rede
- **GIVEN** um retrato guardado com `movers` até as 17:00 e `income` a partir daí, e o aparelho sem conexão
- **WHEN** o relógio passa das 17:00
- **THEN** a faixa passa de `movers` para `income`

#### Scenario: Toque na faixa
- **GIVEN** dois ou mais cartões no retrato
- **WHEN** o investidor toca na faixa
- **THEN** o widget mostra o próximo cartão e volta ao automático na próxima virada de janela

#### Scenario: Novo topo
- **GIVEN** um retrato com o cartão `peak` na janela dele
- **WHEN** o widget é desenhado
- **THEN** a faixa registra o novo topo e o ponto de chegada fica no nível do topo

### Requirement: Dado antigo e ausência de dado
O widget SHALL dizer de quando é o dado quando ele não for atual e SHALL mostrar o estado "Sem dado", com o próximo passo, quando não houver retrato.

#### Scenario: Dado de outro dia
- **GIVEN** um retrato lido ontem durante o pregão e nenhuma resposta da API desde então
- **WHEN** o widget é desenhado
- **THEN** a hora vira a data e a hora do dado, em `warning`, e o número continua visível

#### Scenario: Fim de semana
- **GIVEN** um retrato lido depois do fechamento de sexta-feira
- **WHEN** o widget é desenhado no domingo, sem rede
- **THEN** o dado não é marcado como antigo

#### Scenario: Sessão expirada
- **GIVEN** nenhum retrato guardado, ou a conta desconectada
- **WHEN** o widget é desenhado
- **THEN** aparecem "Sem dado" e "Abra o app para atualizar", sem linha e sem número

#### Scenario: Saída da conta
- **GIVEN** um widget com retrato na tela inicial
- **WHEN** o investidor sai da conta no app
- **THEN** o retrato guardado é apagado e o widget passa a "Sem dado"

### Requirement: Valores ocultos no widget
Com "Valores ocultos" ligado no app, o widget SHALL esconder todo valor em dinheiro e SHALL manter percentuais, tickers, datas e a forma da linha, sem mudar de tamanho.

#### Scenario: Antes da primeira abertura do app
- **GIVEN** um widget que ainda não recebeu a preferência do app
- **WHEN** ele é desenhado
- **THEN** o dinheiro aparece mascarado

#### Scenario: Valores ocultos
- **GIVEN** "Valores ocultos" ligado
- **WHEN** o widget mostra o cartão de proventos
- **THEN** o total a receber e o valor do dia ficam mascarados e a variação percentual continua visível

### Requirement: Atualização e leitura
O widget SHALL atualizar ao abrir o app e em segundo plano no máximo a cada 15 minutos, e SHALL expor ao leitor de tela a frase de leitura do momento, sem dinheiro quando os valores estiverem ocultos.

#### Scenario: Nada mudou
- **GIVEN** um retrato guardado com `ETag`
- **WHEN** a API responde `304`
- **THEN** o widget mantém o retrato e a hora do dado

#### Scenario: Leitor de tela
- **GIVEN** o leitor de tela ligado
- **WHEN** o foco chega ao widget
- **THEN** ele ouve o momento, a variação com o sentido e a hora do dado
