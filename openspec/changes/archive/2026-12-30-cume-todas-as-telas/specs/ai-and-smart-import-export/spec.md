## ADDED Requirements

### Requirement: Texto da IA com limite de leitura
A análise do ativo e o resumo do dia MUST limitar a linha do texto à largura de leitura do tema, em qualquer largura de área.

#### Scenario: Resumo do dia em 2560
- **WHEN** o resumo do dia é exibido numa área de 2244 px
- **THEN** a linha do texto não passa de 680 px

### Requirement: Falha ao atualizar mantém a análise anterior
Quando a atualização de uma análise falha, a análise anterior MUST continuar visível, com o aviso da falha e a ação de tentar de novo.

#### Scenario: Atualização falha
- **WHEN** a pessoa pede para atualizar a análise do ativo e a consulta falha
- **THEN** a análise anterior continua na tela, marcada como dado antigo
- **AND** o aviso da falha oferece "Tentar de novo"
