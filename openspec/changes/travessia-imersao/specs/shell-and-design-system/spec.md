# Delta: shell-and-design-system

## ADDED Requirements

### Requirement: Realce que acompanha o ponteiro
O realce de passar o ponteiro ou de pressionar MUST sair quando o ponteiro deixa o alvo, também quando a troca de aba muda a árvore da página. Com o ponteiro fora, as abas de página MUST ter a mesma aparência em todas as telas.

#### Scenario: Trocar de aba em Proventos
- **GIVEN** o ponteiro sobre uma aba de Proventos
- **WHEN** a pessoa troca de aba e tira o ponteiro
- **THEN** nenhuma aba fica com fundo

## MODIFIED Requirements

### Requirement: Temas grafite sóbrio e claro neutro
O sistema MUST oferecer tema escuro grafite sóbrio (padrão) e tema claro neutro. O roxo MUST permanecer como marca: BrandMark, ação principal, seleção, foco e série principal dos gráficos. Superfícies de conteúdo MUST NOT ser lavadas de violeta, exceto na página Travessia e no cabeçalho do app sobre ela. Cada tema MUST publicar três níveis de texto e quatro forças de borda.

#### Scenario: Tema escuro sóbrio
- **WHEN** o tema escuro está ativo
- **THEN** canvas, surface, card, elevated e a superfície de camada usam grafite quase neutro, do mais escuro ao mais claro
- **AND** a moldura é mais escura que o canvas
- **AND** fora da Travessia, o roxo aparece só como acento, ação, seleção, foco ou série principal

#### Scenario: Tema claro neutro
- **WHEN** o tema claro está ativo
- **THEN** o card é branco sobre um canvas levemente tingido, e elevated usa cinza claro
- **AND** texto principal usa tinta escura e a ação de conteúdo usa o roxo do tema claro

#### Scenario: Contraste do texto
- **WHEN** qualquer nível de texto é exibido sobre canvas, card ou superfície de camada
- **THEN** o contraste é de pelo menos `4.5:1`
