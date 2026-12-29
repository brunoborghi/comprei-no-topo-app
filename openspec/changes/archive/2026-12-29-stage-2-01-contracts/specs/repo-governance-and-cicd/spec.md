## ADDED Requirements

### Requirement: Contratos e mapa das leituras
O inventário e o verificador SHALL distinguir contrato publicado, caminho físico, alias e observação de runtime, com testes de compatibilidade reproduzíveis.

#### Scenario: Uma rota versionada existe e seu alias atende o cliente anterior
- **WHEN** uma rota versionada existe e seu alias atende o cliente anterior
- **THEN** ambas são testadas e a divergência conhecida tem responsável e plano de saída

#### Scenario: Uma coleção lógica aponta para caminho físico diferente ou um campo muda de unidade
- **WHEN** uma coleção lógica aponta para caminho físico diferente ou um campo muda de unidade
- **THEN** o verificador sinaliza a diferença sem criar coleção ou aceitar conversão implícita

#### Scenario: Compatibilidade das rotas de carteira
- **WHEN** a API inclui POST reconcile e PUT valuation mas a cópia do app os omite
- **THEN** o inventário registra ambos com caminho, autenticação, versão e cliente, sem criar caminhos duplicados
