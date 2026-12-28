## ADDED Requirements

### Requirement: Elementos de assinatura
O sistema MUST usar a gramática de `CntPinChart` como identidade: alfinete para compra, nível do topo tracejado e ponto de chegada, com os usos do contrato visual. O gradiente da marca MUST ficar restrito ao logotipo. O sistema MUST NOT usar grafismo de curvas de nível.

#### Scenario: Fim da série principal
- **WHEN** um gráfico de linha mostra a série principal
- **THEN** o último ponto usa o ponto de chegada
- **AND** nenhuma outra série usa esse marcador

#### Scenario: Maior valor do patrimônio
- **GIVEN** o gráfico de evolução do patrimônio com mais de um ponto
- **WHEN** o gráfico é exibido
- **THEN** o maior valor da série recebe o nível do topo tracejado e o rótulo "Topo", com valor e mês
- **AND** com valores ocultos a marca permanece e o valor some

#### Scenario: Tela sem dados
- **WHEN** uma superfície mostra vazio ou falha
- **THEN** um recorte da ilustração do alfinete acompanha o texto
- **AND** a arte não fica atrás de número nem de tabela

### Requirement: Tipografia em duas vozes
Títulos de página, de painel e de seção, o valor principal de cada tela e os títulos de vazio e de entrada MUST usar a fonte de display publicada no contrato visual. Todo o restante MUST usar IBM Plex Sans. A fonte de display MUST NOT aparecer em tabela, eixo, botão, campo, selo ou texto menor que `16px`.

#### Scenario: Um valor em destaque por tela
- **WHEN** uma tela mostra vários indicadores
- **THEN** no máximo um usa a fonte de display
- **AND** os demais usam IBM Plex Sans tabular

#### Scenario: Algarismos do valor em destaque
- **WHEN** um valor usa a fonte de display
- **THEN** os algarismos são alinhados e tabulares
- **AND** a largura do valor não muda quando um dígito muda

#### Scenario: Fonte embarcada
- **WHEN** o app inicia sem rede
- **THEN** a fonte de display é carregada do pacote
- **AND** nenhuma fonte é buscada em tempo de execução

### Requirement: Valor monetário com hierarquia interna
Valores monetários de destaque e de indicador MUST mostrar o símbolo da moeda e os centavos em tamanho e contraste menores que a parte inteira. O leitor de tela MUST anunciar o valor completo. A máscara de valores MUST continuar valendo.

#### Scenario: Patrimônio na Visão geral
- **WHEN** o patrimônio é `R$ 184.213,56`
- **THEN** `184.213` domina e `R$` e `,56` aparecem reduzidos, na mesma linha de base
- **AND** o leitor de tela anuncia o valor inteiro uma vez

### Requirement: Variação com segundo sinal
Toda variação positiva ou negativa MUST trazer sinal e seta além da cor. Variação zero ou ausente MUST usar cor neutra.

#### Scenario: Tema em tons de cinza
- **WHEN** a tela é vista sem cor
- **THEN** ganho e perda continuam distinguíveis pelo sinal e pela seta

### Requirement: Escalas de espaço, traço e movimento
O tema MUST publicar escalas de espaço, traço, duração e curva. Widgets de funcionalidades MUST NOT escrever tamanho de fonte, raio, duração ou cor literal.

#### Scenario: Literal novo em uma funcionalidade
- **WHEN** um widget de `lib/features` acrescenta `fontSize:`, `Radius.circular(`, `Duration(milliseconds:` ou `Color(0x` literal
- **THEN** a verificação de design falha

#### Scenario: Movimento reduzido
- **GIVEN** a preferência de movimento reduzido ativa
- **WHEN** qualquer transição do design system ocorre
- **THEN** a mudança é imediata

### Requirement: Profundidade restrita a camadas flutuantes
Cards, seções, tabelas e a moldura MUST manter elevação zero e borda de `1px`. Tooltip de gráfico, menus, avisos, painel lateral, diálogos, folha inferior, calendário e barra de comandos MUST usar um dos dois níveis de profundidade publicados. O sistema MUST NOT usar desfoque de fundo.

#### Scenario: Painel lateral no tema escuro
- **WHEN** o painel lateral abre no tema escuro
- **THEN** ele usa a superfície de camada, a borda forte e o realce superior
- **AND** o conteúdo atrás recebe o véu publicado

#### Scenario: Card de conteúdo
- **WHEN** um card ou seção é exibido
- **THEN** ele não tem sombra em nenhum tema

### Requirement: Cor de dados distinguível
As cores de classe de ativo MUST seguir uma ordem fixa, cobrir todas as classes exibidas e manter contraste mínimo de `3:1` sobre a superfície do card nos dois temas. Verde e rosa MUST ficar reservados a ganho e perda. Mapas de intensidade, de desvio e de resultado MUST usar as escalas publicadas.

#### Scenario: Classe sem cor própria
- **WHEN** uma classe exibida não tem cor no contrato
- **THEN** a verificação de paleta falha

#### Scenario: Correlação
- **WHEN** a matriz de correlação é exibida
- **THEN** as células usam a escala divergente sem julgamento, com o número em cada célula

#### Scenario: Valor estimado em barras
- **WHEN** um gráfico de barras mistura valores confirmados e estimados
- **THEN** o estimado usa hachura sobre a cor da série

### Requirement: Regressão visual automatizada
Cada componente e gráfico do catálogo MUST ter imagem de referência nos temas escuro e claro. Alto contraste, densidade compacta, valores ocultos e texto a 200% MUST ter teste de renderização. O contrato visual publicado MUST ser gerado do tema e comparado em teste.

#### Scenario: Mudança de token
- **WHEN** um valor de token muda
- **THEN** o teste de imagem aponta os componentes afetados
- **AND** o teste de publicação falha até o contrato ser atualizado

### Requirement: Item ativo da navegação
O item ativo da barra lateral MUST usar fundo suave, texto principal e uma marca lateral na cor da marca, sem preenchimento cheio. O item ativo da barra inferior MUST mostrar um traço na cor da marca acima do ícone. As duas marcas MUST deslizar até o novo item, e trocar de lugar sem animação com o movimento reduzido. A ação de registrar MUST ser o único controle em roxo cheio na moldura.

#### Scenario: Barra lateral
- **GIVEN** viewport `>= 768px`
- **WHEN** o shell renderiza em qualquer tema
- **THEN** o item ativo se distingue por fundo suave e marca lateral
- **AND** nenhum item de navegação usa roxo cheio

#### Scenario: Barra lateral recolhida é lembrada
- **GIVEN** viewport `>= 1200px` e a barra lateral recolhida pela pessoa
- **WHEN** o app abre de novo no mesmo aparelho
- **THEN** a barra lateral abre recolhida

#### Scenario: Barra inferior
- **GIVEN** viewport `< 768px`
- **WHEN** o shell renderiza
- **THEN** o item ativo mostra um traço na cor da marca acima do ícone

### Requirement: Botão e campo como componentes do sistema

O sistema SHALL oferecer botão e campo de texto como componentes próprios, com tamanhos nomeados e estado de espera, e as telas SHALL usá-los no lugar dos widgets do Material chamados diretamente.

#### Scenario: Ação em andamento

- **GIVEN** um botão cuja ação leva tempo
- **WHEN** a ação começa
- **THEN** o botão mostra o indicador de espera, mantém a largura e não aceita novo toque

#### Scenario: Novo widget do Material em uma tela

- **GIVEN** uma alteração que acrescenta um botão ou campo do Material em `lib/features`
- **WHEN** o verificador de design roda
- **THEN** ele falha e aponta o arquivo

### Requirement: Foco com um só desenho

Todo controle SHALL desenhar o foco por teclado com o mesmo anel: 2 px, afastado 2 px do controle, na cor de foco do tema.

#### Scenario: Navegação por teclado entre controles diferentes

- **GIVEN** uma tela com botão, campo, aba, chip e linha de tabela
- **WHEN** o usuário percorre os controles com Tab
- **THEN** cada um mostra o mesmo anel, sem corte pelo contêiner

### Requirement: Estados desenhados por região

Toda região com dado remoto SHALL ter desenhados os estados de carga, vazio, falha, dado antigo e valores ocultos, ocupando a mesma área do conteúdo.

#### Scenario: Falha não se parece com vazio

- **GIVEN** uma lista cuja consulta falhou
- **WHEN** a região é exibida
- **THEN** ela mostra a falha com a ação de tentar de novo, e não a mensagem de lista vazia

#### Scenario: Ocultar valores não desloca a tela

- **GIVEN** uma tela com valores visíveis
- **WHEN** o usuário oculta os valores
- **THEN** cada valor é trocado por uma máscara da mesma largura e nenhum elemento muda de posição

### Requirement: Padrões repetidos vêm do sistema

Barra de progresso, sanfona, linha de rótulo e valor, selo, contador, legenda, cartão de cotação, vazio e aviso com ação SHALL existir como componentes compartilhados, e as telas SHALL NOT manter versões próprias.

#### Scenario: Barra de progresso em duas telas

- **GIVEN** o progresso da independência financeira e o peso de uma classe em Meus ativos
- **WHEN** as duas telas são exibidas
- **THEN** as barras têm a mesma altura, o mesmo raio e o mesmo trilho

### Requirement: Catálogo cobre todo componente

Todo componente público de `lib/core/widgets` SHALL ter página no catálogo com os estados lado a lado e imagem de referência.

#### Scenario: Componente sem página

- **GIVEN** um componente novo sem página no catálogo
- **WHEN** o verificador de cobertura roda
- **THEN** ele falha e nomeia o componente

### Requirement: Lente de leitura
O app MUST oferecer a preferência de lente, Preço ou Negócio, guardada no aparelho e trocável no cabeçalho das telas que a usam, em Conta e na barra de comandos.

#### Scenario: Preferência mantida
- **GIVEN** a lente Preço escolhida
- **WHEN** o app é reaberto
- **THEN** as telas abrem na lente Preço

### Requirement: Resposta em frase
Os gráficos de topo, rentabilidade contra índices, rentabilidade mensal, risco e retorno, origem do resultado, proventos por ação, resultados da empresa, número mágico, correlação e projeção MUST trazer uma frase gerada dos mesmos dados do desenho, sem recomendação de investimento. A frase MUST ter forma própria para dados insuficientes e para valores ocultos.

#### Scenario: Dados insuficientes
- **GIVEN** um gráfico sem dados suficientes para o cálculo
- **WHEN** ele é exibido
- **THEN** a frase diz o que falta
- **AND** nenhum número estimado é mostrado

### Requirement: Numerais de precisão
Valores negativos MUST usar o sinal de menos tipográfico. Setas de variação MUST ser desenhadas, não escritas como caractere. Valores ocultos MUST usar uma máscara de largura fixa por papel tipográfico, que não revele a ordem de grandeza.

#### Scenario: Variação negativa
- **WHEN** uma variação negativa é exibida
- **THEN** o texto usa o sinal de menos tipográfico
- **AND** a seta é um desenho, legível com a fonte do app

### Requirement: Tabela em modo bancada
A partir de 1200 px, Meus ativos MUST oferecer o modo bancada: linhas de 32 px, cabeçalho e totais sempre à vista, rolagem só na vertical e navegação por teclado. Atalhos de uma tecla MUST NOT agir com um campo de texto em foco.

#### Scenario: Navegar pelo teclado
- **GIVEN** a tabela em modo bancada com uma linha em foco
- **WHEN** a pessoa pressiona Enter
- **THEN** o Raio-X do ativo da linha abre

### Requirement: Temas grafite sóbrio e claro neutro
O sistema MUST oferecer tema escuro grafite sóbrio (padrão) e tema claro neutro. O roxo MUST permanecer como marca: BrandMark, ação principal, seleção, foco e série principal dos gráficos. Superfícies de conteúdo MUST NOT ser lavadas de violeta. Cada tema MUST publicar três níveis de texto e quatro forças de borda.

#### Scenario: Tema escuro sóbrio
- **WHEN** o tema escuro está ativo
- **THEN** canvas, surface, card, elevated e a superfície de camada usam grafite quase neutro, do mais escuro ao mais claro
- **AND** a moldura é mais escura que o canvas
- **AND** o roxo aparece só como acento, ação, seleção, foco ou série principal

#### Scenario: Tema claro neutro
- **WHEN** o tema claro está ativo
- **THEN** o card é branco sobre um canvas levemente tingido, e elevated usa cinza claro
- **AND** texto principal usa tinta escura e a ação de conteúdo usa o roxo do tema claro

#### Scenario: Contraste do texto
- **WHEN** qualquer nível de texto é exibido sobre canvas, card ou superfície de camada
- **THEN** o contraste é de pelo menos `4.5:1`

## MODIFIED Requirements

### Requirement: Privacidade Inline Seletiva
The system MUST allow toggling monetary privacy (`isMasked`) from the header and persisting `startMasked` in user preferences. Com privacidade ativa, a UI MUST mascarar apenas dinheiro e quantidade da pessoa. Percentuais, meses de pagamento e métricas públicas MUST permanecer visíveis. A exceção é a proporção que revele uma quantidade.

#### Scenario: Mascaramento apenas de valores pessoais
- **GIVEN** `isMasked` é `true`
- **WHEN** o usuário abre qualquer tela
- **THEN** saldos, custos, preço médio, resultados em reais, proventos recebidos e previstos, valores de Bens e Direitos, DARF, aportes, metas em reais, cotas e quantidades aparecem mascarados, como `R$ •••••`
- **AND** preço, P/L, P/VP, DY público, variação do dia, Ibovespa e Focus continuam visíveis

#### Scenario: Percentual continua visível
- **GIVEN** `isMasked` é `true`
- **WHEN** o usuário abre Meus ativos, o Raio-X, Risco e metas ou Proventos
- **THEN** peso, variação, resultado e rentabilidade em percentual, proventos sobre o custo, comparação de proventos entre anos, percentual da independência, meta, desvio da meta, correlação e meses de pagamento aparecem com o valor real
- **AND** nenhum valor em reais ou quantidade da carteira aparece ao lado deles

### Requirement: Sistema de Temas e Tipografia Tabular
The system MUST consume colors, typography, radii, spacing, stroke, motion, chrome, and elevation strictly from `openspec/contracts/design-tokens.json`, supporting instant switching between the default sober graphite dark theme and the neutral light theme, with Flutter as the visual source of truth and device-adaptive typography.

#### Scenario: Alinhamento numérico tabular obrigatório
- GIVEN any monetary balance, share price, percentage delta, yield, or table column is rendered
- WHEN typography styles are applied
- THEN the widget MUST enforce tabular numerals (`FontFeature.tabularFigures()`) to prevent horizontal jitter during live quote updates.

#### Scenario: Escala tipográfica adaptativa no mobile
- GIVEN the app renders on a mobile viewport (`< 768px`)
- WHEN body text, secondary metadata, labels, KPI subtitles, list subtitles, header title, or bottom-bar labels are displayed
- THEN the system MUST apply the mobile typography profile defined in `openspec/contracts/design-tokens.json` ensuring body text `>= 16px`, interactive labels `>= 14px`, readable secondary metadata `>= 13px`, header title `>= 20px`, bottom-bar labels `>= 13px`, KPI values `>= 22px`, and the hero amount `>= 34px` (reserving `11px` exclusively for compact chart axes)
- AND all monetary values, percentages, prices, and numeric columns MUST preserve `FontFeature.tabularFigures()`.
- AND header, bottom bar, and KPI values MUST use that profile rather than smaller hardcoded sizes.

#### Scenario: Escala tipográfica editorial no desktop
- GIVEN the app renders on a viewport `>= 768px`
- WHEN page title, section title, body, labels, and KPI values are displayed
- THEN page title MUST be `>= 24px`, section title `>= 17px`, body `>= 15px`, labels `>= 13px`, KPI values `>= 26px`, and the hero amount `>= 44px`

#### Scenario: Contraste de controles interativos no tema escuro
- GIVEN the active theme is the sober graphite dark theme
- WHEN a toggle switch is in the OFF state or a primary action button is disabled
- THEN the inactive track/border MUST reach `3:1` against the card surface
- AND disabled save/submit actions SHOULD indicate why they are disabled (e.g., sum of target allocations != 100%).

#### Scenario: Profundidade de elevação única e zero cápsulas excessivas
- GIVEN a dashboard or detail screen renders data panels
- WHEN composing cards and metadata
- THEN panels MUST use single-elevation separation, a nested panel MUST use the inset surface without its own border, and controls MUST NOT use Material 3 generic ripples or pills.

### Requirement: Chrome grafite no tema claro
No tema claro, sidebar e bottom bar MUST usar o chrome claro publicado no contrato visual, um degrau mais escuro que o canvas, com texto, muted, acento e borda próprios. O header MUST usar a superfície do canvas nos dois temas. Conteúdo, drawers, command bar e sheets MUST permanecer nas superfícies claras do tema. O CTA `Registrar` MUST usar o roxo de CTA do tema ativo. O painel da marca na tela de entrada MUST permanecer grafite nos dois temas.

#### Scenario: Desktop claro com lombada e header grafite
- **GIVEN** viewport `>= 768px` e tema claro
- **WHEN** o shell renderiza
- **THEN** a sidebar usa o chrome claro com texto escuro e o header usa a superfície do canvas
- **AND** a área de conteúdo permanece no canvas claro, separada da sidebar pela diferença de tom

#### Scenario: Mobile claro emoldurado
- **GIVEN** viewport `< 768px` e tema claro
- **WHEN** o shell renderiza
- **THEN** a bottom bar usa o chrome claro e o header usa a superfície do canvas
- **AND** o sheet `Mais` e os demais overlays de conteúdo permanecem nas superfícies claras do tema

#### Scenario: Painel da marca na entrada
- **WHEN** a tela de entrada é exibida no tema claro ou no escuro
- **THEN** o painel da marca com a ilustração do alfinete permanece grafite

### Requirement: Theme-Calibrated Chart Color Palette
The design system SHALL provide distinct chart color palettes for the sober graphite dark theme and the neutral light theme, generated in a perceptual color space, harmonized with the violet brand identity and reaching `3:1` against the card surface in both themes.

#### Scenario: User switches between Dark and Light themes while viewing charts
- **WHEN** the user toggles the application theme
- **THEN** asset class charts and benchmark series render using the active theme's calibrated palette with clear contrast against the card background

#### Scenario: Gráfico do Mercado
- **WHEN** o tema muda com o gráfico do Mercado aberto
- **THEN** fundo, grade, texto, alta e baixa do gráfico acompanham os tokens do tema

### Requirement: Linguagem visual dos gráficos analíticos
Gráficos analíticos de série contínua MUST usar área com degradê na série principal, grade horizontal contínua e discreta, tooltip em camada flutuante alinhado à esquerda e leitura magnética no eixo X. Barras MUST usar cor cheia. Minigráficos MUST manter traço compacto, com preenchimento sutil da cor da variação. A entrada animada MUST ocorrer uma vez por montagem.

#### Scenario: Tooltip editorial na Evolução Patrimonial
- **GIVEN** o gráfico de Evolução Patrimonial no modo Patrimônio ou Retorno %
- **WHEN** o usuário passa o cursor ou arrasta sobre um ponto
- **THEN** o tooltip mostra a data, os valores daquela coluna alinhados à esquerda e a variação desde o início do período
- **AND** a série principal permanece preenchida com degradê, inclusive no modo Retorno %

#### Scenario: Gráfico de barras preserva leitura
- **GIVEN** um gráfico de barras de proventos, DRE ou fluxo B3
- **WHEN** o usuário inspeciona uma barra
- **THEN** o tooltip mostra o rótulo do período e os valores das séries daquela coluna, alinhados à esquerda
- **AND** as demais barras ficam esmaecidas

#### Scenario: Rótulo no fim da série
- **GIVEN** um gráfico de linha com espaço à direita
- **WHEN** o gráfico é exibido sem valores ocultos
- **THEN** cada série mostra o último valor ao lado do último ponto, sem sobreposição

#### Scenario: Atualização de dados
- **GIVEN** um gráfico já exibido
- **WHEN** os dados mudam
- **THEN** o gráfico redesenha sem animação

#### Scenario: Carregamento
- **WHEN** os dados de um gráfico ainda não chegaram
- **THEN** o espaço mostra um esqueleto com a forma do tipo de gráfico

### Requirement: Raios semânticos
O tema SHALL publicar raios no contrato visual e no Widgetbook.

#### Scenario: Alternância dos temas
- **WHEN** a pessoa troca de tema
- **THEN** selos, controles, painéis, cartões e camadas flutuantes preservam raios de 4, 10, 12, 16 e 24 dp respectivamente e a folha arredonda apenas o topo

### Requirement: Preferências de acessibilidade no menu do usuário
O menu `Conta, Nuvem & Preferências` MUST oferecer tamanho de texto (`100`, `115`, `130`, `150`, `200`), alto contraste, reduzir movimento e densidade (`confortavel`, `compacta`), além de tema e privacidade. A escala efetiva de texto MUST ser o máximo entre a escala do sistema e a escolha do menu. Reduzir movimento MUST valer se o menu ou o sistema pedirem. Alto contraste MUST modificar o tema ativo, sem criar um terceiro tema.

#### Scenario: Menu completo no desktop e no mobile
- **WHEN** o usuário abre `Conta, Nuvem & Preferências`
- **THEN** vê tema, privacidade, tamanho de texto, alto contraste, reduzir movimento e densidade
- **AND** no mobile o mesmo conjunto aparece a partir de `Mais` e `Conta e preferências`

#### Scenario: Alto contraste reforça o tema ativo
- **GIVEN** tema claro neutro
- **WHEN** o usuário liga alto contraste
- **THEN** texto de apoio, bordas e foco ficam mais fortes sobre o mesmo canvas e a mesma moldura clara

#### Scenario: Densidade compacta preserva alvo de toque
- **GIVEN** densidade `compacta`
- **WHEN** listas e cards renderizam
- **THEN** padding e altura de linha diminuem
- **AND** alvos interativos permanecem com pelo menos `44x44dp`

### Requirement: Chrome sem linhas de separação no header
O header e a faixa da marca na sidebar MUST NOT desenhar linha de borda entre o chrome e o conteúdo, nem sob a marca.

#### Scenario: Header no tema claro
- **GIVEN** viewport desktop e tema claro
- **WHEN** o shell renderiza
- **THEN** o header usa a cor do canvas e encontra o conteúdo sem linha horizontal
- **AND** a faixa da marca na sidebar também fica sem essa linha

## REMOVED Requirements

### Requirement: Temas grafite sóbrio e papel quente
**Reason**: O tema claro é branco e cinza neutro, e não papel quente.
**Migration**: Substituído por `Temas grafite sóbrio e claro neutro`.
