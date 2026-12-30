# Spec Delta: explore-fire-and-tax

## ADDED Requirements

### Requirement: Buscador filtrado no servidor
O buscador de Explorar SHALL enviar filtros, ordenação e página à API e mostrar o que ela devolver. O app SHALL NOT baixar o perfil de cada ativo para filtrar.

#### Scenario: Filtro alterado
- **WHEN** o titular muda o ROE mínimo e para de digitar por 400 ms
- **THEN** um pedido é enviado com o filtro novo
- **AND** o pedido anterior ainda em andamento é cancelado

#### Scenario: Ordenação
- **WHEN** o titular ordena por DY
- **THEN** a ordem vem da API e vale para todas as páginas

#### Scenario: Filtro sem resultado
- **WHEN** a API devolve zero ativos para os filtros
- **THEN** a lista mostra o estado de filtro vazio, diferente do de carga

### Requirement: Colunas de FII com dado de fonte
A lista de FIIs de Explorar SHALL mostrar preço, P/VP, DY, último rendimento e liquidez. Vacância e cap rate SHALL NOT aparecer como colunas vazias.

#### Scenario: Lista de FIIs
- **WHEN** a lista de FIIs carrega
- **THEN** nenhuma coluna aparece inteira com "—"
