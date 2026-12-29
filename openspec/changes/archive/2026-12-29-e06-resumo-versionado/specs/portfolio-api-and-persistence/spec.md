## ADDED Requirements

### Requirement: Resumo e posições da revisão
O servidor SHALL autorizar a sessão antes de ler dados do titular e preservar os contratos integrais.

#### Scenario: Resumo vigente
- **WHEN** o livro contém revisão, resumo e histórico consistentes
- **THEN** a resposta contém contagens, revisão e valores em reais sem carregar as posições ou lançamentos

#### Scenario: Mudança entre páginas
- **WHEN** a revisão solicitada diverge da revisão vigente
- **THEN** a leitura de posições falha com 409 e nenhuma página de outra revisão é incorporada

#### Scenario: Abertura real
- **WHEN** o Flutter solicita a leitura projetada
- **THEN** a abertura mantém o corpo integral e só reaproveita lançamentos da mesma revisão e titular, sob uma visão consistente

#### Scenario: Projeção indisponível
- **WHEN** a carteira é legada ou a projeção não pode ser usada
- **THEN** a abertura aplica a validação integral e não transforma dados pendentes em saldo zero
