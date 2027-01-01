# Spec Delta: shell-and-design-system

## ADDED Requirements

### Requirement: Modo Organizar
Toda tela do investidor MUST oferecer o modo Organizar, aberto por um botão no cabeçalho da página a partir de `768px`, por um comando na barra de comandos e, em aparelho de toque, por toque longo no título de um bloco. Fora do modo, nenhum bloco MUST mudar de lugar por gesto. As mudanças MUST ficar em rascunho até "Concluir". O modo MUST oferecer "Desfazer", "Restaurar padrão" e "Cancelar". A Administração MUST NOT oferecer o modo.

#### Scenario: Botão discreto
- **WHEN** uma tela é exibida fora do modo Organizar, a partir de `768px`
- **THEN** o botão "Organizar" é um ícone sem rótulo e sem moldura, na linha do título
- **AND** o título da página continua sendo o elemento de maior destaque do cabeçalho
- **AND** o botão tem nome acessível e alvo de pelo menos 44×44

#### Scenario: Celular sem botão
- **WHEN** uma tela é exibida fora do modo Organizar, abaixo de `768px`
- **THEN** o cabeçalho não mostra o botão "Organizar" e fica igual ao de antes do modo
- **AND** a pessoa entra no modo segurando o título de um bloco ou por "Organizar esta tela" na busca

#### Scenario: Entrar e concluir
- **GIVEN** a Visão geral aberta
- **WHEN** a pessoa escolhe "Organizar", move um bloco e escolhe "Concluir"
- **THEN** a tela sai do modo com o bloco no lugar novo
- **AND** o lugar novo continua ao reabrir o app

#### Scenario: Cancelar
- **GIVEN** o modo Organizar com três mudanças feitas
- **WHEN** a pessoa escolhe "Cancelar"
- **THEN** a tela volta ao arranjo de antes de entrar no modo
- **AND** nada é gravado

#### Scenario: Rolar não move
- **GIVEN** uma tela fora do modo Organizar, num celular
- **WHEN** a pessoa arrasta o dedo sobre um bloco
- **THEN** a tela rola e nenhum bloco muda de lugar

#### Scenario: Sair com rascunho
- **GIVEN** o modo Organizar com mudanças não concluídas
- **WHEN** a pessoa navega para outra tela
- **THEN** o app pede confirmação antes de descartar

#### Scenario: Voltar do navegador com rascunho
- **GIVEN** o modo Organizar com mudanças não concluídas
- **WHEN** a pessoa usa o voltar do navegador ou um link da página
- **THEN** o app pede confirmação antes de sair
- **AND** se ela continuar organizando, a tela e o endereço ficam os mesmos

#### Scenario: Sair da conta com rascunho
- **GIVEN** o modo Organizar com mudanças não concluídas
- **WHEN** a pessoa escolhe "Sair da conta Google"
- **THEN** o app pede confirmação antes de encerrar a sessão

#### Scenario: Restaurar padrão
- **GIVEN** uma tela com arranjo próprio
- **WHEN** a pessoa escolhe "Restaurar padrão" e "Concluir"
- **THEN** a tela volta à ordem, às larguras e aos blocos do padrão

### Requirement: Dica única do modo Organizar
O app MUST apresentar o modo Organizar uma única vez por aparelho, sem modal e sem tirar o foco. A partir de `768px` a dica MUST apontar o botão "Organizar". Abaixo de `768px`, em aparelho de toque, ela MUST ser uma linha de texto junto do primeiro bloco. Quem já organizou uma tela MUST NOT ver a dica.

#### Scenario: Primeira vez na tela larga
- **GIVEN** uma conta sem nada organizado, num aparelho que não mostrou a dica
- **WHEN** uma tela organizável é aberta a partir de `768px`
- **THEN** um balão no botão "Organizar" explica o que ele faz
- **AND** depois de fechado, o balão não volta

#### Scenario: Primeira vez no celular
- **GIVEN** a mesma conta num celular
- **WHEN** uma tela organizável é aberta
- **THEN** a linha "Segure o título para organizar" aparece acima do primeiro bloco
- **AND** ela não aparece na tela seguinte

### Requirement: Padrão preservado
Uma tela sem arranjo gravado MUST ser exibida com a mesma ordem, as mesmas larguras e os mesmos blocos de antes desta mudança, em todas as larguras de janela, nos dois temas e em todas as escalas de texto.

#### Scenario: Quem nunca organizou
- **GIVEN** uma conta sem arranjo gravado
- **WHEN** qualquer tela é aberta
- **THEN** o conteúdo é o do padrão da tela e da visão ativa

### Requirement: Mover, ocultar e mudar a largura de blocos
No modo Organizar, a pessoa MUST poder mover um bloco, ocultá-lo e escolher a largura dele entre as que o bloco permite: terço, meia, dois terços e inteira, numa grade de 12 colunas. Mover um bloco MUST NOT reiniciar o estado dele.

#### Scenario: Destino visível
- **WHEN** a pessoa arrasta um bloco
- **THEN** um marcador mostra onde o bloco cai e com que largura
- **AND** os vizinhos abrem espaço

#### Scenario: Largura escolhida
- **GIVEN** o modo Organizar numa janela de 1440 px
- **WHEN** a pessoa escolhe "Meia" em dois blocos vizinhos que cabem lado a lado
- **THEN** os dois dividem a linha em partes iguais, com a mesma altura

#### Scenario: Estado preservado
- **GIVEN** o gráfico de velas ampliado
- **WHEN** a pessoa move o bloco do gráfico e conclui
- **THEN** o gráfico continua com os mesmos dados e a mesma ampliação, sem recarregar

#### Scenario: Movimento reduzido
- **GIVEN** reduzir movimento ligado
- **WHEN** um bloco muda de lugar
- **THEN** os blocos trocam de posição sem animação

### Requirement: Larguras por tamanho de janela
Terço e dois terços MUST valer só a partir de 1200 px; de 768 a 1199 px, terço MUST ser exibido como meia e dois terços como inteira. Abaixo de 768 px todo bloco MUST ocupar a largura toda. Um bloco MUST NOT ser exibido mais estreito que a menor largura que declara: o que não cabe MUST descer para a linha seguinte.

#### Scenario: Tablet
- **GIVEN** um bloco em "Terço" e outro em "Dois terços", organizados no desktop
- **WHEN** a tela é exibida numa janela de 1024 px
- **THEN** o primeiro ocupa meia largura e o segundo, a largura toda

#### Scenario: Bloco que não cabe
- **GIVEN** dois blocos em "Meia" cuja menor largura não cabe na metade da área
- **WHEN** a tela é exibida
- **THEN** cada um ocupa a largura toda, um depois do outro

### Requirement: Largura escolhida vale exatamente
A largura que a pessoa escolheu MUST valer exatamente, e a sobra da linha MUST ficar vazia até outro bloco caber ali. Numa linha que soma menos de 12 colunas, só os blocos na largura padrão MUST crescer, na proporção, até fechá-la. Escolher a largura igual à padrão MUST ser gravado como escolha e fixar o bloco; só "Restaurar" MUST devolvê-lo ao crescimento automático.

#### Scenario: Linha incompleta
- **GIVEN** um bloco na largura padrão "Meia" sozinho na linha
- **WHEN** a tela é exibida
- **THEN** ele ocupa a largura toda

#### Scenario: Largura escolhida sozinha na linha
- **GIVEN** uma janela de 1440 px e um bloco para o qual a pessoa escolheu "Dois terços"
- **WHEN** nenhum outro bloco cabe na mesma linha
- **THEN** ele ocupa 8 das 12 colunas, e o resto da linha fica vazio

#### Scenario: Linha com largura escolhida e largura padrão
- **GIVEN** um bloco com "Terço" escolhido ao lado de um na largura padrão "Meia"
- **WHEN** a tela é exibida a partir de 1200 px
- **THEN** o primeiro ocupa 4 colunas e o segundo, as outras 8

#### Scenario: Escolha igual à padrão
- **GIVEN** um bloco na largura padrão "Meia", sozinho na linha e por isso na largura toda
- **WHEN** a pessoa escolhe "Meia" no menu
- **THEN** ele passa a ocupar metade da linha
- **AND** volta à largura toda quando a pessoa restaura o padrão

### Requirement: Organizar sem arrastar
Toda ação do modo Organizar feita por arraste MUST ter alternativa com um único toque ou clique, no menu do bloco, e alternativa por teclado. O leitor de tela MUST anunciar a posição e a largura do bloco a cada mudança. Os controles do modo MUST ter alvo de pelo menos 44×44.

#### Scenario: Menu do bloco
- **GIVEN** o modo Organizar
- **WHEN** a pessoa abre o menu de um bloco e escolhe "Mover para cima"
- **THEN** o bloco sobe uma posição, sem arraste

#### Scenario: Teclado
- **GIVEN** a alça de um bloco em foco
- **WHEN** a pessoa pressiona Espaço, seta para baixo e Espaço
- **THEN** o bloco desce uma posição
- **AND** Esc, antes de soltar, devolve o bloco à origem

#### Scenario: Leitor de tela
- **WHEN** um bloco muda de posição com o leitor de tela ligado
- **THEN** o leitor anuncia o nome do bloco, a posição nova e o total

### Requirement: Blocos fixos e sequências
Avisos, a frase de abertura e o valor principal da tela MUST ficar no topo e MUST NOT ser movidos nem ocultados. Os passos numerados do Imposto de Renda e os itens de Pendências MUST manter a sequência. A lista ou tabela que ocupa o resto da tela MUST ficar por último, na largura toda.

#### Scenario: Aviso no topo
- **GIVEN** uma tela com arranjo próprio e um aviso de dado desatualizado
- **WHEN** a tela é exibida
- **THEN** o aviso aparece no topo, antes de qualquer bloco

#### Scenario: Passos do Imposto de Renda
- **GIVEN** o modo Organizar no Imposto de Renda
- **WHEN** a pessoa tenta mover o passo 2
- **THEN** o passo não tem alça nem ação de mover ou ocultar
- **AND** o bloco que reúne os passos se move inteiro, e não se oculta

### Requirement: Bloco oculto continua alcançável
Só a pessoa oculta um bloco; o app MUST NOT ocultar por escolha de visão. Uma tela com blocos ocultos MUST informar quantos são, com ação para organizar. A busca global MUST encontrar o bloco oculto pelo título e oferecer mostrá-lo, exceto os blocos do Raio-X, que não é uma rota e os mostra pela linha de ocultos. Um caminho interno que aponta para um bloco oculto MUST exibi-lo naquela visita, com a informação de que está oculto e a ação de mostrar sempre.

#### Scenario: Linha de ocultos
- **GIVEN** uma tela com três blocos ocultos
- **WHEN** a tela é exibida fora do modo Organizar
- **THEN** ela termina com a informação "3 blocos ocultos" e a ação "Organizar"

#### Scenario: Caminho para bloco oculto
- **GIVEN** o bloco de risco oculto na Visão geral
- **WHEN** a pessoa segue um caminho que leva a esse bloco
- **THEN** o bloco aparece naquela visita, com a ação "Mostrar sempre"

#### Scenario: Todos ocultos
- **GIVEN** todos os blocos ocultáveis de uma tela ocultos
- **WHEN** a tela é exibida
- **THEN** ela mostra os itens fixos e um vazio com "Organizar" e "Restaurar padrão"

#### Scenario: Bloco desligado pela plataforma
- **GIVEN** a análise de risco desligada na configuração da plataforma
- **WHEN** a pessoa abre o modo Organizar
- **THEN** os blocos de risco não aparecem na tela nem na lista "Ocultos"
- **AND** a posição gravada deles é mantida

### Requirement: Arranjo por visão
Nas telas cujo padrão muda com a visão Técnica ou Fundamentos, cada visão MUST ter o próprio arranjo. Trocar de visão MUST trocar para o arranjo daquela visão. "Restaurar padrão" MUST devolver o padrão da visão ativa, sem alterar o da outra.

#### Scenario: Troca de visão
- **GIVEN** a Visão geral organizada na visão Fundamentos e nunca organizada na Técnica
- **WHEN** a pessoa escolhe a visão Técnica
- **THEN** a tela mostra o padrão da Técnica
- **AND** ao voltar para Fundamentos, mostra o arranjo da pessoa

### Requirement: Ordem das abas
A pessoa MUST poder mudar a ordem das abas de uma tela no modo Organizar. Abas MUST NOT ser ocultadas pela pessoa. A aba MUST continuar na URL. Sem aba na URL, a tela MUST abrir na primeira aba da ordem da pessoa.

#### Scenario: Primeira aba
- **GIVEN** a aba "Mapa anual" movida para o início em Proventos
- **WHEN** a pessoa abre Proventos sem aba na URL
- **THEN** a aba aberta é "Mapa anual"

#### Scenario: Tela com um bloco só
- **GIVEN** o Mapa anual de Proventos aberto
- **WHEN** a pessoa entra no modo Organizar
- **THEN** pode mudar a ordem das abas
- **AND** o mapa não tem a ação de ocultar

#### Scenario: Aba na URL
- **GIVEN** a mesma ordem
- **WHEN** a pessoa abre um endereço que nomeia outra aba
- **THEN** a aba aberta é a do endereço

### Requirement: Ordem dos indicadores
A pessoa MUST poder mudar a ordem dos indicadores das faixas de KPIs no modo Organizar. O valor principal da tela MUST ficar fixo.

#### Scenario: Indicador reordenado
- **GIVEN** o modo Organizar na Visão geral
- **WHEN** a pessoa move um indicador para o início da faixa e conclui
- **THEN** a faixa abre com esse indicador
- **AND** o valor principal continua no mesmo lugar

### Requirement: Ordem das colunas da Tabela
Na Tabela de Meus ativos, a pessoa MUST poder mudar a ordem das colunas, além de escolher quais aparecem. A coluna do ativo MUST ficar fixa à esquerda. Colunas escolhidas antes desta mudança MUST ser mantidas, na ordem em que apareciam.

#### Scenario: Coluna movida
- **GIVEN** a Tabela no modo Organizar
- **WHEN** a pessoa move uma coluna para antes de outra, na faixa de colunas acima do cabeçalho, e conclui
- **THEN** a Tabela mostra as colunas na ordem nova, em cada visão separadamente

#### Scenario: Escolha anterior
- **GIVEN** um aparelho com colunas escolhidas antes desta mudança
- **WHEN** o app é aberto depois da atualização
- **THEN** a Tabela mostra as mesmas colunas, na mesma ordem de antes

### Requirement: Navegação organizável
A pessoa MUST poder mudar a ordem dos destinos dentro de cada grupo da navegação e escolher três dos quatro destinos da barra inferior do celular. O primeiro destino da barra inferior MUST ser sempre a Visão geral. Grupos MUST NOT mudar de ordem, destinos MUST NOT mudar de grupo nem ser ocultados, e a Administração MUST ficar por último. As rotas MUST NOT mudar.

#### Scenario: Barra inferior escolhida
- **GIVEN** a pessoa trocou "Mercado" por "Travessia" na barra inferior
- **WHEN** o app é aberto no celular
- **THEN** a barra mostra Início, Ativos, Proventos, Travessia e Mais
- **AND** "Mercado" aparece em "Mais"

#### Scenario: Ordem no grupo
- **GIVEN** "Proventos" movido para o início do grupo Carteira
- **WHEN** a barra lateral é exibida
- **THEN** "Proventos" é o primeiro item do grupo
- **AND** a ordem vale também no trilho e em "Mais"

### Requirement: Arranjo guardado na conta por forma de tela
O arranjo MUST ser guardado na conta e MUST acompanhar a pessoa entre aparelhos. O app MUST guardar um arranjo para janelas com menos de 768 px e outro para janelas a partir de 768 px. A tela MUST abrir com a cópia do aparelho, sem esperar a rede. A cópia do aparelho MUST ser separada por titular. Falha ao gravar na conta MUST NOT desfazer o arranjo na tela.

#### Scenario: Dois aparelhos
- **GIVEN** a pessoa organizou a Visão geral no desktop
- **WHEN** entra com a mesma conta em outro desktop
- **THEN** vê o mesmo arranjo

#### Scenario: Celular separado
- **GIVEN** a pessoa organizou a Visão geral no desktop e nunca no celular
- **WHEN** abre a Visão geral no celular
- **THEN** vê o padrão do celular

#### Scenario: Troca de titular
- **GIVEN** a conta A com arranjo próprio num aparelho
- **WHEN** a conta A sai e a conta B entra no mesmo aparelho
- **THEN** a conta B vê o padrão, ou o arranjo dela

#### Scenario: Sem rede
- **GIVEN** o aparelho sem rede
- **WHEN** a pessoa conclui uma organização
- **THEN** a tela fica com o arranjo novo
- **AND** ele é enviado à conta quando a rede voltar

#### Scenario: Restaurar uma tela na Conta
- **GIVEN** a Visão geral organizada na tela larga e Meus ativos no celular
- **WHEN** a pessoa escolhe "Restaurar" em Visão geral, em "Organização das telas", e confirma
- **THEN** a Visão geral volta ao padrão na tela larga, com abas, indicadores e as duas visões
- **AND** Meus ativos continua como estava

#### Scenario: Conta sem nada organizado
- **GIVEN** uma conta que nunca organizou uma tela
- **WHEN** a pessoa abre "Minha conta"
- **THEN** a seção "Organização das telas" não aparece

#### Scenario: Restaurar tudo
- **WHEN** a pessoa escolhe "Restaurar tudo" em Conta e preferências
- **THEN** todas as telas e a navegação voltam ao padrão, nas duas formas

## MODIFIED Requirements

### Requirement: Navegação em 9 Seções e 3 Grupos
The system MUST organize the 12 investor destinations into 3 groups, with sentence-case labels and unchanged public routes:
- **Carteira**: Visão geral, Meus ativos, Proventos, Extrato, Risco e metas, Pendências.
- **Mercado e notícias**: Mercado, Panorama de mercado, Explorar ativos.
- **Planejamento**: Simulador FIRE, Travessia, Imposto de Renda.

Administration MUST appear only for authorized accounts.

#### Scenario: Adaptação de navegação por breakpoint
- GIVEN the user opens the app on a viewport width `< 768px` (Android/iOS mobile)
- WHEN the main shell renders
- THEN it MUST display a bottom navigation bar with 4 primary destinations (by default `Início`, `Ativos`, `Proventos`, `Mercado`; `Início` is always the first) plus a `Mais` bottom sheet listing the remaining sections and quick actions
- AND the bottom navigation bar and the `Mais` bottom sheet MUST respect system navigation bar safe-area insets (including Android 3-button and gesture edge-to-edge bars) so no tab or quick action is obscured behind the OS footer
- AND all interactive targets MUST have a minimum touch area of `44x44dp`.

#### Scenario: Navegação em telas Tablet e Desktop Wide
- GIVEN the viewport width is between `768px` and `1199px`
- WHEN the shell renders
- THEN it MUST render a collapsible `NavigationRail`
- AND WHEN the viewport width is `>= 1200px`
- THEN it MUST render a persistent left sidebar grouped by the 3 semantic categories, expanding content fluidly to full available width on viewports `> 1440px`.

#### Scenario: Nome antigo na busca
- **WHEN** a pessoa busca por `Independência financeira` ou `Notícias`
- **THEN** a busca encontra o destino com o nome atual e a rota existente

#### Scenario: Título no celular
- **GIVEN** uma largura menor que `768px` e texto a 100%
- **WHEN** a pessoa abre Panorama de mercado
- **THEN** o cabeçalho usa o nome curto `Panorama` em uma linha
- **AND** a rota continua `/noticias`
