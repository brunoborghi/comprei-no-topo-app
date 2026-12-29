## ADDED Requirements

### Requirement: Evidências na leitura da carteira
A API SHALL atender o pedido de inclusão a partir da mesma revisão da carteira e do retorno selecionado. A informação é exclusivamente gerencial.

#### Scenario: Evidência disponível
- **WHEN** o investidor solicita a inclusão e a fonte está disponível
- **THEN** a API lê o livro uma vez e inclui evidências com managementOnly verdadeiro e a revisão do livro

#### Scenario: Fonte indisponível
- **WHEN** a fonte opcional falha
- **THEN** a carteira responde com incomeEvidenceUnavailable e o aplicativo não repete a leitura

#### Scenario: Compatibilidade
- **WHEN** o servidor anterior ignora a opção
- **THEN** o aplicativo pode consultar o recurso antigo uma vez e recusa evidência de outra revisão

#### Scenario: Concorrência
- **WHEN** duas consultas equivalentes coincidem na mesma geração e revisão
- **THEN** o app compartilha a operação em curso e descarta o resultado se a sessão mudar
