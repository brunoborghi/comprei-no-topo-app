# Capability: Risco, Correlação e Diagrama do Cerrado

## Purpose
Avalia risco quantitativo da carteira (volatilidade anualizada, beta ponderado, Índice Sharpe estimado, matriz de correlação entre grupos de ativos) e fornece o Diagrama do Cerrado para rebalanceamento disciplinado por nota (1 a 10).

## Requirements

### Requirement: Métricas Quantitativas de Risco (Domain Puro)
The Domain layer MUST calculate weighted portfolio volatility, portfolio beta, estimated Sharpe ratio (using reference Selic/CDI rate), and class/group concentration deterministically from a single shared domain service so that `Risco e Metas` and `Visão Geral` always display identical figures.

#### Scenario: Recálculo de risco ao alterar composição da carteira
- GIVEN the user adds or sells an asset
- WHEN risk metrics recalculate
- THEN weighted volatility, beta, and Sharpe MUST recalculate with zero network dependency and match the exact values shown in `Visão Geral`.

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

### Requirement: Cards de KPI na largura útil
Os cards de Sharpe, volatilidade, beta, concentração e diversificação em `Risco e Metas` MUST ocupar a largura útil do conteúdo. Em viewport médio a grade MUST usar mais de uma coluna quando os cards couberem, sem deixar uma faixa vazia à direita.

#### Scenario: Viewport médio com cinco cards
- **GIVEN** `Risco e Metas` aberto em uma largura entre tablet e desktop largo
- **WHEN** os cards de KPI renderizam
- **THEN** eles se distribuem na largura disponível
- **AND** a grade não cai para uma única coluna enquanto dois cards cabem lado a lado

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

### Requirement: Jornada de risco, metas e simulações
A tela SHALL separar Risco, Metas, Notas por ativo e Simulações e compartilhar o editor de metas por classe com a Visão Geral.

#### Scenario: Leitura parcial da carteira
- **WHEN** a carteira ainda não foi confirmada
- **THEN** usar o skeleton oficial na carga inicial, manter a carteira já obtida ao atualizar e oferecer nova tentativa em falhas
- **AND** distinguir ausência de dados de risco de um resultado medido igual a zero

#### Scenario: Comparar exposições
- **WHEN** a pessoa consulta Risco
- **THEN** mostrar a concentração, o HHI e as cinco maiores posições com escala explícita
- **AND** permitir selecionar pares da matriz e identificar seu caráter ilustrativo

#### Scenario: Editar metas por classe
- **WHEN** uma edição deixa o total fora da tolerância de 100%
- **THEN** mostrar a soma, impedir o salvamento e oferecer normalização ou restauração
- **AND** cancelar restaura os valores confirmados e salvar não gera movimentos financeiros

#### Scenario: Prévia e confirmação de notas
- **WHEN** a pessoa altera a nota ou o aporte simulado
- **THEN** recalcular os pesos e distribuir os centavos sem gravar durante a prévia
- **AND** salvar o conjunto uma vez por confirmação e manter o rascunho disponível após falha

#### Scenario: Testar cenários sem beta
- **WHEN** a pessoa escolhe uma queda de mercado ou alta da taxa de juros
- **THEN** informar as classes expostas, as hipóteses, o impacto e o patrimônio simulado
- **AND** identificar a duração assumida e preservar as metas, notas e posições reais

### Requirement: Linguagem de risco na navegação
Os destinos SHALL explicar termos técnicos no contexto de uso.

#### Scenario: Exploração de risco
- **WHEN** a pessoa encontra Sharpe, Beta ou uma projeção
- **THEN** há explicação breve de significado e unidade sem alterar o indicador

### Requirement: Risco, correlações e sensibilidade a juros
O app SHALL mostrar amostra e origem do risco, sem preencher pares desconhecidos com números ilustrativos.

#### Scenario: Um par de ativos não tem pontos comuns suficientes
- **WHEN** a API informa correlação indisponível para um par
- **THEN** a matriz mostra a indisponibilidade com o número de observações, sem coeficiente ilustrativo

#### Scenario: Um produto não tem duração observada
- **WHEN** um produto não tem duração observada
- **THEN** a simulação informa cobertura e hipótese, sem atribuir precisão ou salvar alterações de metas

### Requirement: Risco lido por pergunta
Risco e metas MUST agrupar os indicadores em concentração, volatilidade e retorno ajustado ao risco. A diversificação MUST mostrar a leitura em palavras com as mesmas faixas da Visão geral. Volatilidade, Sharpe e Beta MUST ser comparados com uma referência na ajuda do indicador e MUST NOT receber juízo como bom, ruim, alto ou baixo.

#### Scenario: Diversificação igual nas duas telas
- **GIVEN** uma carteira com HHI de 845
- **WHEN** a pessoa consulta a Visão geral e Risco e metas
- **THEN** as duas mostram `Diversificada` e o número fica disponível na ajuda

#### Scenario: Retorno comparado ao CDI
- **GIVEN** um Sharpe de 0,78
- **WHEN** a pessoa abre a ajuda do Índice de Sharpe
- **THEN** a ajuda informa que a carteira rendeu acima do CDI
- **AND** a tela não usa cor de ganho nem classifica o resultado como bom

#### Scenario: Beta próximo de um
- **GIVEN** um Beta entre 0,95 e 1,05
- **WHEN** a leitura é exibida
- **THEN** ela informa que a carteira oscila como o Ibovespa

#### Scenario: Volatilidade sem referência
- **WHEN** a volatilidade do Ibovespa não está disponível no mesmo período
- **THEN** a tela mostra apenas o número e a explicação

#### Scenario: Amostra insuficiente
- **GIVEN** sete meses de histórico
- **WHEN** o indicador exige doze
- **THEN** a tela informa quantos meses existem e quantos são necessários, sem `n=7`

### Requirement: Leitura em palavras sob privacidade
Valores ocultos cobrem dinheiro e quantidade. A leitura em palavras derivada de um índice, e o próprio índice, MUST continuar na tela e na semântica.

#### Scenario: Valores ocultos
- **WHEN** a pessoa oculta os valores
- **THEN** `Diversificada`, o Sharpe, o Beta e a concentração continuam visíveis e são anunciados
- **AND** a comparação com o Ibovespa continua na ajuda do Beta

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

### Requirement: Frase de abertura de Risco e metas
A aba Risco MUST abrir com uma frase que traz a leitura em palavras da diversificação e o peso das três maiores posições.

#### Scenario: Concentração moderada
- **GIVEN** diversificação lida como moderada e três posições com 67% da carteira
- **WHEN** a aba Risco é exibida
- **THEN** a frase informa a concentração moderada e os 67%

#### Scenario: Menos de três posições
- **WHEN** a carteira tem duas posições
- **THEN** a frase informa que toda a carteira está em duas posições

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** a aba Risco é exibida
- **THEN** a frase é a mesma

### Requirement: Maior queda com a linha do topo
A aba Risco MUST mostrar a queda máxima em um bloco próprio, antes da concentração, com uma frase que informa o tamanho e o período da queda e com a linha do patrimônio no período, o alfinete no topo de onde a queda partiu, o nível tracejado e o vão hachurado. O indicador de queda máxima MUST NOT se repetir no bloco de volatilidade. Sem a série do patrimônio, o bloco MUST mostrar a frase e as datas, sem desenho. O bloco MUST NOT pedir dado novo à API.

#### Scenario: Queda com série
- **GIVEN** uma queda máxima de 9,1% entre 03/02/2026 e 07/04/2026 e a série do patrimônio do período
- **WHEN** a aba Risco é exibida
- **THEN** o bloco informa 9,1%, de fevereiro a abril de 2026
- **AND** o desenho marca o topo e hachura o vão até a linha

#### Scenario: Sem série
- **WHEN** a série do patrimônio não está disponível
- **THEN** o bloco mostra a frase e as datas, sem desenho

#### Scenario: Nenhuma queda
- **WHEN** a queda máxima do período é zero
- **THEN** a frase informa que não houve queda no período analisado

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** o bloco é exibido
- **THEN** percentual, datas, nível e hachura permanecem
- **AND** a escala em reais não aparece

### Requirement: Um percentual só para a maior queda
No bloco da maior queda, o percentual MUST ser só o da frase. O desenho usa o saldo de fim de mês, que mede a queda de outro jeito, e MUST NOT trazer percentual próprio.

#### Scenario: Cursor no desenho
- **GIVEN** uma queda de 9,1% pela rentabilidade diária e de 8,9% pelo saldo mensal
- **WHEN** a pessoa passa pelos pontos do desenho
- **THEN** o desenho não mostra o percentual de cada ponto

### Requirement: Caminhos de Risco e metas
A aba Risco MUST oferecer como caminhos, quando houver dado: o maior desvio da meta a partir de 5 pontos percentuais, com destino na aba Metas; o número de compras em travessia, com destino na aba Topos da Travessia; e a maior posição a partir de 25% da carteira, com destino no Raio-X dela.

#### Scenario: Desvio acima do limite
- **GIVEN** Ações BR 9 pontos percentuais acima da meta
- **WHEN** a aba Risco é exibida
- **THEN** há um caminho com a classe e o desvio, que abre a aba Metas

#### Scenario: Desvio abaixo do limite
- **WHEN** o maior desvio é de 3 pontos percentuais
- **THEN** esse caminho não aparece
