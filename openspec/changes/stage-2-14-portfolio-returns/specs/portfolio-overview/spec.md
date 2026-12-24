## ADDED Requirements

### Requirement: Patrimônio, desempenho e comparação temporal
O desempenho SHALL separar fluxos externos, variação patrimonial e retorno, identificando a janela comparável e o método por ponto.

#### Scenario: Um aporte eleva o saldo sem valorização
- **WHEN** um aporte eleva o saldo sem valorização
- **THEN** o fluxo é identificado e o retorno do trecho não incorpora o aporte como ganho

#### Scenario: Falta o início de uma série ou há interrupção no benchmark
- **WHEN** falta o início de uma série ou há interrupção no benchmark
- **THEN** a comparação informa janela comum e lacunas sem preencher retorno ausente com zero

#### Scenario: Retificação retroativa
- **WHEN** uma cotação de competência passada é corrigida pela fonte
- **THEN** os pontos dependentes são recalculados e o resultado é equivalente ao processamento integral da mesma revisão
