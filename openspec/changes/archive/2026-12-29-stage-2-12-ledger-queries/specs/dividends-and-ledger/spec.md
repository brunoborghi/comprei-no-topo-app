## ADDED Requirements

### Requirement: Extrato paginado e totais auditáveis
A consulta SHALL separar página, agregado e cobertura real e conservar a mesma revisão e filtros em toda a navegação.

#### Scenario: A consulta corresponde a 501 entradas e a primeira página mostra apenas parte
- **WHEN** a consulta corresponde a 501 entradas e a primeira página mostra apenas parte
- **THEN** a soma de todas as páginas bate com o agregado e a exportação da mesma revisão sem arredondamento por página

#### Scenario: O cursor é aplicado a filtro, proprietário ou revisão diferente
- **WHEN** o cursor é aplicado a filtro, proprietário ou revisão diferente
- **THEN** o cliente recebe motivo de reinício, descarta respostas antigas e não mistura páginas

#### Scenario: Corte do extrato
- **WHEN** uma única operação relevante ao filtro está além dos 500 registros recentes
- **THEN** a busca integral e a exportação a incluem e não interpretam ausência na primeira página como carteira vazia
