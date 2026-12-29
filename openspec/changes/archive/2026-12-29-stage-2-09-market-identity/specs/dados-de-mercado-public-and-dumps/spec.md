## ADDED Requirements

### Requirement: Identidade dos instrumentos, origem e unidades
Todo valor consumido pelos novos contratos SHALL manter identidade, unidade, origem, natureza e referência temporal rastreáveis sem confundir ausência com zero.

#### Scenario: O mesmo emissor possui duas classes de ação e uma delas muda de ticker
- **WHEN** o mesmo emissor possui duas classes de ação e uma delas muda de ticker
- **THEN** os históricos seguem o instrumento correto e dados comuns do emissor podem ser compartilhados sem fundir posições

#### Scenario: Uma resposta contém zero observado, ausência, preço vencido e valor ilustrativo
- **WHEN** uma resposta contém zero observado, ausência, preço vencido e valor ilustrativo
- **THEN** as quatro situações continuam distinguíveis no JSON, no modelo Dart e nos consumidores

#### Scenario: Ambiguidade de identidade
- **WHEN** o mesmo símbolo está ativo em duas praças e a consulta omite a praça
- **THEN** o serviço pede desambiguação ou devolve candidatos sem juntar as séries das duas listagens
