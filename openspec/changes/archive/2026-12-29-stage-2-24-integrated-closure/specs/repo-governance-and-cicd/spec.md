## ADDED Requirements

### Requirement: Rastreabilidade da homologação integrada por versão
A homologação SHALL preservar os identificadores dos checklists da etapa 2, das fases de UX e dos riscos registrados após os ensaios, com decisão separada por domínio e plataforma.

#### Scenario: Uma evidência cobre múltiplas tarefas
- **WHEN** um ensaio satisfaz mais de uma pendência
- **THEN** o relatório referencia todas as origens atendidas e conserva abertas as verificações restantes

#### Scenario: Ausência de dependência externa
- **WHEN** faltam ambiente autenticado, dispositivo, fonte, documento ou revisão independente
- **THEN** o escopo permanece impedido com motivo e condição de retomada, sem herdar aprovação de outro ambiente

### Requirement: Medição comparável e proteção contra promoção insegura
A candidata SHALL ter integridade, custo, desempenho e reversão avaliados com as mesmas massas e critérios predefinidos.

#### Scenario: Comparação de recuperação e consumo
- **WHEN** uma nova implementação é comparada com a recuperação segmentada da 23
- **THEN** a evidência separa tempo por fase, indisponibilidade, alocações, pico de memória e operações de armazenamento, discriminando medição e estimativa

#### Scenario: Divergência ou falha de reversão
- **WHEN** existe divergência fora da tolerância, exposição privada, nova despesa sem aprovação ou recuperação não demonstrada
- **THEN** a promoção fica bloqueada e o modo seguro mantém os recibos e as transferências admitidas

### Requirement: Independência dos aceites financeiro, fiscal e visual
Cada frente SHALL comprovar suas próprias condições antes da publicação.

#### Scenario: Rentabilidade e apuração fiscal com dados incompletos
- **WHEN** a cobertura por ativo e competência é parcial ou faltam documentos fiscais
- **THEN** a ausência permanece explícita, as estimativas gerenciais ficam fora do IRPF e o resultado técnico não encerra o aceite financeiro ou fiscal

#### Scenario: Evidência de widget ou navegador
- **WHEN** só existem testes locais ou em navegador
- **THEN** a homologação autenticada e a de aparelho nativo permanecem separadas, com perfis, temas e variantes ainda não exercitados identificados
