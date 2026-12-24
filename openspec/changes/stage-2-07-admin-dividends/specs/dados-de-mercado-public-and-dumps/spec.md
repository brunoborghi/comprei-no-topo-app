## ADDED Requirements

### Requirement: Diagnóstico parcial e confirmação administrativa versionada
A manutenção compartilhada SHALL limitar o tempo de diagnóstico e só aplicar a versão revisada por administrador autorizado, com janela e revisão válidas.

#### Scenario: Uma fonte demora e as demais respondem
- **WHEN** uma fonte demora e as demais respondem
- **THEN** o diagnóstico devolve resultados úteis dentro do orçamento e identifica a fonte que não concluiu sem afirmar ausência

#### Scenario: O cache muda depois da prévia ou a mesma confirmação é repetida
- **WHEN** o cache muda depois da prévia ou a mesma confirmação é repetida
- **THEN** uma versão obsoleta não escreve e uma repetição válida não duplica efeitos

#### Scenario: Janela parcial e nova revisão
- **WHEN** uma fonte possui 251 eventos e o cache contém apenas os primeiros 250
- **THEN** o diagnóstico mostra o corte e a confirmação não elimina o evento fora da cobertura
