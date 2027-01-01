## MODIFIED Requirements

### Requirement: Pendências com estados completos
A tela de Pendências MUST mostrar a falha ocupando a área da página, com a ação de tentar de novo, e MUST informar a hora quando exibe dado antigo. O texto de cada pendência MUST usar a largura do cartão em que está.

#### Scenario: Falha na leitura
- **WHEN** a leitura da carteira falha e não há dado anterior
- **THEN** a falha ocupa a área do conteúdo, com "Tentar de novo"

#### Scenario: Dado antigo
- **WHEN** a tela mostra as pendências da última leitura válida
- **THEN** ela informa a data e a hora dessa leitura

#### Scenario: Janela de 2560
- **WHEN** a tela é exibida numa janela de 2560 px
- **THEN** o texto de cada pendência só quebra quando não cabe na largura do cartão
