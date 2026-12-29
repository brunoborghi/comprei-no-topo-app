# Spec Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Exibição simultânea de Variação e Rentabilidade (TWR) na Carteira e no Raio-X
`Meus ativos` e o Raio-X MUST exibir o resultado sobre o custo e a rentabilidade como números distintos, a partir dos campos calculados pela API, sem recalcular TWR no cliente. A origem da rentabilidade de cada ativo MUST seguir `Origem da rentabilidade por ativo`, e a de cada classe, `Rentabilidade da classe pelo resumo gerencial`.

#### Scenario: Cabeçalho de classe e linhas de ativo
- **WHEN** o usuário visualiza a lista agrupada por classe em `Meus ativos`
- **THEN** o cabeçalho do grupo e cada linha mostram o saldo, o resultado sobre o custo e a rentabilidade, claramente diferenciados

#### Scenario: Métricas no Raio-X do ativo
- **WHEN** o usuário abre o Raio-X de qualquer ativo
- **THEN** o painel mostra o resultado sobre o custo e a rentabilidade acumulada recebidos da API
