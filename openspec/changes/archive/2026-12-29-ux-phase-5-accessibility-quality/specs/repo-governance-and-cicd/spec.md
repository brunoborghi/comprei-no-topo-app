## ADDED Requirements

### Requirement: Evidência de qualidade das jornadas
A homologação SHALL distinguir aprovação, falha e cenário não executado por versão.

#### Scenario: Regressão crítica
- **WHEN** há gravação involuntária, sucesso falso ou exposição de dado mascarado
- **THEN** a expansão é interrompida e a correção é retestada com evidência anonimizada

#### Scenario: Medição autorizada
- **WHEN** a equipe compara dois ciclos semanais antes e depois por plataforma e versão
- **THEN** ativação, recuperação, abandono e mediana do tempo de registro têm denominadores documentados, sem valores, ticker, arquivo, identificadores pessoais ou texto livre
