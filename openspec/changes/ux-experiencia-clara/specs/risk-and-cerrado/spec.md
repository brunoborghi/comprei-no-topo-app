## ADDED Requirements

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

### Requirement: Correlação sob demanda
A matriz de correlação MUST iniciar fechada, com um resumo em linguagem comum, e MUST manter a consulta por par.

#### Scenario: Abrir a matriz
- **WHEN** a pessoa abre a aba Risco
- **THEN** vê o resumo e a ação para abrir a matriz
- **AND** ao abrir, a seleção de pares continua disponível

### Requirement: Leitura em palavras sob privacidade
Com valores ocultos, a leitura em palavras derivada da carteira MUST ficar oculta na tela e na semântica.

#### Scenario: Valores ocultos
- **WHEN** a pessoa oculta os valores
- **THEN** `Diversificada` e a comparação com o Ibovespa não aparecem nem são anunciadas
