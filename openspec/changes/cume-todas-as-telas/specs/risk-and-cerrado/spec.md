## ADDED Requirements

### Requirement: Carteira vazia em todas as abas de Risco e metas
Com a carteira vazia, toda aba de Risco e metas MUST mostrar o vazio de primeiro uso, com o motivo e a ação. Nenhuma aba MUST mostrar valores zerados como se fossem resultado.

#### Scenario: Aba Simulações sem carteira
- **WHEN** a carteira está vazia e a pessoa abre a aba Simulações
- **THEN** a aba mostra o vazio com a ação de registrar
- **AND** "R$ 0,00" não aparece como resultado de simulação

### Requirement: Falha da carteira em Risco e metas
Quando a leitura da carteira falha e não há dado a mostrar, a mensagem de falha MUST ficar no meio da área da página, com o título no tamanho de página e a ação de tentar de novo.

#### Scenario: Falha sem dado na tela
- **WHEN** Risco e metas é aberto e a leitura da carteira falha
- **THEN** a mensagem aparece no meio da área da página, com título de página e "Tentar de novo"

### Requirement: Nota identificada pelo ativo
Cada controle de nota MUST ter nome acessível com o ativo a que se refere. Falha, consulta em andamento e importação das notas MUST aparecer como estado da região, e não só no subtítulo do card.

#### Scenario: Leitor de tela na nota
- **WHEN** o leitor de tela foca o deslizante de nota de um ativo
- **THEN** ele anuncia o ativo e a nota atual

#### Scenario: Falha ao ler as notas
- **WHEN** a leitura das notas falha
- **THEN** a região mostra a falha com "Tentar de novo", e a prévia continua disponível

### Requirement: Risco e metas na largura toda
Risco e metas MUST ocupar a largura inteira da área útil. A matriz de correlação MUST dividir a linha com outro bloco em áreas largas, em vez de deixar o resto do card vazio. A legenda das metas MUST manter nome e valor próximos em qualquer largura. Passar o ponteiro sobre uma meta MUST NOT reconstruir o editor de metas.

#### Scenario: Correlação em 2560
- **WHEN** a aba Risco é exibida numa janela de 2560 px
- **THEN** o card da correlação divide a linha com outro bloco

#### Scenario: Legenda das metas em 2560
- **WHEN** a aba Metas é exibida numa janela de 2560 px
- **THEN** o valor de cada meta fica junto do nome, e não na outra ponta da linha

#### Scenario: Ponteiro sobre uma meta
- **WHEN** a pessoa passa o ponteiro sobre uma linha de meta durante a edição
- **THEN** só o realce da linha muda, e o campo em edição mantém o foco e o texto

### Requirement: Volatilidade ao lado da concentração
Quando o card de volatilidade fica ao lado do card de concentração, `Volatilidade` MUST ficar em cima de `Retorno ajustado ao risco`, no mesmo card, em vez de os dois dividirem uma faixa só com a metade de baixo vazia.

#### Scenario: Volatilidade em 2560
- **WHEN** a aba Risco é exibida numa janela de 2560 px
- **THEN** `Retorno ajustado ao risco` aparece embaixo de `Volatilidade`, separado por um divisor, como em 1440
- **AND** o card termina na mesma altura do card de concentração

### Requirement: Desvio da meta com um nome só
A distância entre o peso atual e o peso da meta MUST se chamar `Desvio da meta` nos títulos e na leitura falada, e `Desvio` na coluna da tabela de dados do gráfico. `Diferença` e `Distância` MUST NOT dar nome a essa medida nesses lugares.

#### Scenario: Tabela de dados do desvio
- **WHEN** a pessoa abre os dados do gráfico de desvio por classe
- **THEN** as colunas são `Classe`, `Atual`, `Meta` e `Desvio`

#### Scenario: Leitura falada do desvio
- **WHEN** o leitor de tela foca o gráfico de desvio em Risco e metas, na Visão geral ou no fechamento do mês
- **THEN** a leitura começa por `Desvio da meta por classe`

## MODIFIED Requirements

### Requirement: Diagrama do Cerrado e Sugestão de Aporte
The system MUST allow assigning a conviction score (`1` to `10`) to each portfolio asset, persisting `cerradoNotes` in `/users/{uid}`, and computing ideal target weights proportional to score (`score / sum(scores)`) to suggest where to allocate a new cash contribution.

#### Scenario: Edição de notas no mobile sem quebra de cabeçalho
- GIVEN the user opens the `Notas por ativo` tab of `Risco e Metas` on a mobile viewport (`< 768px`)
- WHEN the user changes any asset score
- THEN `Cancelar edição` and `Salvar notas` MUST appear in a footer pinned to the bottom of the page, outside the scroll area, and MUST NOT appear in the `Diagrama do Cerrado` card header
- AND the footer MUST stay in place while the list scrolls, and MUST disappear when the edit is cancelled or saved
- AND `Redefinir notas para 5` MUST stay in the card header, only while some score differs from 5, with the card title and subtitle full-width above it, without collapsing into vertical single-character lines.

#### Scenario: Edição de metas e de notas ao mesmo tempo
- **GIVEN** a pessoa mudou uma meta e não salvou
- **WHEN** ela muda uma nota na aba `Notas por ativo`
- **THEN** o rodapé traz as ações das duas edições, sem sobreposição, cada grupo com o nome da sua aba, e o da aba aberta vem primeiro
- **AND** cancelar ou salvar uma edição não muda a outra

#### Scenario: Simulação de novo aporte pelo Diagrama do Cerrado
- GIVEN the user enters a new contribution amount (e.g., `R$ 5.000,00`)
- WHEN the allocation engine runs
- THEN it MUST prioritize assets with the largest negative gap between ideal score weight and current portfolio weight, never recommending negative buys.

### Requirement: Selic de referência e aporte mascarado
O Sharpe de `Risco e metas` MUST usar o CDI mensal do relatório de retornos, com 12 meses em comum ou mais. A tela MUST dizer que a comparação é com o CDI e MUST NOT exibir a taxa em número. Com valores ocultos, o campo `Aporte simulado` MUST mascarar o valor em reais. A tela MUST oferecer volta para Visão geral, Ativos ou Proventos. Diversificação e saúde MUST usar o mesmo serviço da Visão Geral.

#### Scenario: Taxa de referência visível
- **GIVEN** o snapshot macro com a Selic do dia
- **WHEN** `Risco e metas` mostra o Sharpe
- **THEN** a tela diz que o Sharpe compara com o CDI
- **AND** nenhuma taxa da Selic ou do CDI aparece em número

#### Scenario: Menos de 12 meses em comum
- **GIVEN** um relatório de retornos com menos de 12 meses em comum com o CDI
- **WHEN** o Sharpe é exibido
- **THEN** o valor é o travessão, com quantos meses são precisos e quantos existem

#### Scenario: Aporte mascarado
- **GIVEN** valores ocultos em `Risco e metas`
- **WHEN** o campo `Aporte simulado` é exibido
- **THEN** o valor em reais não aparece em claro
- **AND** o campo fica só para leitura

### Requirement: Leitura em palavras sob privacidade
Valores ocultos cobrem dinheiro e quantidade. A leitura em palavras derivada de um índice, e o próprio índice, MUST continuar na tela e na semântica.

#### Scenario: Valores ocultos
- **WHEN** a pessoa oculta os valores
- **THEN** `Diversificada`, o Sharpe, o Beta e a concentração continuam visíveis e são anunciados
- **AND** a comparação com o Ibovespa continua na ajuda do Beta
