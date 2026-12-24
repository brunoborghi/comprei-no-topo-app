## ADDED Requirements

### Requirement: Apuração por exercício e conciliação com informes
O relatório por exercício SHALL reconciliar operações, créditos, custos e informes por produto e instituição, mantendo incertezas fora de resultados conclusivos.

#### Scenario: O exercício possui duas instituições, operações no mesmo dia e posição encerrada antes de dezembro
- **WHEN** o exercício possui duas instituições, operações no mesmo dia e posição encerrada antes de dezembro
- **THEN** a memória explica cada parcela e conserva os documentos de origem e as regras vigentes sem inferir a partir da posição atual

#### Scenario: Faltam histórico, classificação ou regra homologada
- **WHEN** faltam histórico, classificação ou regra homologada
- **THEN** o item fica pendente com motivo e não contamina o imposto de outro regime nem indica valor pagável indevido

#### Scenario: Fechamento após venda posterior
- **WHEN** um título presente em 31 de dezembro é vendido no exercício seguinte
- **THEN** a posição histórica não desaparece do exercício anterior e sua base é reconciliada com o informe
