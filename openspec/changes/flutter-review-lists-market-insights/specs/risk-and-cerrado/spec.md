# Spec Delta: risk-and-cerrado

## ADDED Requirements

### Requirement: Cards de KPI na largura útil
Os cards de Sharpe, volatilidade, beta, concentração e diversificação em `Risco e Metas` MUST ocupar a largura útil do conteúdo. Em viewport médio a grade MUST usar mais de uma coluna quando os cards couberem, sem deixar uma faixa vazia à direita.

#### Scenario: Viewport médio com cinco cards
- **GIVEN** `Risco e Metas` aberto em uma largura entre tablet e desktop largo
- **WHEN** os cards de KPI renderizam
- **THEN** eles se distribuem na largura disponível
- **AND** a grade não cai para uma única coluna enquanto dois cards cabem lado a lado
