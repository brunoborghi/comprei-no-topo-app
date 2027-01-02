# CntShapedSkeleton

Esqueletos prontos com a forma do conteúdo: linhas, tabela, gráfico ou grade.

![CntShapedSkeleton no tema claro: linhas, tabela, curva, colunas, anel e grade](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-shaped-skeleton-claro.png#only-light)
![CntShapedSkeleton no tema escuro: linhas, tabela, curva, colunas, anel e grade](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-shaped-skeleton-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntshapedskeleton%2Festados)

## Anatomia

1. **Blocos** de [CntSkeleton](cnt-skeleton.md), arrumados na forma escolhida.

## Variantes

| Variante | No lugar de |
|---|---|
| `.lines` | Texto corrido ou lista |
| `.table` | Tabela. Diga a largura relativa de cada coluna e o número de linhas |
| `.curve` | Gráfico de linha |
| `.columns` | Gráfico de colunas |
| `.ring` | Gráfico em anel |
| `.grid` | Mapa de calor ou calendário |

`height` deixa o esqueleto com a altura do conteúdo, para a tela não pular.

## Quando usar e quando não usar

Use para:

- o `placeholder` de [CntPending](cnt-pending.md) e o `loadingPlaceholder` de [CntSectionCard](../superficie/cnt-section-card.md).

Não use para:

- solto na tela: sem [CntPending](cnt-pending.md), ele pisca numa resposta rápida e não é anunciado;
- a lista inteira de uma área: use [CntAreaSkeleton](cnt-area-skeleton.md).

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** não anuncia sozinho.
- **Movimento reduzido:** os blocos ficam parados.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x4`. [Tipografia](../../fundamentos/_gerado/typography.md): `body`, para a altura das linhas. O resto vem de [CntSkeleton](cnt-skeleton.md).

## Código

- Componente: [cnt_area_skeleton.dart](../../../../lib/core/widgets/cnt_area_skeleton.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
const CntShapedSkeleton.table(columns: [3, 1, 1], rows: 6)
```

## Relacionados

- [CntPending](cnt-pending.md): a espera e o anúncio.
- [CntSkeleton](cnt-skeleton.md): o bloco sozinho.

Conferido em 2027-01-02.
