## ADDED Requirements

### Requirement: Vocabulário único de indicadores
Os textos de indicadores MUST vir de um catálogo central com nome comum, forma curta, termo técnico e explicação. O mesmo conceito MUST ter o mesmo nome em todas as telas. O termo técnico MUST continuar acessível na ajuda e na busca global.

#### Scenario: Mesmo conceito em duas telas
- **WHEN** a pessoa vê a diversificação na Visão geral e em Risco e metas
- **THEN** o nome, a leitura em palavras e a explicação são iguais

#### Scenario: Busca pelo termo técnico
- **WHEN** a pessoa busca por `HHI`, `Sharpe` ou `FIRE`
- **THEN** o resultado leva ao destino em que o indicador aparece com o nome comum

### Requirement: Ajuda no contexto
Cada indicador do catálogo que não seja autoexplicativo MUST oferecer ajuda ao lado do rótulo, com o que é, como ler e em que se baseia. A ajuda MUST funcionar por toque, mouse e teclado e MUST NOT sair da tela atual.

#### Scenario: Ajuda no celular
- **GIVEN** uma largura menor que `768px`
- **WHEN** a pessoa toca na ajuda de um indicador
- **THEN** uma folha inferior mostra a explicação e o termo técnico
- **AND** ao fechar, a rolagem e o foco voltam à posição anterior

#### Scenario: Ajuda por teclado
- **WHEN** o foco chega à ajuda e a pessoa pressiona Enter e depois Esc
- **THEN** a explicação abre, fecha e devolve o foco ao mesmo controle

### Requirement: Mensagens de falha compreensíveis
Toda falha exibida MUST dizer o que aconteceu e o que fazer. A interface MUST NOT exibir código HTTP, texto bruto do servidor ou nomes de infraestrutura, como Firestore, backend, token e allowlist.

#### Scenario: Erro inesperado do servidor
- **GIVEN** a API responde com falha e texto técnico
- **WHEN** a tela apresenta o erro
- **THEN** a pessoa vê uma mensagem do catálogo com a ação de recuperação
- **AND** o código permanece disponível somente para diagnóstico

#### Scenario: Conta sem acesso
- **WHEN** a conta Google não está autorizada
- **THEN** a tela informa que a conta não tem acesso, sem citar a lista do servidor

### Requirement: Estado único por superfície
Cada superfície MUST apresentar um só estado entre carregando, vazio, parcial, desatualizado, falha e pronto. Um estado sem dado MUST substituir os indicadores que dependem dele. Dado ausente MUST NOT aparecer como zero.

#### Scenario: Carteira vazia
- **GIVEN** uma leitura concluída sem posições
- **WHEN** a pessoa abre Proventos ou Risco e metas
- **THEN** a tela explica o vazio e oferece o próximo passo
- **AND** nenhum indicador aparece com zero

#### Scenario: Falha de leitura sem duplicidade
- **WHEN** a leitura da carteira falha
- **THEN** a mensagem aparece uma vez, na superfície afetada
- **AND** nenhum aviso flutuante cobre os controles da tela

### Requirement: Meses e números em português
Eixos, seletores e tabelas MUST exibir meses como `dez/2026`. Câmbio e percentuais exibidos MUST usar vírgula decimal.

#### Scenario: Gráfico mensal
- **WHEN** o gráfico de patrimônio mostra fevereiro de 2025
- **THEN** o eixo e o seletor exibem `fev/2025`, sem o formato `2025-02`

### Requirement: Uma ação, um nome
O registro de movimentações MUST usar `Registrar` em toda a interface e identificar o tipo quando ele for conhecido.

#### Scenario: Registro a partir de um ativo
- **WHEN** a pessoa escolhe registrar uma compra no Raio-X, em Explorar ou no Tesouro
- **THEN** o botão de origem, o título do formulário e a confirmação usam `Registrar compra`

### Requirement: Cor com significado estável
Cores positivas e negativas MUST indicar ganho e perda acompanhadas de sinal. Volatilidade, Sharpe e Beta MUST usar a cor de texto principal.

#### Scenario: Indicador comparado sem julgamento
- **WHEN** Sharpe ou Beta são exibidos na Visão geral e em Risco e metas
- **THEN** o valor usa a cor de texto principal

### Requirement: Abas legíveis em qualquer largura
Abas de conteúdo MUST permanecer em uma linha com texto a 100% e rolar horizontalmente quando não couberem. A partir de `768px`, MUST ficar alinhadas à esquerda.

#### Scenario: Três abas no celular
- **GIVEN** uma largura de `390px` e texto a 100%
- **WHEN** o Raio-X mostra três abas
- **THEN** elas ocupam uma única linha

### Requirement: Temas grafite sóbrio e claro neutro
O sistema MUST oferecer tema escuro grafite sóbrio (padrão) e tema claro neutro. O roxo MUST permanecer como marca: BrandMark, CTA, seleção, foco e série principal dos gráficos. Superfícies de conteúdo MUST NOT ser lavadas de violeta.

#### Scenario: Tema escuro sóbrio
- **WHEN** o tema escuro está ativo
- **THEN** canvas, surface, card e elevated usam grafite quase neutro
- **AND** o roxo aparece só como acento, CTA, seleção, foco ou série principal

#### Scenario: Tema claro neutro
- **WHEN** o tema claro está ativo
- **THEN** canvas, surface e card usam branco, separados por borda, e elevated usa cinza claro
- **AND** texto principal usa tinta escura e o CTA de conteúdo usa o roxo do tema claro

## MODIFIED Requirements

### Requirement: Navegação em 9 Seções e 3 Grupos
The system MUST organize the 11 investor destinations into 3 groups, with sentence-case labels and unchanged public routes:
- **Carteira**: Visão geral, Meus ativos, Proventos, Extrato, Risco e metas, Pendências.
- **Mercado e notícias**: Mercado, Notícias e economia, Explorar ativos.
- **Planejamento**: Independência financeira, Imposto de Renda.

Administration MUST appear only for authorized accounts.

#### Scenario: Adaptação de navegação por breakpoint
- GIVEN the user opens the app on a viewport width `< 768px` (Android/iOS mobile)
- WHEN the main shell renders
- THEN it MUST display a bottom navigation bar with 4 primary destinations (`Início`, `Ativos`, `Proventos`, `Mercado`) plus a `Mais` bottom sheet listing the remaining sections and quick actions
- AND the bottom navigation bar and the `Mais` bottom sheet MUST respect system navigation bar safe-area insets (including Android 3-button and gesture edge-to-edge bars) so no tab or quick action is obscured behind the OS footer
- AND all interactive targets MUST have a minimum touch area of `44x44dp`.

#### Scenario: Navegação em telas Tablet e Desktop Wide
- GIVEN the viewport width is between `768px` and `1199px`
- WHEN the shell renders
- THEN it MUST render a collapsible `NavigationRail`
- AND WHEN the viewport width is `>= 1200px`
- THEN it MUST render a persistent left sidebar grouped by the 3 semantic categories, expanding content fluidly to full available width on viewports `> 1440px`.

#### Scenario: Nome antigo na busca
- **WHEN** a pessoa busca por `Simulador FIRE` ou `Panorama de Mercado`
- **THEN** a busca encontra o destino com o nome atual e a rota existente

#### Scenario: Título no celular
- **GIVEN** uma largura menor que `768px` e texto a 100%
- **WHEN** a pessoa abre Notícias e economia
- **THEN** o cabeçalho usa o nome curto `Notícias` em uma linha
- **AND** a rota continua `/noticias`

### Requirement: Chrome grafite no tema claro
No tema claro, sidebar, header e bottom bar MUST usar chrome grafite com texto, muted, acento e borda próprios. Conteúdo, drawers, command bar e sheets MUST permanecer em papel. O CTA `Lançar` no chrome MUST usar o roxo de CTA do tema escuro para separar-se do grafite.

#### Scenario: Desktop claro com lombada e header grafite
- **GIVEN** viewport `>= 768px` e tema claro
- **WHEN** o shell renderiza
- **THEN** sidebar e header usam chrome grafite com texto claro
- **AND** a área de conteúdo permanece no branco do tema claro

#### Scenario: Mobile claro emoldurado
- **GIVEN** viewport `< 768px` e tema claro
- **WHEN** o shell renderiza
- **THEN** header e bottom bar usam chrome grafite
- **AND** o sheet `Mais` e os demais overlays de conteúdo permanecem em papel

### Requirement: Preferências de acessibilidade no menu do usuário
O menu `Conta, Nuvem & Preferências` MUST oferecer tamanho de texto (`100`, `115`, `130`, `150`, `200`), alto contraste, reduzir movimento e densidade (`confortavel`, `compacta`), além de tema e privacidade. A escala efetiva de texto MUST ser o máximo entre a escala do sistema e a escolha do menu. Reduzir movimento MUST valer se o menu ou o sistema pedirem. Alto contraste MUST modificar o tema ativo, sem criar um terceiro tema.

#### Scenario: Menu completo no desktop e no mobile
- **WHEN** o usuário abre `Conta, Nuvem & Preferências`
- **THEN** vê tema, privacidade, tamanho de texto, alto contraste, reduzir movimento e densidade
- **AND** no mobile o mesmo conjunto aparece a partir de `Mais` e `Conta e Nuvem`

#### Scenario: Alto contraste reforça o tema ativo
- **GIVEN** tema claro neutro
- **WHEN** o usuário liga alto contraste
- **THEN** muted, bordas e foco ficam mais fortes sobre o mesmo papel e o mesmo chrome grafite

#### Scenario: Densidade compacta preserva alvo de toque
- **GIVEN** densidade `compacta`
- **WHEN** listas e cards renderizam
- **THEN** padding e altura de linha diminuem
- **AND** alvos interativos permanecem com pelo menos `44x44dp`

### Requirement: Copy vigente e nomes semânticos únicos
A interface MUST usar a identidade grafite sóbrio e o tema claro neutro. Conta, command bar e login MUST NOT dizer `Modo Visitante`, `Obsidian Dark` ou `Editorial Light`. Cada controle MUST expor um único nome acessível, sem repetir o mesmo rótulo no leitor de tela.

#### Scenario: Conta autenticada sem modo visitante
- **GIVEN** uma sessão autenticada
- **WHEN** o usuário abre o menu da conta ou a command bar
- **THEN** o nome da conta é o da sessão
- **AND** os temas antigos não aparecem como opção ou legenda

#### Scenario: Busca do header com um nome só
- **WHEN** um leitor de tela foca a busca do header
- **THEN** o controle anuncia um único nome
- **AND** não repete `Buscar ativo ou seção` duas vezes

## REMOVED Requirements

### Requirement: Temas grafite sóbrio e papel quente
**Reason**: O tema claro publicado nos tokens e usado no app é branco.
**Migration**: Substituído por `Temas grafite sóbrio e claro neutro`. O visual do app não muda.
