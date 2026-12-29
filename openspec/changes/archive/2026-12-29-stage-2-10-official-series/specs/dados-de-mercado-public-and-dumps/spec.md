## ADDED Requirements

### Requirement: Séries oficiais, calendários e sincronização incremental
Cada execução da coleta SHALL publicar apenas partições verificadas e informar cobertura, revisão e lacunas por fonte sem depender de amostra silenciosa de usuários.

#### Scenario: O mesmo período é carregado duas vezes e uma observação foi retificada
- **WHEN** o mesmo período é carregado duas vezes e uma observação foi retificada
- **THEN** uma nova revisão substitui somente os pontos alterados, preserva histórico da origem e não duplica eventos

#### Scenario: O arquivo está incompleto ou o provedor indisponível
- **WHEN** o arquivo está incompleto ou o provedor indisponível
- **THEN** a última versão íntegra permanece datada e a sincronização informa intervalos pendentes sem publicar sucesso integral

#### Scenario: Comparação pública reproduzível
- **WHEN** uma série SGS aparece em unidade diária em uma consulta e anual em outra
- **THEN** a comparação registra as bases, aplica apenas transformação documentada e guarda divergências sem alterar a fonte para forçar igualdade
