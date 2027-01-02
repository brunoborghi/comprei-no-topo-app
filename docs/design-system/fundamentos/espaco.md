# Espaço

Para quem monta um componente ou uma tela. Ao fim, você sabe qual medida usar entre duas coisas e quando deixar a densidade decidir.

[Ver no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=fundamentos%2Fespa%C3%A7o%2Fexemplo)

## As tabelas

| Procuro | Tabela |
|---|---|
| O vão entre duas coisas | [Espaço](_gerado/space.md) |
| A medida que muda com a preferência da pessoa | [Densidade](_gerado/density.md) |
| A altura de um controle, o lado de um ícone, a largura de um painel | [Medidas](_gerado/size.md) |
| A largura em que o layout muda | [Larguras de mudança](_gerado/breakpoint.md) |
| As medidas do modo Organizar | [Modo Organizar](_gerado/arrange.md) |

## Qual passo usar

A escala é em base 4, com dois meios passos para ajuste fino. O nome é o múltiplo: `x3` vale 12.

| Passo | Uso típico |
|---|---|
| `x0_5`, `x1` | Ajuste fino dentro de um componente |
| `x1_5`, `x2` | Entre rótulo e valor, entre ícone e texto |
| `x3` | Entre itens do mesmo grupo |
| `x4`, `x5` | Margem interna de card |
| `x6` | Entre cards |
| `x8` | Entre seções |
| `x10`, `x12`, `x16` | Respiro de tela vazia, de entrada e de página narrativa |

Quanto mais ligadas duas coisas, menor o vão. O espaço dentro de um grupo é sempre menor que o espaço em volta dele.

## Densidade

A pessoa escolhe entre confortável e compacta. Por isso, estas medidas vêm de `context.cntDensity`, e não da escala:

| Medida | O que é |
|---|---|
| `cardPadding` | Margem interna do card |
| `sectionGap` | Entre seções |
| `titleGap` | Entre o título e o conteúdo |
| `labelGap` | Entre o rótulo e o valor |
| `listGap` | Entre itens de lista |
| `rowMinHeight` | Altura mínima da linha |
| `controlHeight` | Altura do controle médio |

A densidade muda o respiro. O alvo de toque continua o mesmo.

## Medidas de componente

- **Alvo de toque.** `touch`, 44 px, é o mínimo para tudo o que se toca. Um desenho menor ganha margem invisível em volta.
- **Controles.** `controlSm`, `controlMd` e `controlLg` são a altura de botão e campo.
- **Moldura.** `sidebar`, `sidebarRail`, `header`, `headerMobile` e `bottomBar`.
- **Camadas.** O painel lateral ocupa metade da janela (`drawerFraction`), entre `drawerMin` e `drawerMax`. Diálogo usa `dialog` ou `dialogWide`.
- **Leitura longa.** `readingMax` limita a linha de texto corrido. Tabela e gráfico usam a largura toda.
- **Ícones** têm página própria: [Ícones](icones.md).

## Larguras de mudança

| Faixa | O que acontece |
|---|---|
| Abaixo de `tablet` | Barra inferior, cabeçalho baixo e texto de celular |
| De `tablet` até `desktop` | Barra lateral recolhida |
| A partir de `desktop` | Barra lateral aberta, que a pessoa pode recolher |

`medium` e `wide` servem a ajustes de um bloco. Dentro de um bloco, prefira medir a área dele, e não a janela: o mesmo bloco pode ocupar a tela toda ou meia largura.

## Regras

- Vão fora da escala reprova em [literals_check.cjs](../../../tool/design/literals_check.cjs).
- Na dúvida entre dois passos, fique com o menor dentro do componente e com o maior entre componentes.
- Use `spacing` na linha ou na coluna, em vez de uma caixa vazia entre os itens.

## Código

`CntSpace`, `CntSize`, `CntBreakpoint` e `CntArrange` estão em [cnt_tokens.dart](../../../lib/core/theme/cnt_tokens.dart). `CntDensity` está em [cnt_theme.dart](../../../lib/core/theme/cnt_theme.dart).

```dart
Padding(
  padding: EdgeInsets.all(context.cntDensity.cardPadding),
  child: Row(spacing: CntSpace.x2, children: [icon, label]),
)
```

Conferido em 2027-01-02.
