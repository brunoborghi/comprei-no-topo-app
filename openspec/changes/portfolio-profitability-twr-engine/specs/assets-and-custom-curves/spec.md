# Spec Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Exibição simultânea de Variação e Rentabilidade (TWR) na Carteira e no Raio-X
A tela `Meus Ativos` e o `SecurityRaioXPane` no Flutter MUST exibir tanto **Variação (`Var.`)** quanto **Rentabilidade (`Rent.`)** diretamente a partir dos campos calculados pelo BFF (`variationPct` e `profitabilityPct`), sem recomputar TWR no cliente.

#### Scenario: Cabeçalho de grupo de classe e linhas de ativo em Meus Ativos
- **WHEN** o usuário visualiza a lista agrupada por classe (ex.: `Renda Fixa`) em `Meus Ativos`
- **THEN** o cabeçalho do grupo exibe o saldo total da classe junto com **Variação** e **Rentabilidade** (vindos de `classSummaries`), e cada linha de ativo exibe o saldo com `Var.` e `Rent.` claramente diferenciados

#### Scenario: Métricas de Variação e Rentabilidade no Raio-X do ativo
- **WHEN** o usuário abre o Raio-X de qualquer ativo (Renda Fixa, Previdência, Tesouro, Renda Variável ou Cripto)
- **THEN** o painel exibe explicitamente a **Variação** sobre o capital alocado e a **Rentabilidade acumulada (TWR)** retornada pelo BFF
