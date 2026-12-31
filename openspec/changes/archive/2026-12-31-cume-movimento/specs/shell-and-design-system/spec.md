## MODIFIED Requirements

### Requirement: Escalas de espaço, traço e movimento
O tema MUST publicar escalas de espaço, traço, duração e curva. Widgets de funcionalidades MUST NOT escrever tamanho de fonte, raio, duração ou cor literal. Com a preferência de movimento reduzido ativa, no app ou no sistema, toda transição MUST ser imediata, inclusive as que vêm de componentes da plataforma.

#### Scenario: Literal novo em uma funcionalidade
- **WHEN** um widget de `lib/features` acrescenta `fontSize:`, `Radius.circular(`, `Duration(milliseconds:` ou `Color(0x` literal
- **THEN** a verificação de design falha

#### Scenario: Movimento reduzido
- **GIVEN** a preferência de movimento reduzido ativa
- **WHEN** qualquer transição do design system ocorre
- **THEN** a mudança é imediata

#### Scenario: Página empilhada com movimento reduzido
- **GIVEN** a preferência de movimento reduzido ativa só no app
- **WHEN** uma página é empilhada sobre outra
- **THEN** a página nova aparece sem transição

#### Scenario: Calendário, tooltip e botão com movimento reduzido
- **GIVEN** a preferência de movimento reduzido ativa só no app
- **WHEN** o calendário abre, um tooltip aparece ou um botão recebe o ponteiro
- **THEN** a mudança é imediata

### Requirement: Tabela em modo bancada
A partir de 1200 px, Meus ativos MUST oferecer o modo chamado "Tabela" na interface: linhas de 36 px, cabeçalho e totais sempre à vista, rolagem só na vertical e navegação por teclado. Atalhos de uma tecla MUST NOT agir com um campo de texto em foco. A busca global MUST encontrar o modo por "Tabela" e por "Bancada".

#### Scenario: Navegar pelo teclado
- **GIVEN** a tabela aberta com uma linha em foco
- **WHEN** a pessoa pressiona Enter
- **THEN** o Raio-X do ativo da linha abre

#### Scenario: Altura da linha
- **WHEN** a Tabela é exibida
- **THEN** cada linha tem 36 px, com pelo menos 8 px entre o realce e o conteúdo acima e abaixo

## ADDED Requirements

### Requirement: Resposta ao ponteiro e ao toque
Todo alvo clicável MUST trocar a cor de hover na duração `instant`. Ao pressionar, card e linha de lista MUST encolher para 0,985 na duração `fast`. Linha de tabela densa, botão e qualquer alvo que não seja card nem linha MUST NOT encolher.

#### Scenario: Hover numa linha
- **WHEN** o ponteiro entra numa linha clicável
- **THEN** a cor muda em `instant`

#### Scenario: Pressionar uma linha de lista
- **WHEN** a pessoa pressiona uma posição na lista de Meus ativos
- **THEN** a linha encolhe para 0,985

#### Scenario: Pressionar uma linha de tabela
- **WHEN** a pessoa pressiona uma linha da Tabela
- **THEN** a linha muda de cor e não encolhe

#### Scenario: Pressionar um botão pequeno
- **WHEN** a pessoa pressiona o número de uma página ou o ícone de ajuda
- **THEN** o alvo muda de cor e não encolhe

### Requirement: Camadas flutuantes com um só movimento
Menu, popover, tooltip e a lista de sugestões de um campo MUST abrir esmaecendo e crescendo de 0,96 na duração `base` e sair em `fast`. O calendário MUST abrir como diálogo do sistema.

#### Scenario: Tooltip
- **WHEN** um tooltip aparece
- **THEN** ele esmaece e cresce de 0,96 em `base`

#### Scenario: Calendário
- **WHEN** a pessoa abre o calendário de um campo de data
- **THEN** ele abre com o movimento do diálogo do sistema

### Requirement: Conteúdo de aba troca direto
Ao trocar de aba, o indicador MUST deslizar e o conteúdo MUST trocar sem transição, em toda tela e painel. A Travessia é a exceção registrada em `padroes.md`.

#### Scenario: Importar e exportar
- **WHEN** a pessoa troca entre as abas de Importar e Exportar
- **THEN** o conteúdo troca sem deslizar
- **AND** o que foi preenchido em cada aba continua lá

### Requirement: Gráfico entra uma vez
Um gráfico com entrada MUST se revelar uma única vez, na montagem. Trocar de período ou receber dado novo MUST NOT refazer a entrada. `graficos.md` MUST listar quais gráficos têm entrada e quais aparecem prontos.

#### Scenario: Trocar o prazo da projeção
- **GIVEN** a projeção da Independência já revelada
- **WHEN** a pessoa troca o prazo
- **THEN** o gráfico mostra o prazo novo sem refazer a entrada

#### Scenario: Trocar o ano no Focus
- **GIVEN** o histórico de um indicador do Focus já revelado
- **WHEN** a pessoa troca o ano
- **THEN** o gráfico mostra o ano novo sem refazer a entrada

#### Scenario: Treemap, cascata e desvio
- **WHEN** um desses gráficos é montado
- **THEN** ele se revela uma vez, em `deliberate`

### Requirement: Exceções de movimento registradas
Toda animação em laço fora de esqueleto e indicador de espera, e todo conteúdo de aba que entra com movimento, MUST estar registrado como exceção em `docs/design-system/padroes.md`, com a mudança que o aprovou.

#### Scenario: Laços da Travessia
- **WHEN** alguém lê a seção de movimento de `padroes.md`
- **THEN** encontra o halo da escada da renda e o ponto de hoje da Linha como exceções, com a referência à mudança da Travessia

### Requirement: Respiro do realce e das setas
O realce de hover, pressão, foco e seleção de um alvo MUST ficar a pelo menos 8 px do conteúdo interno, dos quatro lados. Dos lados, o realce cresce para fora sem deslocar o conteúdo. Na vertical, o alvo MUST ter altura para isso, e o realce MUST NOT cobrir o alvo vizinho. Uma seta MUST ficar a pelo menos 8 px do texto vizinho e 12 px da borda do realce. Uma linha MUST NOT mostrar duas setas.

#### Scenario: Hover numa linha de tabela
- **WHEN** o ponteiro entra numa linha clicável de uma tabela
- **THEN** o realce passa pelo menos 8 px além do texto de cada lado
- **AND** o texto continua alinhado ao título do card

#### Scenario: Respiro acima e abaixo
- **WHEN** o ponteiro entra num alvo baixo, como uma aba, um chip ou uma linha
- **THEN** o realce passa pelo menos 8 px acima e abaixo do texto
- **AND** o realce não cobre o alvo vizinho

#### Scenario: Seta do hover
- **WHEN** o ponteiro entra numa linha clicável sem seta própria
- **THEN** a seta aparece a pelo menos 8 px do valor e 12 px da borda do realce
- **AND** nenhuma coluna muda de lugar

#### Scenario: Linha com seta própria
- **WHEN** o ponteiro entra numa linha que já tem seta
- **THEN** só uma seta é exibida

#### Scenario: Indicador com ajuda
- **WHEN** o ponteiro entra no nome de um indicador com explicação
- **THEN** o realce passa pelo menos 8 px além do texto
