## ADDED Requirements

### Requirement: Reconciliação integrada, custo e liberação
A liberação SHALL exigir evidência de reconciliação, isolamento, custo e reversão por domínio e manter explícitos os impedimentos externos.

#### Scenario: A versão candidata diverge do oráculo, vaza dado privado ou requer despesa nova
- **WHEN** a versão candidata diverge do oráculo, vaza dado privado ou requer despesa nova
- **THEN** o domínio afetado não é liberado e há versão anterior ou modo seguro para recuperação

#### Scenario: Uma dependência externa ou validação fiscal não está disponível
- **WHEN** uma dependência externa ou validação fiscal não está disponível
- **THEN** o relatório distingue impedido, executado e aprovado por plataforma e produto, sem fechar o item por suposição

#### Scenario: Retorno ao contrato anterior
- **WHEN** uma geração de projeção falha após registrar uma tentativa confirmada
- **THEN** a reversão preserva a operação, mantém o acesso ao recibo e impede confirmação duplicada
