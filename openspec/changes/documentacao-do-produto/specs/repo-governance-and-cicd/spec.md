## ADDED Requirements

### Requirement: Documentação organizada por leitor
O repositório MUST manter em `docs/` uma porta de entrada (`index.md`) com um caminho para cada leitor: sócio ou investidor (`produto/`), quem usa o app (`ajuda/`), quem desenvolve (`comecar/`, `guias/`, `referencia/`, `arquitetura/`) e decisões (`decisoes/`). A documentação MUST apontar para `openspec/specs/` e `openspec/contracts/` em vez de copiar requisito, campo, rota ou token.

#### Scenario: Leitor sem conhecimento do código
- **GIVEN** uma página de `docs/produto/` ou `docs/ajuda/`
- **WHEN** o verificador de links é executado
- **THEN** a página não cita nenhum caminho de `lib/`

#### Scenario: README curto
- **GIVEN** o `README.md` do repositório
- **WHEN** ele é aberto
- **THEN** traz o que é o produto, como rodar, como validar e os links para a documentação de cada leitor, sem roteiro de configuração de infraestrutura

### Requirement: Links conferidos na CI
A CI de Pull Request MUST falhar quando um link relativo ou uma âncora em `docs/`, `README.md`, `AGENTS.md` ou `.agents/` apontar para arquivo ou seção que não existe.

#### Scenario: Arquivo movido sem corrigir quem cita
- **GIVEN** um Pull Request que move uma página de `docs/` e não corrige um link para ela
- **WHEN** a CI é executada
- **THEN** o verificador de links falha e nomeia o arquivo e o link

#### Scenario: Link externo
- **GIVEN** uma página com link para outro site
- **WHEN** a CI é executada
- **THEN** o link externo não é conferido

### Requirement: Site de documentação publicado
O repositório do app MUST publicar um site com busca que reúne a documentação do app e da API, gerado em modo estrito a cada alteração de `docs/` na `main` e uma vez por dia. O site MUST NOT incluir `docs/historico/` na navegação nem na busca.

#### Scenario: Alteração de documentação na main
- **GIVEN** um merge em `main` que altera `docs/`
- **WHEN** o workflow do site termina
- **THEN** o site publicado traz a alteração

#### Scenario: Link interno quebrado
- **GIVEN** uma página com link interno para página que não existe
- **WHEN** o site é gerado
- **THEN** a geração falha e nada é publicado

### Requirement: Decisão registrada
Toda decisão de arquitetura tomada a partir desta mudança MUST ter um registro em `docs/decisoes/`, com contexto, opções consideradas, decisão e consequências.

#### Scenario: Mudança com decisão de arquitetura
- **GIVEN** uma mudança OpenSpec cujo `design.md` escolhe entre opções de arquitetura
- **WHEN** a mudança é arquivada
- **THEN** existe um registro em `docs/decisoes/` com a decisão e o link da mudança
