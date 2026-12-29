# Delta: repo-governance-and-cicd

## ADDED Requirements

### Requirement: Liberação de fonte de mercado por função
Uma fonte de mercado nova SHALL começar sem efeito no resultado publicado e SHALL ser promovida por função, com metas medidas e aprovação registrada.

#### Scenario: Deploy sem promoção
- **GIVEN** uma versão com fonte nova e configuração padrão
- **WHEN** ela entra em produção
- **THEN** cotações, retornos e proventos são os da versão anterior

#### Scenario: Meta não atingida
- **GIVEN** cobertura de 96% num mercado
- **WHEN** termina o período de comparação
- **THEN** a função daquele mercado continua em comparação

#### Scenario: Mudança de retorno
- **GIVEN** fechamentos novos que alteram o retorno de uma janela
- **WHEN** a promoção é pedida
- **THEN** ela só ocorre com a causa da diferença e a aprovação da janela registradas

### Requirement: Reversão de fonte ensaiada
Cada função SHALL ter a volta ao leitor anterior ensaiada antes da promoção, sem restaurar o banco à mão nem alterar o livro de operações.

#### Scenario: Volta ao leitor anterior
- **GIVEN** uma função promovida
- **WHEN** o modo volta ao anterior e a carteira é reconciliada
- **THEN** os pontos mensais coincidem com os guardados antes da promoção
