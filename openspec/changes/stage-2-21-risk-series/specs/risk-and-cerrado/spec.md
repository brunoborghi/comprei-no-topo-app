## ADDED Requirements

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
