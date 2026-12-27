# Design

## Context

O app Flutter atende Web, Android e iOS com o mesmo código. A [auditoria](auditoria.md) lista o que muda e o que deve ser preservado. As fontes de cada escolha estão em [referencias.md](referencias.md).

Este arquivo registra as decisões e o porquê. O detalhe de execução está em quatro especificações:

| Arquivo | Conteúdo |
|---|---|
| [tokens.md](tokens.md) | Cada valor, com nome em Dart: rampas de 12 passos, cores semânticas, cores de dados, tipografia, espaço, raio, traço, tamanhos, profundidade, movimento, tema dos gráficos e o formato publicado |
| [componentes.md](componentes.md) | 67 componentes em oito famílias (37 novos e 30 refinados): anatomia, variantes, estados, comportamento, acessibilidade, assinatura e o que cada um substitui |
| [graficos.md](graficos.md) | Gramática comum, os 11 gráficos existentes, 10 novos e o contrato do TradingView |
| [telas.md](telas.md) | As 17 telas: composição final, antes e depois por região e o que sai do código |
| [padroes.md](padroes.md) | Grade, estados, formulários, formato de números, movimento, acessibilidade, catálogo, testes, verificadores e governança |

Onde um valor deste arquivo divergir de [tokens.md](tokens.md), vale o de tokens.

Decisões do responsável em 27/12/2026:

| Tema | Decisão |
|---|---|
| Ambição | Repaginação: paleta, tipografia e forma dos componentes podem mudar |
| Tipografia | Fonte de display nova, fora da família Plex, para títulos e valor de destaque. Escolhida a Bricolage Grotesque |
| Tema claro | Cards brancos sobre fundo tingido. Não volta ao papel quente |
| Profundidade | Sombra só em camadas flutuantes. Cards e seções continuam planos |

Restrições mantidas: Clean Architecture, máscara de valores, alto contraste, densidade, escala de texto até 200%, movimento reduzido, alvo de toque de 44 dp, 60 FPS na Web, nenhuma chamada de fonte em `build`, Lucide como único conjunto de ícones.

## Goals / Non-Goals

**Goals**

- Uma captura de qualquer tela é reconhecida como Comprei no Topo sem o logotipo.
- Nenhum widget de `features` escreve cor, tamanho de fonte, raio, espaço ou duração à mão.
- Todo par de texto e fundo passa em 4,5:1. Toda marca de gráfico passa em 3:1.
- Uma mudança de token aparece num teste de imagem antes de chegar à revisão.

**Non-Goals**

- Redesenhar o logotipo, o favicon ou a animação de abertura.
- Mudar a ordem de leitura das telas, definida em `ux-experiencia-clara`.
- Trocar `fl_chart` ou o TradingView.
- Migrar `design-tokens.json` para o formato DTCG. Fica registrado como possibilidade.

## Decisions

### D1. Linguagem: a linha e o alfinete

A identidade do produto já está decidida e construída em `lib/core/widgets/cnt_pin_chart.dart`: a linha de preço sobe, a compra é marcada no topo por um alfinete, a linha cai e, com o tempo, supera o topo antigo. O design system não cria outro grafismo. Ele adota essa gramática e a leva dos momentos de marca para os dados reais. A direção anterior, de curvas de nível, foi abandonada pelo responsável e não aparece em lugar nenhum.

| Elemento | Desenho, como em `CntPinChart` | Onde aparece |
|---|---|---|
| **Linha** | Traço de 2,4 px na ilustração e 2 px nos gráficos, pontas redondas, área com degradê de 20% a 0% | Série principal de todo gráfico |
| **Alfinete** | Círculo de raio 5 com halo de raio 11 a 18%. Cai sobre o ponto com `easeOutBack`. Etiqueta opcional | Marca uma compra. Em tom `pin` (o tom de perda) quando a compra foi perto da máxima; em `textPrimary` nas demais |
| **Nível do topo** | Tracejado de 4 px com vão de 5, 1 px, `textPrimary` a 24%, do máximo até a borda direita | Gráficos de valor do investidor e a ilustração |
| **Ponto de chegada** | Círculo de raio 4,5 na cor da linha, com contorno da superfície. Uma onda única (de 5 a 35 px) quando a linha faz novo topo | Fim da série principal |
| **Momentos** | Euforia, Topo, Arrependimento, Paciência, Novo topo | Etiqueta do cursor na ilustração e, com o tom descontraído ligado, no gráfico do topo |

Regras:

- O alfinete só marca compra. Não é enfeite de card, de menu nem de título.
- Dentro de um gráfico, os únicos elementos de marca são o alfinete, o nível do topo e o ponto de chegada.
- A ilustração nunca traz eixo, código de ativo ou número, e nunca representa a posição real de ninguém.
- O gradiente da marca (`#8B5CF6` a `#5B21B6`) fica restrito ao logotipo. Sai da barra lateral e dos botões.
- Especificação completa em [assinatura.md](assinatura.md).

*Alternativa descartada:* uma segunda cor de marca em tom de alvorada (âmbar). Ela colide com o aviso e com a cor do Tesouro.

### D2. Cor em três camadas

1. **Primitivos** em `CntPalette`: rampas de 12 passos por matiz, geradas em OKLCH. Não são usados por widgets.
2. **Semânticos** em `CntColors`: o papel da cor. É o que os widgets leem.
3. **De componente**: só quando um componente precisa de um valor que nenhum semântico descreve, como `chart.grid`.

`AppSemanticColors` é removido. Quem o lê passa a ler `CntColors`.

Papel de cada passo da rampa, igual em todos os matizes:

| Passo | Papel |
|---|---|
| 1 a 3 | Fundo, fundo em hover, fundo pressionado |
| 4 a 6 | Borda sutil, borda padrão, borda forte |
| 7 e 8 | Preenchimento sólido e seu hover |
| 9 e 10 | Texto e ícone sobre superfície, e seu hover |
| 11 e 12 | Texto de apoio e texto principal, só nos neutros |

#### Superfícies e texto

Neutros com matiz 285 e croma entre 0,004 e 0,015. Contraste medido sobre `card`.

| Token | Escuro | Claro | Uso |
|---|---|---|---|
| `chrome` | `#08080B` | `#E7E7EC` | Barra lateral, cabeçalho e barra inferior. Ver D5 |
| `fieldWell` | `#0B0B0E` | `#FAFAFC` | Fundo de campo |
| `canvas` | `#0E0E12` | `#F5F5F8` | Fundo da página |
| `surface` | `#131318` | `#FFFFFF` | Faixa agrupadora |
| `card` | `#19191E` | `#FFFFFF` | Card e seção |
| `elevated` | `#212127` | `#F0F0F3` | Card interno, trilho de abas, linha em hover |
| `overlay` | `#28282F` | `#FFFFFF` | Camada flutuante. Ver D6 |
| `textPrimary` | `#F1F1F4` (15,5) | `#1A1A21` (17,3) | Valor e título |
| `textSecondary` | `#B9BAC2` (9,1) | `#54545E` (7,5) | Rótulo e texto de apoio |
| `textTertiary` | `#91919B` (5,6) | `#6D6E77` (5,1) | Data, fonte, unidade e eixo. **Novo** |
| `borderFaint` | branco 7% | tinta 8% | Divisor interno. **Novo** |
| `borderSubtle` | branco 12% | tinta 14% | Contorno de card |
| `borderStrong` | branco 22% | tinta 26% | Contorno de campo e de camada |
| `borderControl` | branco 34% (3,1) | tinta 48% (3,1) | Contorno de controle que precisa de 3:1. **Novo** |

`textTertiary` cai para 4,45 sobre `elevated` no claro. Sobre `elevated`, usar `textSecondary`.

#### Marca e significado

| Token | Escuro | Claro | Uso |
|---|---|---|---|
| `primary` | `#AF97FF` (7,3) | `#5D25B8` (8,7) | Texto e ícone de ação, seleção, série principal |
| `primaryHover` | `#C6B9FE` | `#4D0EA0` | |
| `primaryButtonBg` | `#7B3AEC` | `#6725CC` | Fundo do botão principal. Branco em 5,7 e 7,7 |
| `primaryButtonHover` | `#8853F6` (4,55) | `#5D25B8` | **Novo**, substitui o véu preto |
| `primarySoft` | `primary` 14% | `primary` 9% | Fundo de seleção |
| `pin` | `#FF7686` | `#B6143F` | Alfinete de compra perto da máxima. Igual a `negative`; sobre o chrome, sempre o valor do tema escuro. **Novo** |
| `positive` | `#4BDBA0` (10,0) | `#006D49` (6,4) | Ganho |
| `negative` | `#FF7686` (6,8) | `#B6143F` (6,6) | Perda e erro |
| `warning` | `#F7C243` (10,6) | `#795A00` (6,4) | Atenção |
| `info` | `#55C4FE` (8,9) | `#00668E` (6,4) | Informação |
| `focus` | `#C6B9FE` | `#5D25B8` | Anel de foco |

Os fundos suaves (`*Soft`) seguem a regra de `primarySoft`: 14% no escuro e 9% no claro.

O alto contraste mantém o mecanismo atual. `textSecondary` e `textTertiary` assumem o valor de `textPrimary` a 88%. `borderSubtle` assume `borderControl`.

A cor continua com significado, como na D7 de `ux-experiencia-clara`. Ganho e perda levam sinal e seta. Ver `CntDelta` na D9.

#### Cor dos dados

**Classes de ativo.** Ordem fixa. Verde e rosa saturados ficam livres para ganho e perda. "Outros" é cinza.

| Classe | Escuro | Claro |
|---|---|---|
| Ações BR | `#AF97FF` | `#5D25B8` |
| FIIs | `#2BDAC1` | `#056D5F` |
| Stocks EUA | `#93BEF5` | `#3069B2` |
| BDRs | `#6EE4FF` | `#2C8396` |
| ETFs | `#D789C6` | `#9D268C` |
| Cripto | `#FC9252` | `#B24B02` |
| Tesouro | `#F8C829` | `#AB8704` |
| Renda Fixa | `#B2D18C` | `#5E7F50` |
| Previdência e outros | `#91919B` | `#8F9098` |

Estes valores saíram de uma busca que parte dos matizes escolhidos e ajusta claridade e croma até cumprir três condições: 3:1 sobre `card`, distância de 0,09 em OKLab entre quaisquer duas cores e de 0,06 em simulação de protanopia e de deuteranopia. O resultado tem mínimo de 0,10 e de 0,064 nos dois temas. A paleta de hoje falha em cinco pares no escuro e quatro no claro pelo mesmo critério: Ações BR e Stocks EUA têm distância de 0,003 em deuteranopia, e Ações BR e Renda Fixa, de 0,013 em protanopia.

A claridade varia de propósito entre as classes (Stocks e Renda Fixa mais claras e menos saturadas, Tesouro mais vivo), porque é a dimensão que o daltonismo preserva. Cada classe tem ainda um traço e um padrão próprios ([tokens.md](tokens.md) 4.1).

**Referências de mercado** (`benchmarkColor`): a série da carteira usa `primary` com linha cheia. CDI, IPCA, IBOV, IFIX e S&P 500 usam as cores de FIIs, Tesouro, Cripto, ETFs e Stocks, cada um com seu traço. Os demais índices usam `textSecondary` com traços distintos. No máximo quatro séries coloridas por gráfico. As dez cores de índice de hoje caem para cinco.

**Intensidade** (proventos por mês, peso): sete passos de violeta.

- Escuro: `#252036 #3A3059 #534381 #705AAF #8E73E0 #AF97FF #D2C9FE`
- Claro: `#EFECFF #D8D1FC #BCB0F0 #9E8CDF #7F65CA #633CB4 #480099`

No escuro, o passo mais claro marca o maior valor. O texto sobre cada passo é escolhido por contraste, não por tabela fixa.

**Divergente sem julgamento** (correlação, desvio da meta): turquesa, neutro, violeta.

- Escuro: `#4CD7C8 #38988D #305C56 #2D2D34 #584987 #8667DB #BAA8FE`
- Claro: `#005A52 #26998E #9ED8CF #EBEBEE #CCC3F5 #9176E3 #581CB1`

**Divergente de resultado** (variação do dia no mapa de posições): rosa, neutro, verde, sempre com o número visível.

- Escuro: `#FF7686 #97464F #4F2D2F #28282F #204C38 #288B63 #4BDBA0`
- Claro: `#B6143F #E37A84 #F7CBCD #EBEBEE #C2E9D4 #5DBA8F #006D49`

### D3. Tipografia em duas vozes

**Decidido em 27/12/2026:** a fonte de display é a **Bricolage Grotesque**. O responsável viu as três candidatas na prancha de direção e preferiu a grotesca. Fraunces e Instrument Serif ficam descartadas.

| Voz | Fonte | Onde |
|---|---|---|
| **Display** | Bricolage Grotesque variável (eixos `opsz` 12 a 96, `wdth` 75 a 100, `wght` 200 a 800) | Título de página, de painel e de seção, valor principal da tela, título de vazio e de entrada, nome do produto |
| **Texto e dados** | IBM Plex Sans com algarismos tabulares | Corpo, rótulos, tabelas, indicadores, eixos, botões, campos |
| **Código** | IBM Plex Mono | Atalho de teclado e eixo do TradingView, como hoje |

Por que funciona com o Plex: as duas são grotescas, então a troca de voz não parece troca de produto. A Bricolage traz o que falta ao Plex em tamanho grande: contraste de traço, recortes nas junções e largura variável. O Plex continua onde ele é melhor, em número pequeno e denso.

Limites da fonte de display:

- No máximo um valor em display por tela. Os demais indicadores usam Plex Sans.
- Nunca em tabela, eixo, botão, campo, selo, rótulo ou texto corrido.
- Tamanho mínimo de 16 px.
- Valor em display só com algarismos tabulares. A tarefa 0.1 confere `tnum` no arquivo. Se faltar, o valor principal usa Plex Sans em peso 600 e a display fica só nos títulos.

A fonte é embarcada em `assets/fonts`, recortada para latim e latim estendido, com alvo de 120 KB. Os eixos são fixados em `CntTextStyles` com `FontVariation`. Nada é baixado em tempo de execução.

**Escala.** Catorze papéis em [tokens.md](tokens.md) 5. Os doze principais: O `fontSize:` à mão sai dos widgets. Especificação completa, com eixos e espaçamento entre letras, em [tokens.md](tokens.md).

| Papel | Fonte | Tamanho (celular) | Peso | Largura | Altura | Uso |
|---|---|---|---|---|---|---|
| `hero` | Display | 48 (36) | 600 | 96 | 1,02 | Valor principal da tela |
| `display` | Display | 32 (28) | 600 | 100 | 1,12 | Título de entrada e de vazio |
| `pageTitle` | Display | 24 (22) | 650 | 100 | 1,2 | Título da página e do painel |
| `sectionTitle` | Display | 17 (16) | 650 | 100 | 1,3 | Título de seção e de card |
| `kpi` | Sans | 26 (22) | 600 | — | 1,1 | Indicador |
| `kpiSm` | Sans | 20 (18) | 600 | — | 1,15 | Indicador em card interno |
| `body` | Sans | 15 (16) | 400 | — | 1,45 | Texto |
| `bodyStrong` | Sans | 15 (16) | 600 | — | 1,45 | Valor em tabela, ação |
| `label` | Sans | 13 (14) | 500 | — | 1,35 | Rótulo |
| `caption` | Sans | 12 (13) | 500 | — | 1,35 | Legenda, data, unidade. **Novo**, absorve os 71 `fontSize: 12` |
| `overline` | Sans | 11 (12) | 600 | — | 1,3 | Rótulo de grupo e marca "TOPO". Espaçamento de 0,06 em. **Novo** |
| `axis` | Sans | 11 | 500 | — | 1,2 | Eixo de gráfico |

`tableValue`, `labelSemiBold`, `micro`, `kpiValue` e `kpiValueSm` continuam existindo como apelidos durante a adoção e saem na onda 9.

**Valor monetário.** `CntAmount` desenha o símbolo e os centavos em 62% do tamanho, com `textSecondary`, alinhados pela linha de base. "R$" e ",56" ficam menores e "184.213" domina. No leitor de tela o valor é lido inteiro.

### D4. Espaço, raio e traço

**Espaço** em `CntSpace`, base 4: `2, 4, 6, 8, 12, 16, 20, 24, 32, 40, 48, 64`, com nomes `x0_5` a `x16`. Os valores 5, 7, 9, 10, 14 e 18 migram para o vizinho mais próximo. O ritmo da página fica fixo:

| Distância | Confortável | Compacta |
|---|---|---|
| Entre seções | 32 | 24 |
| Dentro do card | 20 | 16 |
| Entre título e conteúdo | 16 | 12 |
| Entre rótulo e valor | 6 | 4 |

**Raio** em `CntRadius`:

| Token | Valor | Antes | Uso |
|---|---|---|---|
| `tag` | 4 | 6 | Selo, barra de gráfico, marcador |
| `control` | 10 | 8 e 10 | Botão, campo, aba, chip |
| `panel` | 12 | 10 | Card interno, tooltip, menu |
| `card` | 16 | 14 | Card e seção |
| `overlay` | 24 | 18 | Diálogo, folha inferior, painel lateral |
| `pill` | 999 | — | Só barra de progresso e avatar |

**Traço** em `CntStroke`: `hairline` 1, `focus` 2, `chartPrimary` 2, `chartSecondary` 1,5, `icon` 1,75 e `iconActive` 2.

**Foco.** Anel de 2 px na cor `focus`, afastado 2 px do controle. O afastamento é novo e evita que o anel se confunda com a borda.

### D5. Moldura do app

- **Barra lateral e cabeçalho.** No escuro, `chrome` fica um degrau abaixo do `canvas`, para o conteúdo ganhar. No claro, o chrome passa a ser claro (`#E7E7EC`), com texto `textSecondary`.
- **Item ativo.** Sai o preenchimento violeta com gradiente. Entra fundo `primarySoft`, texto `textPrimary`, ícone `primary` e uma barra vertical de 2 px à esquerda. O botão Registrar passa a ser o único violeta cheio da tela.
- **Barra inferior.** O item ativo ganha um traço de 2 px por 16 acima do ícone, em `primary`, no lugar do fundo. É a mesma marca da barra lateral, deitada.
- **Rótulos de grupo** da barra lateral em `caption`, `textTertiary`, sem maiúsculas forçadas.

O cabeçalho usa `canvas` nos dois temas, como hoje, e só a barra lateral e a barra inferior usam `chrome`. O chrome claro é a mudança de maior impacto no tema claro. Entra na prova da onda 0 ao lado da versão atual, em grafite. Se o responsável preferir o grafite, `chrome` no claro fica em `#131318` e o restante da proposta não muda.

### D6. Profundidade só no que flutua

Cards, seções, tabelas e a moldura continuam com elevação zero e borda de 1 px.

| Nível | Componentes | Escuro | Claro |
|---|---|---|---|
| `raised` | Tooltip de gráfico, menu, seletor, aviso flutuante | `0 8 24 -6` preto 50% | `0 6 20 -4` tinta 14% mais `0 1 3` tinta 6% |
| `floating` | Painel lateral, diálogo, folha inferior, barra de comandos, calendário | `0 24 64 -16` preto 60% | `0 16 48 -12` tinta 18% mais `0 2 6` tinta 6% |

No escuro a sombra quase não aparece. A camada usa `overlay`, borda `borderStrong` e um realce interno de 1 px no topo, em branco 6%. O véu atrás do `floating` é preto 55% no escuro e tinta 28% no claro.

`BackdropFilter` continua proibido. O desfoque custa quadros no Flutter Web.

### D7. Movimento

Tokens em `CntMotion`:

| Duração | ms | Uso |
|---|---|---|
| `instant` | 90 | Hover, troca de cor |
| `fast` | 140 | Pressão, chip, foco |
| `base` | 220 | Indicador de aba, menu, tooltip |
| `slow` | 320 | Painel lateral, folha inferior, diálogo |
| `deliberate` | 480 | Entrada de gráfico, número rolando |

| Curva | Valor | Uso |
|---|---|---|
| `standard` | `cubic-bezier(0.2, 0, 0.38, 0.9)` | Movimento dentro da tela |
| `enter` | `cubic-bezier(0, 0, 0.38, 0.9)` | O que entra |
| `exit` | `cubic-bezier(0.2, 0, 1, 0.9)` | O que sai |
| `expressive` | `cubic-bezier(0.4, 0.14, 0.3, 1)` | Só nos momentos listados abaixo |

Comportamentos:

- **Abas.** O indicador desliza até a aba escolhida. O conteúdo troca sem transição.
- **Número.** `CntRollingNumber` rola dígito a dígito, para cima se subiu e para baixo se caiu. Só reage a mudança de dado na mesma tela, nunca na primeira exibição.
- **Gráfico.** A linha se revela da esquerda para a direita e as barras crescem, uma vez, na montagem. Atualização de dados não anima. A regra de `fl_chart` sem animação continua: a entrada é um recorte sobre o `RepaintBoundary`, com `duration: Duration.zero` no gráfico.
- **Camadas.** Entram com `enter` em `slow` e saem com `exit` em `base`.

**Momentos com destaque.** Só quatro: novo Topo do patrimônio, meta de independência atingida, importação concluída e primeiro registro. Cada um mostra o ponto de chegada pulsando uma vez e um aviso. Nada de confete.

Com movimento reduzido, toda duração vira zero e o número troca de uma vez.

### D8. Componentes existentes

Resumo. A especificação completa de cada um está em [componentes.md](componentes.md).

| Componente | Mudança |
|---|---|
| Botões (`CntActionStyles`) | Três tamanhos: 32, 40 e 48 de altura visual, com área de toque de 44. Hover com cor própria no lugar do véu. Estado de espera com indicador no lugar do ícone e largura estável. Realce interno de 1 px no topo do botão principal |
| `CntFieldWell`, `CntSelectField`, `CntDateField` | Borda `borderStrong`. Em foco, anel de 2 px e halo `primarySoft` de 4 px. Prefixo de moeda em `textTertiary`. Erro com ícone e texto |
| `CntUnderlineTabs`, `CntSegmentedTabs` | Indicador que desliza. No segmentado, o polegar é `card` com borda `borderSubtle` sobre trilho `elevated` |
| `CntFilterChip` | Raio `control`. Selecionado com `primarySoft` e sem borda colorida |
| `CntCardSurface` | Tons `standard`, `featured` e `inset` mantidos. `featured` troca o véu violeta por borda `primary` 32%, sem ornamento. Card dentro de card usa `inset`, sem borda |
| `CntMetric`, `CntKpiCard` | Rótulo em `label`, valor em `kpi`, legenda em `caption`. Aceita `CntAmount` e `CntDelta`. Tom `hero` novo, com valor em display |
| `CntSectionCard` | Título em `sectionTitle`, subtítulo em `caption` com `textTertiary`, ritmo da D4 |
| `CntTableHeader`, `CntDataRow` | Cabeçalho em `caption` com `textTertiary`. Linha com hover `elevated` e divisor `borderFaint`. Números à direita. Cabeçalho fixo em listas longas |
| `CntNotice` | Faixa lateral de 3 px na cor do tipo, ícone e fundo `*Soft`. Sem borda colorida inteira |
| `CntAreaSkeleton`, `CntBone` | Pulso único compartilhado, em `elevated`. Formas novas para gráfico (D10) |
| `CntEmptyPortfolioState`, `CntLoadFailure`, `CntPagedEmptyState` | Título em `display`, arte do alfinete e uma ação principal |
| `showCntRightDrawer`, `showCntAdaptivePanel`, `CntActionDialog`, menus, tooltip, calendário, aviso | Nível de profundidade da D6 e raio `overlay` ou `panel` |
| `CntAssetLogo` | Quadrado de raio `control` com contorno `borderFaint`. Monograma em `caption` com a cor da classe |
| `CntSlider` | Trilho de 3 px, polegar de 14 px com contorno `card` |
| `CntPager`, `CntBreadcrumbs`, `CntActionMenu` | Tokens novos, sem mudança de comportamento |
| `CntStartupLoader`, painel da marca na entrada | Título em `display`. `CntPinChart` fica como está |
| Barra de comandos (`lib/app/cnt_command_bar.dart`) | Nível `floating`, campo sem borda, resultado ativo em `primarySoft` |

Nenhuma assinatura pública muda nesta lista, exceto parâmetros novos e opcionais.

### D9. Componentes novos

Resumo da primeira versão. O levantamento das telas mostrou cerca de 40 padrões feitos à mão, e a lista cresceu para 37 componentes novos. A lista completa e a especificação estão em [componentes.md](componentes.md).

| Componente | Papel | Regra |
|---|---|---|
| `CntAmount` | Valor monetário com símbolo e centavos reduzidos | Respeita a máscara. Tamanhos `hero`, `kpi`, `kpiSm` e `body` |
| `CntDelta` | Variação com seta, sinal, número e cor | A seta e o sinal são o segundo sinal além da cor. Variantes texto e selo. Substitui `CntMetricChange` |
| `CntRollingNumber` | Número que rola ao mudar | Algarismos tabulares. Sem animação na primeira exibição e com movimento reduzido |
| `CntBadge` | Selo de estado tipado | Tons `neutral`, `positive`, `negative`, `warning`, `info` e `brand`. Variantes suave, contorno e ponto. `CntStatusText` passa a receber o tom, não a palavra |
| `CntProgress` | Barra de progresso e barra de peso | Altura 6, raio `pill`, marca opcional de meta. Substitui as barras feitas à mão em Risco e na Visão geral |
| `CntPinArt` | Recortes da história de `CntPinChart` | `CustomPainter` sobre a mesma série. Variantes início, queda, paciência e novo topo. Estática |
| `CntIcon` | Ícone Lucide com tamanho e traço do token | Tamanhos 14, 16, 18, 20 e 24 |
| `CntPageScaffold` | Margens, largura e ritmo da página | Aplica a D4 e os espaçamentos por largura |

Um componente novo só entra em `core` se for usado em duas telas ou mais.

### D10. Gráficos

Resumo. A gramática, cada gráfico e o contrato do TradingView estão em [graficos.md](graficos.md).

Tema próprio em `CntChartTheme`, lido por `CntChartFrame` e pelos gráficos novos.

| Elemento | Antes | Depois |
|---|---|---|
| Grade | Tracejada `[3, 4]` em `borderSubtle` | Linha cheia em `borderFaint`. Só horizontais. Linha do zero em `borderStrong` |
| Eixo | `textSecondary` 11 | `textTertiary` em `axis`. Primeiro e último rótulo sempre visíveis |
| Linha principal | 3,2 px com sombra | 2 px, cantos redondos. No escuro, brilho de 6 px a 18%. No claro, sem brilho |
| Linhas secundárias | 1,55 px | 1,5 px, com o traço próprio de cada série |
| Área | Três paradas de 32% a 2% | Duas paradas: 20% na linha e zero na base |
| Barras | Gradiente para branco | Cor cheia. Raio 4 no topo. Largura máxima 28 |
| Barras estimadas | Cor cinza | Mesma cor da série com hachura a 45 graus. Estimado deixa de se parecer com confirmado |
| Fim da linha | Ponto só na principal, rótulo só em % | Ponto de chegada na principal. Rótulo de valor em todas as séries, com afastamento automático. Quando cabem, substituem a legenda |
| Topo | Não existe | Nível do topo tracejado a partir do máximo e rótulo "Topo · valor · mês". Opcional por gráfico (`markPeak`). Com máscara, some o valor |
| Cursor | Linha com gradiente | Linha de 1 px em `textPrimary` a 22%. Ponto de raio 3,5 com halo de 6,5 em cada série, como no cursor de `CntPinChart`. Rótulo da data preso ao eixo |
| Faixa de leitura | Não existe | Ao arrastar, a área entre o início e o cursor escurece 6% e a leitura mostra a variação desde o início |
| Tooltip | Card `elevated` com raio 14 | Nível `raised`, raio `control`. Data em `caption`, séries ordenadas por valor, linha final com a variação |
| Seleção de barra | Faixa em gradiente | Barras não escolhidas a 35%. Marca de 2 px sob a barra escolhida |
| Carregando | Blocos genéricos | Esqueleto com a forma do tipo: curva, colunas ou anel |
| Vazio | Texto | Arte do alfinete pequena e o texto |
| Entrada | Nenhuma | Revelação única (D7) |

O que `CntChartFrame` já faz continua igual: teclado, leitor de tela, tabela de dados, ampliação, lacunas, máscara, escala de texto e destaque de série. Os testes `cnt_chart_integrity_test.dart` e `cnt_chart_interaction_test.dart` não mudam de expectativa, exceto onde citam cor ou traço.

**Rosca de alocação.** Anel de 12 px, pontas redondas, vão de 2 px e cor cheia sem gradiente. O centro mostra o valor em `kpi`. Abaixo de 480 px de largura, a rosca dá lugar à barra de alocação.

**Minigráfico.** Um só componente, `CntSparkline`, com linha de 1,5 px, área a 14%, ponto de chegada no fim e linha de referência opcional. `CntMicroSparkline` e `PositionSparkline` passam a usá-lo.

**Gráficos novos**, todos em `core/widgets`, com `CustomPainter` e sem pacote novo:

| Gráfico | Para quê | Onde |
|---|---|---|
| `CntAllocationBar` | Barra única de 100% com rótulos diretos | Visão geral no celular, Meus ativos |
| `CntDriftChart` | Barras para a esquerda e a direita da meta, na escala divergente sem julgamento | Desvios por classe em Risco e metas |
| `CntCorrelationMatrix` | Matriz com a escala turquesa e violeta e o número em cada célula | Correlação em Risco |
| `CntMeter` | Arco com faixas e marcador | Diversificação e progresso da independência |
| `CntTreemap` | Mapa de posições por peso, com a variação do dia | Visão geral, no lugar das listas de altas e baixas em telas largas |

Cada gráfico novo oferece a mesma tabela de dados e a mesma navegação por teclado do `CntChartFrame`.

**TradingView.** O Flutter envia um objeto `theme` na mensagem de desenho: fundo (`card`), texto (`textTertiary`), grade (`borderFaint`), cursor, alta (`positive`), baixa (`negative`), linha e área (`primary`), cores dos indicadores e tamanho de fonte. `tv_chart.html` deixa de ter cor escrita. A linha de preço atual usa o ponto de chegada. O contrato da ponte ganha um campo opcional. Sem ele, a página usa os valores atuais.

### D11. Tokens publicados

`openspec/contracts/design-tokens.json` vai a 4.0.0.

- As chaves atuais ficam, com valores novos.
- Entram `space`, `stroke`, `motion`, `elevation`, `chart`, `dataPalettes` e os papéis novos de cor e tipografia.
- `typography.displayFamily` é novo. `monoUsagePolicy` não muda.
- Um teste gera o JSON a partir do tema e compara com o arquivo. Diferença falha. Isso substitui a conferência parcial de hoje.

### D12. Rede de proteção

| Proteção | Como | Falha quando |
|---|---|---|
| Teste de imagem | `alchemist`, com as histórias do Widgetbook, em escuro, claro, alto contraste e compacta | Um pixel muda sem atualização aprovada |
| Verificador de paleta | `tool/design/palette_check.dart` | Texto abaixo de 4,5:1, marca de gráfico abaixo de 3:1, duas cores de dados vizinhas a menos de 0,09 em OKLab, ou a menos de 0,06 em simulação de deuteranopia e protanopia |
| Trava de literais | `tool/design/literals_check.cjs`, com inventário que só pode diminuir | Surge `fontSize:`, `Radius.circular(`, `Duration(milliseconds:` ou `Color(0x` novo fora de `core/theme` |
| Publicação | Teste da D11 | O JSON diverge do tema |

A trava segue o modelo do verificador de arquitetura: começa com o inventário atual e termina vazia na onda 9.

### D13b. Botão e campo como widgets

Hoje não existe `CntButton` nem `CntTextField`: as telas chamam os widgets do Material (191 botões e 45 campos) e dependem do tema. Isso impede tamanho, estado de espera e conferência automática. Passam a existir os widgets, e os do Material continuam tematizados só durante a adoção. Um verificador impede novas chamadas diretas em `features` ([padroes.md](padroes.md) 9).

*Alternativa descartada:* continuar só com o tema. Não resolve o estado de espera nem os tamanhos, e cada tela continuaria montando o seu.

### D13c. Um desenho de foco

O anel de foco é desenhado de oito formas diferentes. Passa a existir `CntFocusRing`, usado por todo controle: 2 px, afastado 2 px, na cor `focus`.

### D13d. Código sem uso

O levantamento achou oito itens sem referência fora do próprio arquivo, do catálogo ou de testes ([telas.md](telas.md), fim). Não são migrados: são removidos, depois de confirmados com o responsável.

### D13. Catálogo

O Widgetbook passa a ter quatro grupos: **Fundamentos** (cor, tipo, espaço, raio, movimento, profundidade), **Componentes**, **Gráficos** e **Padrões** (página, estados, formulário). Cada token aparece com o nome, o valor e, nas cores, o contraste. As páginas de fundamentos são geradas a partir do tema, sem tabela copiada.

### D14. Assinatura

Sete decisões tornam o produto reconhecível: a linha e o alfinete nos dados reais (distância do topo e compras marcadas), numerais de precisão, matéria (canto superelíptico, fio de 1 px, realce de topo), resposta em frase, origem à vista, duas lentes com a bancada, e voz. Especificação em [assinatura.md](assinatura.md).

### D15. Duas lentes

Uma preferência (`CntLens`: Preço ou Negócio, padrão Negócio) reordena blocos, abas e colunas. Nenhum dado some. Alternativa descartada: dois modos de app com telas diferentes, porque dobra o custo de manutenção e separa quem usa as duas cabeças. Toda peça nova usa rota e campo existentes; a lista com a origem de cada uma está em [lentes.md](lentes.md).

### D16. Viabilidade provada antes de planejar

As técnicas de desenho foram rodadas em Flutter 3.50.3 com `fl_chart` 1.3.2 antes de entrar no plano ([prova/prova.png](prova/prova.png)). A prova mudou seis pontos: Bricolage confirmada com algarismos tabulares, setas desenhadas em vez de digitadas, realce de topo por pintor, barras com previsto fora do `fl_chart`, filtro nos rótulos de borda e importação por `material_ui`. Detalhe em [viabilidade-flutter.md](viabilidade-flutter.md) 8.

## Risks / Trade-offs

| Risco | Mitigação |
|---|---|
| Fonte sem algarismos tabulares | Verificação do arquivo antes de adotar. Sem eles, o valor principal fica em Plex Sans e a display serve só a títulos |
| Mudança global quebrar testes que buscam cor ou tamanho | A onda 1 muda valores, não nomes. A onda 2 cria as imagens de referência logo depois |
| Conflito com as ondas 5 e 6 de `ux-experiencia-clara` | As ondas 0 a 7 daqui não tocam `features`, exceto o tema do TradingView |
| Peso da fonte na Web | Recorte para latim e alvo de 120 KB. Medir o tamanho do pacote antes e depois |
| Cores de dados próximas em daltonismo | Verificador com simulação, mais traço, hachura e rótulo direto como segundo sinal |
| Animação custar quadros na Web | Entrada por recorte, número rolando só no indicador visível, sem desfoque. Medir com `--profile` em 4x de lentidão |
| Sete das oito cores de classe mudarem e confundirem quem já usa | Nota de versão na primeira abertura e legenda sempre visível |

## Migration Plan

Dez ondas, uma por PR, descritas em [tasks.md](tasks.md). As ondas 1 a 7 preservam nomes e assinaturas. A onda 8 adota por tela. A onda 9 remove os apelidos.

Para voltar atrás: cada onda é um PR revertível. A onda 1 concentra os valores em `CntPalette` e `CntColors`. Reverter esse arquivo devolve a aparência anterior sem desfazer os tokens novos.

## Open Questions

1. **Fonte de display.** Resolvida em 27/12/2026: Bricolage Grotesque.
2. **Chrome no tema claro.** Decidido em 27/12/2026: chrome claro, por delegação do responsável; reversível. Para voltar ao grafite, `chrome` no claro fica em `#131318` e a coluna "Claro" de [tokens.md](tokens.md) 3.3 repete a "Escuro". As duas versões estão lado a lado em [evidencias/](evidencias/medidas.md). O painel da marca na tela de entrada continua grafite nos dois temas, porque `CntPinChart` foi desenhado para ele.
3. **Mapa de posições.** Substitui as listas de altas e baixas em telas largas ou entra como alternativa. Depende do teste de compreensão da tarefa 0.3 de `ux-experiencia-clara`.
4. **Cor por classe em daltonismo.** Resolvida: as nove cores da D2 passam no critério nos dois temas.
5. **Remoção de código sem uso.** Os oito itens listados em [telas.md](telas.md) podem estar reservados para as ondas 5 e 6 de `ux-experiencia-clara`. Confirma o responsável na tarefa 8.9.
6. **Contador da vela fora da página do gráfico.** Passar o contador e o botão de restaurar escala para o Flutter elimina o desfoque e as cores escritas na página. Se a sincronia com a vela ficar pior, o contador volta para a página, lendo as cores do tema.
7. **Regra da compra perto da máxima.** O alfinete rosa e a contagem "3 de 11" usam uma regra nova: compra no terço de cima da faixa de 52 semanas anterior à data. Aprova ou ajusta o responsável na tarefa 10.9, antes de qualquer código.
8. **Lente padrão.** Proposta: Negócio. Decide o responsável na tarefa 10.3.
9. **Pacote para a bancada.** `two_dimensional_scrollables`, do time do Flutter, é a única dependência nova. Se recusado, a bancada rola só na vertical (tarefa 10.1).
10. **Tom descontraído.** Cinco textos e os momentos do cursor, ligados por padrão e desligáveis em Conta. Confirma o responsável os textos de [assinatura.md](assinatura.md) 7.
11. **Nome da mudança.** O identificador `ds-cume` vem da direção anterior. A linguagem agora é "a linha e o alfinete". Renomear a pasta é opcional e não muda o conteúdo.
