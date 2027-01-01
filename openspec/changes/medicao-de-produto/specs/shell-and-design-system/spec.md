# Delta: shell-and-design-system

## ADDED Requirements

### Requirement: Chave de medição em Minha conta
Minha conta, na aba Preferências, MUST trazer a chave "Ajudar a melhorar o app", com um texto de apoio que diz o que é enviado ao Google (uso, ativos e relatórios de erro) e o que nunca é. A chave MUST usar o controle de chave do design system, ter nome acessível e refletir o valor gravado na conta. O texto MUST ser o mesmo no tom seco e no descontraído.

#### Scenario: Estado inicial
- **GIVEN** uma conta sem a preferência gravada
- **WHEN** a pessoa abre Minha conta, Preferências
- **THEN** a chave aparece ligada

#### Scenario: Leitor de tela
- **WHEN** o leitor de tela alcança a chave
- **THEN** anuncia o rótulo, o estado e o texto de apoio

#### Scenario: Tom descontraído
- **GIVEN** o tom descontraído ligado
- **WHEN** a chave é exibida
- **THEN** o rótulo e o texto de apoio são os mesmos do tom seco
