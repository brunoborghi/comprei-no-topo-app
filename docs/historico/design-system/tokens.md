# Tokens

Especificação completa dos fundamentos. [design.md](../../../openspec/changes/archive/2026-12-28-ds-cume/design.md) explica o porquê de cada escolha. Este arquivo traz o valor exato, o nome em Dart e a chave publicada em `design-tokens.json`. O executor copia daqui. Se um valor não passar no verificador, ele registra em "Desvios" no [tasks.md](../../../openspec/changes/archive/2026-12-28-ds-cume/tasks.md) e não escolhe outro por conta própria.

Todos os valores de cor foram gerados em OKLCH e convertidos para sRGB pelo roteiro da tarefa 1.4. O contraste foi medido pela fórmula da WCAG 2.2.

## 1. Arquivos

| Arquivo | Conteúdo |
|---|---|
| `lib/core/theme/cnt_palette.dart` | Rampas primitivas. Novo |
| `lib/core/theme/cnt_theme.dart` | `CntColors`, `CntTextStyles`, `CntDensity`, `CntTheme`. Reescrito |
| `lib/core/theme/cnt_tokens.dart` | `CntSpace`, `CntRadius`, `CntStroke`, `CntMotion`, `CntElevation`, `CntSize`, `CntLayer`, `CntOpacity`. Novo |
| `lib/core/theme/cnt_chart_theme.dart` | `CntChartTheme`. Novo |
| `lib/core/theme/cnt_action_styles.dart` | Estilos de botão. Reescrito sobre os tokens |
| `lib/core/theme/app_semantic_colors.dart`, `app_typography.dart` | Removidos |
| `lib/core/theme/app_theme.dart` | `AppBreakpoints` e medidas da moldura passam para `CntSize` e `CntBreakpoint` |

Acesso em widgets: `context.cnt` (cores), `context.cntText` (tipografia), `context.cntDensity`, `context.cntChart`. Os tokens sem variação por tema (`CntSpace`, `CntRadius`, `CntStroke`, `CntSize`, `CntLayer`) são constantes estáticas. `CntMotion` é lido por `CntMotion.of(context)`, que devolve durações zeradas quando o movimento reduzido está ligado.

## 2. Rampas primitivas (`CntPalette`)

Doze passos por matiz. Widgets não leem `CntPalette`. Só `CntColors` e `CntChartTheme` leem.

Papel de cada passo nas rampas de cor: 1 a 3 fundos (repouso, hover, pressionado), 4 a 6 bordas (sutil, padrão, forte), 7 e 8 preenchimento sólido e seu hover, 9 e 10 texto e ícone sobre superfície e seu hover, 11 e 12 tons claros (escuro) ou escuros (claro) para texto sobre o preenchimento suave.

Na rampa `neutral` os passos têm nome próprio. Escuro: 1 `chrome`, 2 `fieldWell`, 3 `canvas`, 4 `surface`, 5 `card`, 6 `elevated`, 7 `overlay`, 8 borda sólida, 9 texto desabilitado, 10 `textTertiary`, 11 `textSecondary`, 12 `textPrimary`. Claro: 1 `fieldWell`, 2 `canvas`, 3 `elevated`, 4 `chrome`, 5 e 6 bordas sólidas, 7 texto desabilitado, 8 `data.outros`, 9 `textTertiary`, 10 `textSecondary`, 11 reserva, 12 `textPrimary`. Branco puro (`#FFFFFF`) é `card`, `surface` e `overlay` no claro.

| Rampa | Tema | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `neutral` | Escuro | `#08080B` | `#0B0B0E` | `#0E0E12` | `#131318` | `#19191E` | `#212127` | `#28282F` | `#3C3C44` | `#62626B` | `#91919B` | `#B9BAC2` | `#F1F1F4` |
| `neutral` | Claro | `#FAFAFC` | `#F5F5F8` | `#F0F0F3` | `#E7E7EC` | `#DDDDE3` | `#D0D0D6` | `#B6B7BE` | `#919199` | `#6D6E77` | `#54545E` | `#34343D` | `#1A1A21` |
| `violet` (293°) | Escuro | `#171225` | `#1E1832` | `#281F44` | `#332656` | `#40316B` | `#54408B` | `#7B3AEC` | `#8852F7` | `#AF97FF` | `#C6B9FE` | `#DFD8FE` | `#EFECFE` |
| `violet` | Claro | `#FAF9FE` | `#F4F3FE` | `#EBE8FF` | `#E0DAFF` | `#D4CAFE` | `#C0B0FE` | `#6725CC` | `#5D0FBE` | `#5D25B8` | `#4B089C` | `#401384` | `#270D52` |
| `green` (162°) | Escuro | `#041B11` | `#012416` | `#002F1D` | `#003B25` | `#004A30` | `#015F3F` | `#00865B` | `#049B6A` | `#4BDBA0` | `#93EEC2` | `#B7EDD0` | `#DCF6E8` |
| `green` | Claro | `#F5FCF8` | `#EAF9F0` | `#D8F3E4` | `#C3EBD6` | `#AAE1C5` | `#84D1AB` | `#00764F` | `#036946` | `#006D49` | `#015F3F` | `#01432C` | `#002A19` |
| `rose` (15°) | Escuro | `#260D10` | `#321014` | `#44131A` | `#561621` | `#6B1D2A` | `#8A2537` | `#CB304F` | `#D14059` | `#FF7686` | `#FE9FA6` | `#FED1D3` | `#FEE9E9` |
| `rose` | Claro | `#FFF8F8` | `#FEF1F1` | `#FEE4E5` | `#FED3D5` | `#FEC0C3` | `#FE9FA6` | `#C01242` | `#AF0039` | `#B6143F` | `#970030` | `#6D0020` | `#470011` |
| `amber` (85°) | Escuro | `#1E1402` | `#271B00` | `#332400` | `#3F2D00` | `#4F3900` | `#664B00` | `#C79608` | `#D7A629` | `#F7C243` | `#FEE1A4` | `#F3DBAB` | `#F9EDD6` |
| `amber` | Claro | `#FDFAF3` | `#FAF4E6` | `#F6EAD2` | `#EFDEBA` | `#E8D09F` | `#D9B976` | `#957000` | `#8C6802` | `#795A00` | `#6D5001` | `#483400` | `#2D1F00` |
| `sky` (235°) | Escuro | `#061823` | `#04202E` | `#002A3F` | `#00354C` | `#00435F` | `#03577A` | `#037EAF` | `#028EC5` | `#55C4FE` | `#9DDAFE` | `#BBE5FF` | `#DEF2FE` |
| `sky` | Claro | `#F5FBFF` | `#EAF7FF` | `#D7EFFF` | `#C0E6FD` | `#A6DBFA` | `#7FC8F2` | `#006C97` | `#006086` | `#00668E` | `#03577A` | `#003D58` | `#002538` |
| `teal` (180°) | Escuro | `#011B17` | `#00231E` | `#002E27` | `#013931` | `#00483E` | `#005D51` | `#028575` | `#1D9785` | `#2BDAC1` | `#89EDDA` | `#B1ECDF` | `#DAF6EF` |
| `teal` | Claro | `#F4FCFA` | `#E7F9F5` | `#D4F3EC` | `#BCEBE1` | `#9FE2D4` | `#72D2C0` | `#046D5F` | `#006154` | `#046D5F` | `#01574C` | `#004239` | `#002822` |
| `blue` (255°) | Escuro | `#0F1720` | `#131E2B` | `#18273A` | `#1E3149` | `#273E5C` | `#335177` | `#2D74CA` | `#4284D6` | `#93BEF5` | `#B9D7FE` | `#CCE0F9` | `#E6EFFC` |
| `blue` | Claro | `#F7FAFE` | `#EEF5FF` | `#DFEDFF` | `#CBE2FF` | `#B5D5FF` | `#91C1FE` | `#1762B6` | `#0256A9` | `#2E69B2` | `#1C5598` | `#07376C` | `#052143` |
| `cyan` (215°) | Escuro | `#04191E` | `#012128` | `#002C35` | `#013741` | `#004552` | `#005A6A` | `#0389A0` | `#1F99B0` | `#6EE4FF` | `#BFF2FF` | `#B6E8F5` | `#DCF3FA` |
| `cyan` | Claro | `#F4FCFE` | `#E7F8FC` | `#D4F1F9` | `#BCE9F4` | `#A0DEEE` | `#75CDE2` | `#00768A` | `#03697B` | `#08899F` | `#047386` | `#003F4B` | `#00272F` |
| `magenta` (335°) | Escuro | `#1F111C` | `#281524` | `#371B31` | `#45223E` | `#562C4D` | `#703965` | `#AD459B` | `#BC58A9` | `#D789C6` | `#E5ACD8` | `#F6D1ED` | `#FBE8F6` |
| `magenta` | Claro | `#FEF8FD` | `#FFEFFB` | `#FFE1F7` | `#FECFF3` | `#FEB9EE` | `#F897E4` | `#9F268D` | `#921581` | `#A0258D` | `#860D76` | `#620056` | `#3D0335` |
| `orange` (50°) | Escuro | `#231006` | `#2F1505` | `#401A02` | `#502100` | `#632A00` | `#7F3800` | `#C85D02` | `#D66F2A` | `#FC9252` | `#FFB891` | `#FFD4BD` | `#FEEADF` |
| `orange` | Claro | `#FEF9F6` | `#FEF2EB` | `#FFE5D8` | `#FFD6C0` | `#FEC4A4` | `#FCA675` | `#B65400` | `#A54B00` | `#BA5702` | `#9C4700` | `#5C2600` | `#3A1500` |
| `yellow` (90°) | Escuro | `#1D1500` | `#261B00` | `#312500` | `#3D2E00` | `#4C3B00` | `#634D00` | `#C09910` | `#CFA939` | `#F8C829` | `#FFE6A3` | `#F1DDA6` | `#F8EED4` |
| `yellow` | Claro | `#FDFAF1` | `#FBF4E2` | `#F7EBCA` | `#F1DEAD` | `#EAD08B` | `#DDBA56` | `#9C7C03` | `#8E7002` | `#AB8704` | `#927302` | `#463600` | `#2B2000` |
| `lime` (128°) | Escuro | `#13180C` | `#18200F` | `#202A12` | `#283517` | `#33431D` | `#435827` | `#658732` | `#759647` | `#B2D18C` | `#D1E8B6` | `#D6E4C6` | `#EAF1E2` |
| `lime` | Claro | `#F9FBF6` | `#F2F6EC` | `#E6EFDD` | `#D8E5CA` | `#C9DAB5` | `#B1C797` | `#567428` | `#4B691A` | `#657F43` | `#526A32` | `#2D3F11` | `#1B260A` |

Texto sobre o preenchimento sólido (passo 7): branco em `violet`, `rose`, `magenta`, `blue`, `green`, `teal`, `sky`. Tinta `#0E0E12` em `amber`, `yellow`, `cyan`, `orange` e `lime` no escuro e em `yellow` no claro. O verificador confere 4,5:1 em cada par usado.

## 3. Cores semânticas (`CntColors`)

Campos novos marcados com **N**. Campos removidos no fim.

### 3.1 Superfície, texto e borda

| Campo | Escuro | Claro | Uso |
|---|---|---|---|
| `chrome` | `#08080B` | `#E7E7EC` | Barra lateral, barra inferior |
| `fieldWell` | `#0B0B0E` | `#FAFAFC` | Fundo de campo |
| `canvas` | `#0E0E12` | `#F5F5F8` | Fundo da página e do cabeçalho |
| `surface` | `#131318` | `#FFFFFF` | Faixa agrupadora |
| `card` | `#19191E` | `#FFFFFF` | Card e seção |
| `elevated` | `#212127` | `#F0F0F3` | Card interno, trilho de barra, linha em hover |
| `overlay` **N** | `#28282F` | `#FFFFFF` | Camada flutuante |
| `scrim` **N** | preto 55% | tinta 28% | Véu atrás de camada |
| `textPrimary` | `#F1F1F4` | `#1A1A21` | Valor e título |
| `textSecondary` | `#B9BAC2` | `#54545E` | Rótulo e apoio |
| `textTertiary` **N** | `#91919B` | `#6D6E77` | Data, unidade, eixo |
| `textDisabled` **N** | `#62626B` | `#B6B7BE` | Controle desabilitado. Isento de contraste |
| `textOnPrimary` | `#FFFFFF` | `#FFFFFF` | Texto no botão principal |
| `borderFaint` **N** | branco 7% | tinta 8% | Divisor interno, grade |
| `borderSubtle` | branco 12% | tinta 14% | Contorno de card |
| `borderStrong` | branco 22% | tinta 26% | Contorno de campo e camada |
| `borderControl` **N** | branco 34% | tinta 48% | Controle que precisa de 3:1, trilho do deslizante, contorno da barra de progresso |
| `hover` **N** | branco 5% | tinta 4% | Véu de hover em linha e item |
| `pressed` **N** | branco 9% | tinta 8% | Véu de pressão, fundo do selo e do contador neutros |

"Tinta" é `#1A1A21`. O `chrome` claro mudou de `#EFF0F4` para `#E7E7EC` (passo 4) para se separar do `canvas` sem depender só de borda.

Contraste medido (texto sobre `card`): primário 15,5 e 17,3. Secundário 9,1 e 7,5. Terciário 5,6 e 5,1. `textTertiary` sobre `elevated` no claro dá 4,45: nessa superfície usa-se `textSecondary`.

### 3.2 Marca e significado

| Campo | Escuro | Claro | Rampa |
|---|---|---|---|
| `primary` | `#AF97FF` | `#5D25B8` | violet 9 |
| `primaryHover` | `#C6B9FE` | `#4B089C` | violet 10 |
| `primaryButtonBg` | `#7B3AEC` | `#6725CC` | violet 7 |
| `primaryButtonHover` **N** | `#8852F7` | `#5D0FBE` | violet 8 |
| `primaryButtonPressed` **N** | `#6A2FD0` | `#4B089C` | — |
| `primarySoft` | primary 14% | primary 9% | |
| `primarySoftHover` **N** | primary 20% | primary 14% | |
| `primaryBorder` **N** | primary 32% | primary 32% | Borda do card em destaque |
| `pin` **N** | `#FF7686` | `#B6143F` | Alfinete de compra perto da máxima. Sobre o chrome, sempre o valor do tema escuro |
| `pinHalo` **N** | pin 18% | pin 18% | Halo do alfinete |
| `topLevel` **N** | texto 24% | tinta 30% | Nível do topo tracejado |
| `positive` | `#4BDBA0` | `#006D49` | green 9 |
| `positiveSoft` | 14% | 9% | |
| `negative` | `#FF7686` | `#B6143F` | rose 9 |
| `negativeSoft` | 14% | 9% | |
| `dangerButtonBg` **N** | `#CB304F` | `#C01242` | rose 7 |
| `dangerButtonHover` **N** | `#D14059` | `#AF0039` | rose 8 |
| `dangerButtonPressed` **N** | `#BF2E4B` | `#970030` | — no escuro, rose 10 no claro. Um passo de 0,05 em luminosidade abaixo do hover. Vale também em alto contraste |
| `warning` | `#F7C243` | `#795A00` | amber 9 |
| `warningSoft` | 14% | 10% | |
| `info` | `#55C4FE` | `#00668E` | sky 9 |
| `infoSoft` | 14% | 9% | |
| `focus` | `#C6B9FE` | `#5D25B8` | |
| `focusOnChrome` **N** | `#C6B9FE` | `#5D25B8` | Substitui `chromeAccent` no anel |
| `selection` **N** | primary 28% | primary 20% | Seleção de texto |

**Logotipo.** `CntBrandMark` lê `primary`, `pin` e `textTertiary` do tema e não tem cor própria. `brandGradStart`, `brandGradEnd` e `brandPeakDot`, do logotipo anterior, foram removidos. As cores dos arquivos que ficam fora do app estão em [marca/README.md](../../design-system/marca/README.md).

### 3.3 Moldura

| Campo | Escuro | Claro |
|---|---|---|
| `chromeText` | `#F1F1F4` | `#1A1A21` |
| `chromeMuted` | `#B9BAC2` | `#54545E` |
| `chromeFaint` **N** | `#91919B` | `#666770` |
| `chromeBorder` | branco 7% | tinta 10% |
| `chromeActiveBg` **N** | primary 14% | primary 10% |
| `chromeActiveBar` **N** | `#AF97FF` | `#5D25B8` |
| `chromeElevated` | `#131318` | `#F5F5F8` |

Se a decisão da onda 0 for manter o chrome grafite no claro, a coluna "Claro" desta tabela repete a coluna "Escuro" e `chrome` no claro fica `#131318`.

Removidos: `chromeButtonBg`, `chromeAccent`, `_menuGradient` (o gradiente da barra lateral) e `tvIndicatorDotColors` (substituído por `CntChartTheme.indicators`).

### 3.4 Alto contraste

Mesma estrutura, com estas trocas:

| Campo | Escuro AC | Claro AC |
|---|---|---|
| `textSecondary`, `textTertiary` | `#E4E4E9` | `#2A2A32` |
| `borderFaint`, `borderSubtle` | branco 34% | tinta 46% |
| `borderStrong`, `borderControl` | branco 60% | tinta 72% |
| `primary` | `#C6B9FE` | `#4B089C` |
| `positive` / `negative` | `#93EEC2` / `#FE9FA6` | `#015F3F` / `#970030` |
| `warning` / `info` | sem troca | `#715400` / `#005E85` |
| Fundos suaves | 22% | 16% |
| Hachura e traço | sempre ligados em gráficos | idem |

### 3.5 Travessia

Só a página Travessia e o cabeçalho sobre ela usam estas cores, por `CntJourneyScope` e `CntStage`. Os campos fora da tabela seguem o tema.

| Esquema | Fundo | Card | Uso |
|---|---|---|---|
| `journeyDark` | violeta escuro 2 | violeta escuro 3 | Página no tema escuro |
| `journeyLight` | violeta claro 4 | branco | Página no tema claro |
| `stage` | gradiente `stageGround`: violeta claro 12, 10 e 7 | violeta claro 11 | Palco, igual nos dois temas. `primary` é branco |

`CntColors.journey` escolhe o esquema da página e, em alto contraste, devolve o próprio tema. `palette_check_test.dart` confere o contraste dos três esquemas, e o do palco em cada parada do gradiente.

## 4. Cor dos dados

### 4.1 Classes de ativo (`CntColors.assetClass`)

Ordem fixa de atribuição. Os valores passam no verificador: distância mínima em OKLab de 0,10 entre quaisquer duas (limite 0,09) e de 0,064 em simulação de protanopia e deuteranopia (limite 0,06), nos dois temas. Todas têm 3:1 ou mais sobre `card`.

| # | Classe | Escuro | Claro | Rampa | Traço em linha | Padrão em área |
|---|---|---|---|---|---|---|
| 1 | Ações BR | `#AF97FF` | `#5D25B8` | violet | cheio | cheio |
| 2 | FIIs | `#2BDAC1` | `#056D5F` | teal | 6-3 | diagonal 45° |
| 3 | Stocks EUA | `#93BEF5` | `#3069B2` | blue | 2-3 | pontos |
| 4 | BDRs | `#6EE4FF` | `#487C8E` | cyan | 8-3-2-3 | diagonal 135° |
| 5 | ETFs | `#D789C6` | `#9D268C` | magenta | 4-2 | horizontal |
| 6 | Cripto | `#FC9252` | `#B24B02` | orange | 10-4 | xadrez |
| 7 | Tesouro | `#F8C829` | `#AB8704` | yellow | 1-3 | vertical |
| 8 | Renda Fixa | `#B2D18C` | `#5E7F50` | lime | 6-2-2-2 | cruzado |
| 9 | Previdência e outros | `#91919B` | `#8F9098` | neutral | 3-3 | sem padrão |
| 10 | Fundos Listados | `#B07A10` | `#5C3A00` | bronze, sem rampa | 5-2-1-2 | losango |

O traço e o padrão são o segundo sinal. Aparecem sempre em alto contraste e sempre que duas classes vizinhas num gráfico tiverem distância abaixo de 0,12. A legenda mostra o mesmo traço ou padrão da marca.

Em barras empilhadas e na rosca, a ordem de empilhamento é a da tabela e existe um vão de 2 px na cor da superfície entre fatias.

### 4.2 Referências de mercado (`CntColors.benchmark`)

| Série | Escuro | Claro | Traço |
|---|---|---|---|
| Carteira | `primary` | `primary` | cheio, 2 px |
| CDI | `#2BDAC1` | `#056D5F` | 6-3 |
| IPCA | `#F8C829` | `#AB8704` | 1-3 |
| IBOV | `#FC9252` | `#B24B02` | 10-4 |
| IFIX | `#D789C6` | `#9D268C` | 4-2 |
| IDIV | `#B2D18C` | `#5E7F50` | 5-2-1-2 |
| SMLL | `#6EE4FF` | `#487C8E` | 12-2 |
| S&P 500 | `#93BEF5` | `#3069B2` | 2-3 |
| Nasdaq | `textSecondary` | `textSecondary` | 3-3 |
| Dow Jones | `textSecondary` | `textSecondary` | 8-3-2-3 |
| FTSE 100 | `textSecondary` | `textSecondary` | 6-2-2-2 |
| Nikkei 225 | `textSecondary` | `textSecondary` | 2-4 |
| DAX | `textSecondary` | `textSecondary` | 8-6 |
| Total investido | `textTertiary` | `textTertiary` | 6-4 |

No máximo quatro séries coloridas por gráfico. A quinta em diante usa `textSecondary` com traço próprio.

### 4.3 Escalas

| Escala | Uso | Escuro (do menor para o maior) | Claro |
|---|---|---|---|
| `sequential` | Proventos por mês, peso | `#252036 #3A3059 #534381 #705AAF #8E73E0 #AF97FF #D2C9FE` | `#EFECFF #D8D1FC #BCB0F0 #9E8CDF #7F65CA #633CB4 #480099` |
| `diverging` | Correlação, desvio da meta | `#4CD7C8 #38988D #305C56 #2D2D34 #584987 #8667DB #BAA8FE` | `#005A52 #26998E #9ED8CF #EBEBEE #CCC3F5 #9176E3 #581CB1` |
| `gainLoss` | Variação no mapa de posições | `#FF7686 #97464F #4F2D2F #28282F #204C38 #288B63 #4BDBA0` | `#B6143F #E37A84 #F7CBCD #EBEBEE #C2E9D4 #5DBA8F #006D49` |

Texto sobre uma célula: `textPrimary` se der 4,5:1, senão a tinta oposta. A função é `CntChartTheme.inkOn(Color)`. Com valores ocultos, a célula de dinheiro ou quantidade usa `elevated`. A célula de percentual, como a correlação, o desvio da meta e a variação, mantém a cor e o número.

`heatLevels` (cinco níveis) é removido. Os mapas passam a ler `sequential`.

### 4.4 Indicadores do gráfico de preço

Usados pelo TradingView e pelos pontos da legenda, que hoje divergem entre si.

| Indicador | Escuro | Claro |
|---|---|---|
| Alta / baixa | `positive` / `negative` | idem |
| Volume | alta e baixa a 34% | idem |
| EMA 9 | `#6EE4FF` | `#2C8396` |
| EMA 21 | `#F8C829` | `#AB8704` |
| SMA 50 | `#AF97FF` | `#5D25B8` |
| SMA 200 | `#D789C6` | `#9D268C` |
| Bollinger | `#93BEF5` 65% e 45% | `#3069B2` 65% e 45% |
| RSI | `#AF97FF`, faixas 70 e 30 em `negative` e `positive` a 45% | idem |
| MACD / sinal | `#6EE4FF` / `#F8C829`, histograma em alta e baixa a 55% | idem |
| Linha horizontal | `#F8C829` | `#AB8704` |
| Linha de tendência | `#6EE4FF` | `#2C8396` |

### 4.5 Fundo da entrada (`CntAurora`)

Só a cena da entrada usa. As cores são iguais nos dois temas, porque a cena é a mesma. O céu é interpolado entre os pontos, pela posição do caminhante na linha.

| Posição | Alto | Horizonte |
|---|---|---|
| 0 | `#140C2A` | `#53308A` |
| 0,34 | `#1D0F33` | `#A04474` |
| 0,56 | `#040406` | `#0F0F1B` |
| 0,73 | `#0B0B20` | `#2A2F6A` |
| 1 | `#221851` | `#E07C5C` |

| Token | Valor |
|---|---|
| `sunDisc` | `#FFECC8` |
| `sunGlow` | `#FFD696` a 75%, no centro do clarão do sol |
| `sunRim` | `#F78C6E` a 40%, a um quarto do raio |
| `euphoriaGlow` | `#FF76B4` a 28% |

## 5. Tipografia (`CntTextStyles`)

Famílias: `BricolageGrotesque` (display, variável) e `IBMPlexSans` (texto e dados). `IBMPlexMono` só no atalho de teclado e no eixo do TradingView.

Todo estilo de texto e dados leva `FontFeature.tabularFigures()` e `FontFeature.liningFigures()`. Os estilos de display levam os mesmos recursos se a tarefa 0.1 confirmar que o arquivo os tem.

| Campo | Família | Tamanho | Celular | Peso | Eixos | Altura | Entreletra | Cor padrão |
|---|---|---|---|---|---|---|---|---|
| `posterXl` | Display | 208 | 120 | 800 | `opsz` 96, `wdth` 100 | 0,92 | −0,045 em | `textPrimary` |
| `poster` | Display | 80 | 56 | 800 | `opsz` 80, `wdth` 100 | 0,94 | −0,04 em | `textPrimary` |
| `posterSm` | Display | 60 | 44 | 700 | `opsz` 60, `wdth` 100 | 1,02 | −0,025 em | `textPrimary` |
| `lead` | Display | 26 | 22 | 500 | `opsz` 26, `wdth` 100 | 1,25 | −0,01 em | `textPrimary` |
| `figure` | Display | 28 | 24 | 700 | `opsz` 28, `wdth` 100 | 1,1 | −0,02 em | `textPrimary` |
| `heading` | Display | 20 | 18 | 600 | `opsz` 20, `wdth` 100 | 1,3 | −0,01 em | `textPrimary` |
| `hero` | Display | 48 | 36 | 600 | `opsz` 48, `wdth` 96 | 1,02 | −0,02 em | `textPrimary` |
| `display` | Display | 32 | 28 | 600 | `opsz` 32, `wdth` 100 | 1,12 | −0,015 em | `textPrimary` |
| `pageTitle` | Display | 24 | 22 | 650 | `opsz` 24, `wdth` 100 | 1,2 | −0,01 em | `textPrimary` |
| `sectionTitle` | Display | 17 | 16 | 650 | `opsz` 17, `wdth` 100 | 1,3 | 0 | `textPrimary` |
| `kpi` | Sans | 26 | 22 | 600 | — | 1,1 | −0,01 em | `textPrimary` |
| `kpiSm` | Sans | 20 | 18 | 600 | — | 1,15 | 0 | `textPrimary` |
| `body` | Sans | 15 | 16 | 400 | — | 1,45 | 0 | `textPrimary` |
| `bodyStrong` | Sans | 15 | 16 | 600 | — | 1,45 | 0 | `textPrimary` |
| `label` | Sans | 13 | 14 | 500 | — | 1,35 | 0 | `textSecondary` |
| `labelStrong` | Sans | 13 | 14 | 600 | — | 1,35 | 0 | `textPrimary` |
| `caption` | Sans | 12 | 13 | 500 | — | 1,35 | 0,005 em | `textTertiary` |
| `overline` | Sans | 12 | 12 | 600 | — | 1,3 | 0,06 em | `textTertiary` |
| `command` | Sans | 17 | 17 | 400 | — | 1,45 | 0 | `textPrimary` |
| `axis` | Sans | 11 | 11 | 500 | — | 1,2 | 0 | `textTertiary` |
| `kbd` | Mono | 11 | 11 | 500 | — | 1,2 | 0 | `textSecondary` |

"Celular" vale abaixo de 768 px. O corpo cresce no celular porque a leitura é mais distante e o piso de 16 px evita o zoom automático em campos no iOS.

Sobre `elevated`, `caption` e qualquer outro texto em `textTertiary` (`overline`, `axis`, data, unidade) usam `textSecondary`: no tema claro `textTertiary` dá só 4,45:1 nessa superfície. A regra vale nos quatro temas, para o mesmo componente não mudar de papel entre eles.

Densidade compacta: `body`, `bodyStrong` e `label` perdem 1 px. Os demais não mudam.

Escala de texto do sistema: aplicada pelo Flutter até 200%. `hero`, `display` e os cartazes têm teto de 130%, para o valor principal não quebrar em três linhas. O teste `a11y_text_scale_floor_test.dart` continua valendo.

Apelidos mantidos até a onda 9: `kpiValue` → `kpi`, `kpiValueSm` → `kpiSm`, `tableValue` → `bodyStrong`, `bodySemiBold` → `bodyStrong`, `labelSemiBold` → `labelStrong`, `micro` → `caption`. `CntTheme.monoNum` é removido: os dois usos em `market_indices_and_news_row.dart` passam a `bodyStrong`.

Carregamento das fontes: declaradas em `pubspec.yaml`. `google_fonts` sai das dependências se nenhum outro uso restar (conferir na tarefa 1.6).

## 6. Espaço (`CntSpace`)

| Nome | Valor | Uso típico |
|---|---|---|
| `x0_5` | 2 | Entre ícone e contador, ajuste óptico |
| `x1` | 4 | Entre rótulo e valor na densidade compacta |
| `x1_5` | 6 | Entre rótulo e valor |
| `x2` | 8 | Entre ícone e texto, entre chips |
| `x3` | 12 | Entre campos relacionados, preenchimento de controle |
| `x4` | 16 | Preenchimento de card compacto, margem da página no celular |
| `x5` | 20 | Preenchimento de card |
| `x6` | 24 | Margem da página, entre cards |
| `x8` | 32 | Entre seções |
| `x10` | 40 | Entre grupos de seções |
| `x12` | 48 | Respiro de vazio |
| `x16` | 64 | Topo de tela de entrada |

Migração dos valores fora da escala encontrados no código: 3 → 2 ou 4, 5 → 4 ou 6, 7 → 6 ou 8, 9 → 8, 10 → 8 ou 12, 11 → 12, 13 → 12, 14 → 12 ou 16, 15 → 16, 18 → 16 ou 20, 22 → 24, 26 → 24, 28 → 32. Na dúvida entre dois vizinhos, o executor escolhe o menor dentro de um componente e o maior entre componentes.

`CntDensity` passa a ser expresso em tokens:

| Campo | Confortável | Compacta |
|---|---|---|
| `cardPadding` | `x5` (20) | `x4` (16) |
| `sectionGap` | `x8` (32) | `x6` (24) |
| `titleGap` | `x4` (16) | `x3` (12) |
| `labelGap` | `x1_5` (6) | `x1` (4) |
| `rowMinHeight` | 52 | 44 |
| `listGap` | `x3` (12) | `x2` (8) |
| `controlHeight` | 40 | 36 |

## 7. Raio (`CntRadius`)

| Nome | Valor | Antes | Uso |
|---|---|---|---|
| `tag` | 4 | 6 | Selo, barra de gráfico, tecla, célula de mapa |
| `control` | 10 | 8 e 10 | Botão, campo, aba, chip, item de menu, tooltip, logo de ativo |
| `panel` | 12 | 10 | Card interno, menu, aviso |
| `card` | 16 | 14 | Card e seção |
| `overlay` | 24 | 18 | Diálogo, folha inferior, painel lateral, barra de comandos |
| `pill` | 999 | — | Barra de progresso, avatar, ponto |

Raio interno = raio externo menos o preenchimento, com piso em `tag`. Um controle de raio 10 dentro de um trilho de raio 12 com preenchimento 2 fica correto. Os raios 5, 9, 14, 18 e 20 escritos à mão migram para o token do componente.

## 8. Traço (`CntStroke`)

| Nome | Valor | Uso |
|---|---|---|
| `hairline` | 1 | Borda, divisor, grade |
| `emphasis` | 1,5 | Borda de erro, linha secundária de gráfico |
| `focus` | 2 | Anel de foco, barra do item ativo, linha principal |
| `icon` | 1,75 | Traço dos ícones Lucide |
| `iconActive` | 2 | Ícone do item ativo |
| `focusOffset` | 2 | Afastamento do anel de foco |

## 9. Tamanhos (`CntSize`)

| Nome | Valor | Uso |
|---|---|---|
| `touch` | 44 | Alvo mínimo de toque |
| `controlSm` / `controlMd` / `controlLg` | 32 / 40 / 48 | Altura visual de botão e campo |
| `iconXs` … `iconXl` | 14, 16, 18, 20, 24 | Ícones. Os tamanhos 11, 12, 13, 15, 17, 19, 21 e 22 em uso migram para o vizinho |
| `logoSm` / `logoMd` / `logoLg` | 24 / 32 / 44 | Logo de ativo |
| `avatarSm` / `avatarMd` | 28 / 36 | Avatar |
| `dot` | 8 | Ponto de legenda e de estado |
| `pin` / `pinHalo` / `endDot` | 10 / 22 / 9 | Alfinete, seu halo e o ponto de chegada (diâmetros) |
| `progress` | 6 | Altura da barra de progresso |
| `sidebar` / `sidebarRail` | 252 / 76 | Barra lateral |
| `header` / `headerMobile` | 64 / 56 | Cabeçalho |
| `bottomBar` | 64 | Barra inferior |
| `drawerMin` / `drawerMax` | 560 / 960 | Painel lateral, 50% da janela |
| `dialog` / `dialogWide` | 440 / 580 | Diálogo e barra de comandos |
| `readingMax` | 680 | Largura máxima da leitura longa |

Pontos de quebra (`CntBreakpoint`): `compact` < 600, `medium` 600 a 767, `tablet` 768 a 1199, `desktop` 1200 a 1440, `wide` > 1440. Os limiares por componente que dividem a largura pela escala de texto continuam: são comportamento, não token.

## 10. Profundidade (`CntElevation`)

| Nível | Componentes | Sombra no escuro | Sombra no claro | Superfície | Borda |
|---|---|---|---|---|---|
| `flat` | Card, seção, tabela, moldura | nenhuma | nenhuma | `card` | `borderSubtle` |
| `raised` | Tooltip, menu, seletor, aviso flutuante, sugestões de busca | `0 8 24 -6` preto 50% | `0 6 20 -4` tinta 14% + `0 1 3 0` tinta 6% | `overlay` | `borderStrong` |
| `floating` | Painel lateral, diálogo, folha inferior, barra de comandos, calendário | `0 24 64 -16` preto 60% | `0 16 48 -12` tinta 18% + `0 2 6 0` tinta 6% | `overlay` | `borderStrong` |

No escuro, as camadas `raised` e `floating` têm um realce interno de 1 px no topo em branco 6%. `CntElevation.decoration(level, radius)` devolve o `BoxDecoration` completo. `BackdropFilter` continua proibido.

Ordem de camadas (`CntLayer`): conteúdo 0, cabeçalho fixo 10, moldura 20, sugestões e menus 30, painel lateral 40, diálogo 50, aviso flutuante 60, barra de progresso do topo 70.

## 11. Movimento (`CntMotion`)

| Duração | ms | Uso |
|---|---|---|
| `instant` | 90 | Hover, troca de cor |
| `fast` | 140 | Pressão, chip, foco, interruptor |
| `base` | 220 | Indicador de aba, menu, tooltip, diálogo, sanfona, cada algarismo que rola (com `digitStep`, 20 ms entre eles) |
| `slow` | 320 | Painel lateral, folha inferior, largura da barra lateral |
| `deliberate` | 480 | Entrada de gráfico e de barra de progresso |
| `ripple` | 600 | Onda única do ponto de chegada num novo topo |
| `story` | 2600 | Revelação completa de `CntPinChart` |
| `skeleton` | 1600 | Ciclo do esqueleto |

| Curva | Valor | Uso |
|---|---|---|
| `standard` | `Cubic(0.2, 0, 0.38, 0.9)` | Movimento dentro da tela |
| `enter` | `Cubic(0, 0, 0.38, 0.9)` | O que entra, inclusive a opacidade |
| `exit` | `Cubic(0.2, 0, 1, 0.9)` | O que sai, inclusive o realce do número e a onda ao se apagarem |
| `expressive` | `Cubic(0.4, 0.14, 0.3, 1)` | Momentos de destaque e número rolando |

Migração das durações em uso: 140 → `fast`. 160, 180, 200, 220 e 260 → `base`. 280 → `slow`. 420 → `deliberate`. 1200 (marca) fica como está: é a animação do logotipo. 4800 (esqueleto) → `skeleton`. A barra do topo mantém o ciclo próprio de 1500. 300, 350 e 380 são espera de digitação e de tooltip e viram `CntMotion.debounce` (300) e `CntMotion.tooltipWait` (380). A busca de ativos do Mercado fica fora: `market_search_bloc` espera 350 ms antes de consultar a rede.

Opacidades (`CntOpacity`): `disabled` 0,4, `dimmed` 0,35 (barras não escolhidas), `hatch` 0,5, `areaTop` 0,20, `areaTopLight` 0,14, `glow` 0,18.

## 12. Tema dos gráficos (`CntChartTheme`)

| Campo | Valor |
|---|---|
| `grid` | `borderFaint`, 1 px, cheia, só horizontal |
| `zeroLine` | `borderStrong`, 1 px |
| `axisText` | `axis` em `textTertiary` |
| `axisGap` | 8 entre eixo e área de desenho |
| `linePrimary` | 2 px, junções e pontas redondas |
| `lineSecondary` | 1,5 px, com o traço da série |
| `glow` | 6 px de desfoque a 18% no escuro. Nenhum no claro |
| `areaTop` / `areaBottom` | 20% e 0% (14% e 0% no claro) |
| `barRadius` | 4 no topo |
| `barMaxWidth` | 28 |
| `barGapRatio` | 0,42 da faixa |
| `stackGap` | 2 px na cor da superfície |
| `hatch` | Linhas a 45°, 1 px, passo 5, cor da série a 50% sobre a série a 16% |
| `cursor` | 1 px em `borderStrong` |
| `readBand` | tinta ou branco a 6% entre o início e o cursor |
| `endLabel` | `caption` em peso 600, cor da série, afastamento mínimo de 14 px entre rótulos |
| `topLabel` | `overline` para "TOPO" e `caption` para o valor |
| `tooltip` | `CntElevation.raised`, raio `control`, preenchimento 12, largura de 180 a 280 |
| `donutStroke` | 12, vão de 2, pontas redondas |
| `sparkStroke` | 1,5 |
| `heightCompact`, `heightMedium`, `heightWide` | 210 abaixo de 420 px de área, 260 até 719 e 320 a partir de 720. Com texto a 200%, 20% a mais |
| `indicators` | Tabela 4.4 |
| `reveal` | `deliberate` com `enter`. Zero com movimento reduzido |

## 13. Publicação (`design-tokens.json` 5.1.0)

Estrutura de primeiro nível:

```json
{
  "version": "5.1.0",
  "identity": { "name": "Cume", "displayFamily": "Bricolage Grotesque", "textFamily": "IBM Plex Sans", "monoFamily": "IBM Plex Mono", "monoUsagePolicy": "kbd-and-tradingview-axis-only" },
  "palette": { "<rampa>": { "dark": ["12 valores"], "light": ["12 valores"] } },
  "color": { "dark": {}, "light": {}, "darkHighContrast": {}, "lightHighContrast": {} },
  "scope": { "journeyDark": {}, "journeyLight": {}, "stage": {}, "stageGround": [] },
  "data": { "assetClass": {}, "benchmark": {}, "sequential": {}, "diverging": {}, "gainLoss": {}, "indicators": {} },
  "aurora": { "sky": [{ "at": 0, "top": "", "horizon": "" }], "sunDisc": "", "sunGlow": "", "sunRim": "", "euphoriaGlow": "" },
  "typography": { "<papel>": { "family": "", "size": 0, "sizeCompact": 0, "weight": 0, "lineHeight": 0, "letterSpacing": 0, "variations": {} } },
  "space": {}, "radius": {}, "stroke": {}, "size": {}, "breakpoint": {},
  "elevation": {}, "motion": { "duration": {}, "curve": {} }, "opacity": {},
  "chart": {}, "density": { "comfortable": {}, "compact": {} }
}
```

O teste `design_tokens_publication_test.dart` monta esse mapa a partir das classes de tema e compara com o arquivo. Para regenerar: `flutter test tool/design/publish_tokens.dart`, porque `dart run` não carrega `Color`. `identity` traz também o arquivo, o tamanho e os eixos da fonte embarcada, lidos do próprio arquivo: 238.928 bytes, `wght` 400 a 800, `wdth` 96 a 100 e `opsz` 12 a 96.
