## ADDED Requirements

### Requirement: FIRE, renda histórica e hipóteses de projeção
A projeção SHALL separar hipóteses locais, metas persistidas, renda observada e extrapolada sem gravar parâmetros por mera simulação.

#### Scenario: Uma compra ocorreu no fim da janela de doze meses
- **WHEN** uma compra ocorreu no fim da janela de doze meses
- **THEN** renda recebida reflete o direito histórico e qualquer extrapolação com posição atual é identificada

#### Scenario: A pessoa muda premissas locais ou não há taxa verificável
- **WHEN** a pessoa muda premissas locais ou não há taxa verificável
- **THEN** a meta da carteira não é alterada e o resultado mostra a hipótese ou indisponibilidade correspondente

#### Scenario: Cenário sem alcance
- **WHEN** a renda desejada não é alcançada no horizonte da simulação
- **THEN** o resumo e a tabela informam a limitação do período e não projetam uma data artificial
