## ADDED Requirements

### Requirement: Busca global com destinos distintos
A busca SHALL diferenciar posição pessoal, ativo de mercado e ação contextual.

#### Scenario: Atalho por plataforma
- **WHEN** a busca abre por toque, Ctrl+K no Windows ou Command+K no macOS
- **THEN** a legenda corresponde à plataforma, os destinos são explícitos e Escape devolve o foco à origem

#### Scenario: Sigla e autorização
- **WHEN** a pessoa busca IR ou o nome de uma seção
- **THEN** uma seção autorizada com nome ou sigla exatos precede correspondências parciais e Administração só aparece para administradores autenticados sem bloqueio

#### Scenario: Entrada direta e contextual
- **WHEN** a pessoa abre /noticias?tab=calendario ou busca calendario sem acento
- **THEN** o link abre a agenda e o comando permite voltar à origem sem descartar filtros

### Requirement: Descoberta de preferências e retorno
O shell SHALL preservar a tarefa de origem e oferecer acesso a tema, conta e preferências.

#### Scenario: Mais com texto ampliado
- **WHEN** a pessoa abre Mais a 200% em perfil comum ou administrativo
- **THEN** as opções permitidas continuam alcançáveis, o fechamento é visível e o retorno restaura a posição

#### Scenario: Calendário pelo feed
- **WHEN** a pessoa abre um evento sem data e retorna
- **THEN** o calendário é descoberto sem rolagem lateral obrigatória, a ausência é indicada e o item de origem continua visível

#### Scenario: Persistência de preferências
- **WHEN** a pessoa autenticada muda o tema em Mais, Conta ou pela busca e depois ajusta o texto
- **THEN** a próxima sincronização conserva o tema escolhido e a nova escala
