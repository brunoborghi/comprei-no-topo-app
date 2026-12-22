# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Score Fundamentalista honesto na faixa de KPI
O 4º KPI da Visão Geral MUST se chamar `Score Fundamentalista`. O valor MUST sair só de fundamentos disponíveis. Sem dado suficiente, o KPI MUST mostrar `—`. A UI MUST NOT rotular esse KPI como `Score Cerrado` nem completar o score com nota inicial fixa ou renda fixa constante.

#### Scenario: Home sem score inventado
- **GIVEN** a Visão Geral aberta
- **WHEN** a faixa de 4 KPIs renderiza
- **THEN** o quarto card mostra o rótulo `Score Fundamentalista`
- **AND** o rótulo `Score Cerrado` não aparece nesse card

### Requirement: Saúde da carteira com o mesmo cálculo de Risco
Volatilidade, Sharpe e beta da Visão Geral MUST ser os mesmos valores de `Risco e Metas`. A home MUST NOT estimar essas métricas por constante de classe.

#### Scenario: Saúde igual nas duas telas
- **GIVEN** a mesma carteira sem mudança de posição
- **WHEN** o usuário compara a saúde da Visão Geral com `Risco e Metas`
- **THEN** volatilidade, Sharpe e beta coincidem

### Requirement: Empty state da carteira com ação
Se a Visão Geral não tiver posição, a tela MUST oferecer importar, lançar ou explorar. Depois do skeleton, a UI MUST NOT permanecer em `Carregando carteira...` como estado final.

#### Scenario: Primeiro acesso sem posição
- **GIVEN** uma conta autenticada sem ativos
- **WHEN** a Visão Geral termina a carga
- **THEN** o empty state oferece o próximo passo
- **AND** não fica preso na mensagem de carregamento

### Requirement: Pulso e alocação em pt_BR
Percentuais da alocação e do progresso FIRE na Visão Geral MUST usar vírgula decimal. A classe de produtos customizados MUST aparecer como `Outros Ativos`. Manchete do pulso MUST usar título em português quando a fonte ou o payload trouxer esse título. A UI MUST NOT inventar tradução.

#### Scenario: Alocação com vírgula e nome vigente
- **GIVEN** a Visão Geral com alocação e progresso FIRE
- **WHEN** os percentuais e o nome da classe customizada renderizam
- **THEN** o percentual usa vírgula, como `35,5%`
- **AND** a classe aparece como `Outros Ativos`
