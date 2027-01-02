# Cor

Para quem escolhe uma cor ao desenhar ou programar uma tela. Ao fim, você sabe qual papel usar em cada lugar e quando a cor não basta sozinha.

Peça a cor pelo papel, em `context.cnt`, e nunca pelo valor. O papel muda com o tema, com o alto contraste e com a área do app. O valor escrito à mão, não.

[Ver as cores no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=fundamentos%2Fcores-sem%C3%A2nticas%2Fexemplo)

## Como as cores se organizam

| Camada | O que é | Quem lê | Tabela |
|---|---|---|---|
| Paleta | Treze rampas de doze passos, uma por matiz | Só o tema | [Paleta](_gerado/palette.md) |
| Cor por papel | Fundo, texto, borda, marca, significado | Qualquer componente, por `context.cnt` | [Cor por papel](_gerado/color.md) |
| Cor de dado | Classe de ativo, índice de mercado e escalas | Gráficos, legendas e mapas | [Cor de dado](_gerado/data.md) |
| Cor de gráfico | Grade, cursor, tinta sobre a marca | Gráficos, por `context.cntChart` | [Gráfico](_gerado/chart.md) |
| Cor da Travessia | Fundo violeta e palco | Só a página Travessia | [Cor da Travessia](_gerado/scope.md) |
| Céu da entrada | A cena da tela de entrada, igual nos dois temas | Só a entrada | [Céu da entrada](_gerado/aurora.md) |

Nas rampas de cor, os passos 1 a 3 são fundos, 4 a 6 são bordas, 7 e 8 são preenchimento cheio e o estado dele com o cursor em cima, 9 e 10 são texto e ícone, e 11 e 12 são texto sobre fundo suave. Na rampa neutra, cada passo tem o nome do papel que ocupa.

## Fundos

Do mais fundo ao mais alto. No escuro, cada nível é um pouco mais claro que o anterior. No claro, card, faixa e camada são brancos, e quem separa é a borda.

| Papel | Onde usar |
|---|---|
| `chrome` | A moldura: barra lateral e barra inferior |
| `fieldWell` | Dentro de um campo |
| `canvas` | A página e o cabeçalho |
| `surface` | Faixa que agrupa blocos |
| `card` | Card e seção |
| `elevated` | Card dentro de card, trilho e célula sem valor |
| `overlay` | O que flutua: menu, diálogo, painel. Ver [Profundidade](profundidade.md) |
| `scrim` | O véu atrás de um painel ou diálogo |

`hover` e `pressed` são véus: vão por cima do fundo que já existe, em linha e item.

## Texto

| Papel | Onde usar |
|---|---|
| `textPrimary` | Valor, título e corpo |
| `textSecondary` | Rótulo e apoio |
| `textTertiary` | Data, unidade e eixo |
| `textOnPrimary` | Rótulo sobre o botão cheio |
| `onPrimary` | Texto ou ícone sobre `primary` e sobre outra cor de texto usada como fundo |

Sobre `elevated`, troque `textTertiary` por `textSecondary`. No tema claro, `textTertiary` tem 4,45:1 nesse fundo e não chega ao mínimo de 4,5:1. A regra vale em todos os temas, para o componente não mudar de papel entre eles.

Controle desabilitado não troca de cor: o componente inteiro esmaece. Ver [Opacidade](#opacidade).

Na moldura, os textos têm papéis próprios: `chromeText`, `chromeMuted` e `chromeFaint`.

## Bordas

| Papel | Onde usar |
|---|---|
| `borderFaint` | Divisor dentro de um bloco e grade de gráfico |
| `borderSubtle` | Contorno de card |
| `borderStrong` | Contorno de campo e de camada flutuante |
| `borderControl` | Contorno que a pessoa precisa enxergar para usar o controle, com 3:1 |
| `primaryBorder` | Contorno do card em destaque |
| `chromeBorder` | Divisor da moldura |

## Marca e ação

| Papel | Onde usar |
|---|---|
| `primary` | Link, ícone ativo, linha da carteira no gráfico |
| `primaryButtonBg` | Fundo do botão principal, com `primaryButtonHover` e `primaryButtonPressed` |
| `primarySoft` | Fundo do que está escolhido ou ligado |
| `chromeActiveBg`, `chromeActiveBar` | Fundo, ícone e marca do item ativo da moldura |
| `focus`, `focusOnChrome` | Anel de foco, na página e na moldura |
| `selection` | Texto selecionado |
| `pin` | Alfinete da compra perto da máxima |
| `topLevel` | Nível do topo, tracejado |

`primary` é cor de texto e de traço. Para fundo de botão, use `primaryButtonBg`: no escuro, os dois são violetas bem diferentes.

## Significado

| Papel | O que diz | Fundo suave |
|---|---|---|
| `positive` | Ganho, alta | `positiveSoft` |
| `negative` | Perda, queda, erro | `negativeSoft` |
| `warning` | Atenção, dado desatualizado | `warningSoft` |
| `info` | Informação neutra | `infoSoft` |

- **A cor nunca é o único sinal.** Ganho e perda levam também o sinal ou a seta. Selo e aviso levam texto.
- **Verde e rosa são de resultado.** Não use em categoria, decoração nem indicador sem julgamento. Volatilidade, Sharpe e Beta ficam em `textPrimary`.
- **Apagar** usa `dangerButtonBg`, `dangerButtonHover` e `dangerButtonPressed`.
- Em selo, barra e valor, escolha o tom por `CntTone`. Ele entrega a tinta, o fundo suave e a tinta certa sobre esse fundo.

## Dados

**Classes de ativo.** Cada classe tem uma cor fixa, a mesma em todo gráfico, legenda e lista. Peça por `assetClassColor`. Classe desconhecida recebe o cinza de "Previdência / Outros". Uma classe nova entra no fim da lista.

**Índices de mercado.** Peça por `benchmarkColor`. Índice sem cor própria usa `textSecondary`, e o [traço](_gerado/chart.md) o distingue. As cores são as mesmas das classes: num gráfico, mostre classes ou índices, e não os dois.

**Escalas.** As três têm sete passos.

| Escala | O que mostra | Exemplo |
|---|---|---|
| `sequential` | Intensidade, do menor ao maior | Proventos por mês |
| `diverging` | Desvio para dois lados, sem bom nem ruim | Correlação e desvio da meta |
| `gainLoss` | Resultado: rosa, neutro, verde | Mapa de posições e tabela de retornos |

Texto sobre uma célula colorida usa `inkOn`, que escolhe a tinta com contraste. Rótulo na cor da série usa `labelInk`, que a aproxima do texto só o quanto falta para chegar a 4,5:1.

## Opacidade

Os valores estão na [tabela de opacidade](_gerado/opacity.md).

| Papel | Onde usar |
|---|---|
| `disabled` | O controle desabilitado, inteiro |
| `dimmed` | As partes de um gráfico que não estão escolhidas |
| `hatch` | A hachura do previsto e do vale sob o topo |
| `areaTop`, `areaTopLight` | A área sob a linha, no escuro e no claro |
| `glow` | O halo do alfinete e o brilho da linha principal |
| `iconFill`, `monogramFill` | O fundo do ícone de card e do monograma de ativo |
| `boneContrast` | O esqueleto de carga em alto contraste |

Para esmaecer uma cor que já tem transparência, use `fadedInk`, que multiplica as duas.

## Temas

- **Grafite sóbrio** e **claro** têm os mesmos papéis.
- **Alto contraste** existe nos dois. Texto de apoio, bordas e significado ganham força, e a cor de classe ganha um padrão na área.
- **Publicados sem uso.** `textDisabled` e `primarySoftHover` existem no contrato, e nenhum componente os lê hoje.
- **Painel da marca.** Algumas peças são grafite nos dois temas, como `CntPinChart`. Elas leem `context.cnt.graphite`.
- **Travessia.** `CntJourneyScope` troca as cores da página, e `CntStage` traz o palco em gradiente. Nenhuma outra tela usa. Em alto contraste, valem as cores do tema.

## Contraste

| O quê | Mínimo |
|---|---|
| Texto | 4,5:1 |
| Borda de controle, foco, alfinete e marca de gráfico | 3:1 |

[palette_check_test.dart](../../../test/tool/palette_check_test.dart) confere os pares nos quatro temas e nas cores da Travessia. Confere também se as cores de classe continuam distintas para quem tem protanopia ou deuteranopia. Par novo entra nesse teste.

## Código

- Papéis: [cnt_theme.dart](../../../lib/core/theme/cnt_theme.dart). Rampas: [cnt_palette.dart](../../../lib/core/theme/cnt_palette.dart). Gráficos: [cnt_chart_theme.dart](../../../lib/core/theme/cnt_chart_theme.dart). Entrada: [cnt_aurora.dart](../../../lib/core/theme/cnt_aurora.dart).
- Cor escrita à mão fora do tema reprova em [literals_check.cjs](../../../tool/design/literals_check.cjs).

```dart
final c = context.cnt;
Text('Conferido hoje', style: context.cntText.label.copyWith(color: c.textSecondary));
```

Conferido em 2027-01-02.
