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
- GIVEN the user opens `Risco e Metas` on a mobile viewport (`< 768px`) and drags any asset conviction slider
- WHEN the dirty-state action buttons (`Resetar` and `Salvar notas`) appear in the `Rebalanceamento por Nota — Diagrama do Cerrado` card header
- THEN the card title and subtitle MUST remain full-width above the action buttons without collapsing into vertical single-character lines.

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
`Risco e Metas` MUST mostrar a Selic ou o CDI de referência vindo da fonte macro já disponível, nunca uma taxa hardcoded. Com privacidade ativa, o campo de novo aporte MUST mascarar o valor em reais. A tela MUST oferecer volta para Visão Geral, Ativos ou Proventos. Diversificação e saúde MUST usar o mesmo serviço da Visão Geral.

#### Scenario: Taxa de referência visível
- **GIVEN** o snapshot macro com Selic
- **WHEN** `Risco e Metas` renderiza o Sharpe
- **THEN** a taxa exibida é a do snapshot
- **AND** a tela não fixa `11,75%` quando a fonte traz outro valor

#### Scenario: Aporte mascarado
- **GIVEN** privacidade ativa em `Risco e Metas`
- **WHEN** o campo de novo aporte renderiza
- **THEN** o valor em reais não aparece em claro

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
O cálculo de risco SHALL usar observações temporais comparáveis e indicar amostra e origem em vez de preencher pares desconhecidos com números ilustrativos.

#### Scenario: Um par de ativos não tem pontos comuns suficientes
- **WHEN** um par de ativos não tem pontos comuns suficientes
- **THEN** a correlação é indisponível com número de observações e não recebe coeficiente ilustrativo

#### Scenario: Um produto não tem duração observada
- **WHEN** um produto não tem duração observada
- **THEN** a simulação informa cobertura e hipótese, sem atribuir precisão ou salvar alterações de metas

#### Scenario: Referência sem variância
- **WHEN** o benchmark permanece constante durante a janela comum
- **THEN** a estimativa dependente de sua variância é indisponível com explicação, sem erro de divisão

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
Com valores ocultos, a leitura em palavras derivada da carteira MUST ficar oculta na tela e na semântica.

#### Scenario: Valores ocultos
- **WHEN** a pessoa oculta os valores
- **THEN** `Diversificada` e a comparação com o Ibovespa não aparecem nem são anunciadas
