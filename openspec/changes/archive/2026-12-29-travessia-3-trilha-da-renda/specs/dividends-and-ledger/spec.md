## ADDED Requirements

### Requirement: Próximo degrau da renda em Proventos
A página de Proventos MUST mostrar o próximo degrau da trilha da renda, com o rótulo e o progresso em percentual, quando houver um. O cartão MUST levar à aba Renda da Travessia e MUST NOT aparecer quando não há próximo degrau. Quando a leitura dos degraus próprios falha e não há leitura anterior confirmada na sessão, o cartão MUST NOT aparecer: o próximo degrau da meta poderia pular um degrau próprio menor. Nesse caso a página MUST NOT mostrar aviso nem reservar espaço no lugar do cartão.

#### Scenario: Degrau em andamento
- **GIVEN** o próximo degrau "Mercado" em 25%
- **WHEN** a página de Proventos é exibida
- **THEN** o cartão mostra "Mercado" e 25%

#### Scenario: Todos os degraus cobertos
- **WHEN** todos os degraus estão cobertos
- **THEN** o cartão não aparece

#### Scenario: Falha na leitura dos degraus próprios
- **GIVEN** uma meta com degrau em andamento
- **WHEN** a leitura dos degraus próprios falha, sem leitura anterior na sessão
- **THEN** o cartão não aparece
- **AND** a página não mostra aviso nem espaço vazio no lugar dele

#### Scenario: Conta sem degraus próprios
- **GIVEN** uma meta com degrau em andamento e nenhum degrau próprio gravado
- **WHEN** a leitura dos degraus próprios termina com sucesso
- **THEN** o cartão mostra o próximo degrau da meta
