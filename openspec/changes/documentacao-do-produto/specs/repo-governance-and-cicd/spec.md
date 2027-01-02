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

### Requirement: Documentação do Design System por componente
O repositório MUST manter em `docs/design-system/` uma página para cada componente público com história no catálogo e para cada gráfico, além dos fundamentos, padrões, conteúdo e acessibilidade. A referência de tokens MUST ser gerada de `openspec/contracts/design-tokens.json`. A CI de Pull Request MUST falhar quando um componente não tiver página, quando uma página citar um componente que não existe ou quando a referência de tokens divergir do contrato.

#### Scenario: Componente novo sem página
- **GIVEN** um Pull Request que acrescenta um componente público com história no catálogo
- **WHEN** a CI é executada sem a página dele em `docs/design-system/`
- **THEN** o verificador falha e nomeia o componente

#### Scenario: Componente renomeado
- **GIVEN** uma página que cita um componente que deixou de existir em `lib/`
- **WHEN** a CI é executada
- **THEN** o verificador falha e nomeia a página e o componente

#### Scenario: Token alterado no tema
- **GIVEN** um Pull Request que muda um valor do tema e publica o contrato
- **WHEN** a CI é executada sem regenerar a referência de tokens
- **THEN** o verificador falha

### Requirement: Catálogo e imagens publicados com o site
O workflow do site MUST publicar o catálogo de componentes e as imagens da documentação, desenhadas com as fontes do produto a partir das histórias do catálogo. O catálogo publicado MUST NOT exigir conta nem chamar a API, o Firebase ou a medição. Nenhuma imagem da documentação MUST ser versionada.

#### Scenario: Página de componente no site
- **GIVEN** a página de um componente no site publicado
- **WHEN** a pessoa a abre
- **THEN** vê a imagem do componente nos dois temas, com texto legível, e o link que abre a história no catálogo

#### Scenario: Catálogo sem conta
- **GIVEN** uma pessoa sem conta no produto
- **WHEN** ela abre o catálogo publicado
- **THEN** as histórias aparecem com dados de exemplo e nenhuma requisição vai à API, ao Firebase ou ao Google Analytics
