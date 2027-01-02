# CntArrangingColumns

Colunas da Tabela de Meus ativos, na ordem da pessoa. O nome é só o do exemplo no catálogo: no app são duas peças, uma para cada lugar.

![CntArrangingColumns no tema claro: as colunas na faixa do modo Organizar e na lista do seletor](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-arranging-columns-claro.png#only-light)
![CntArrangingColumns no tema escuro: as colunas na faixa do modo Organizar e na lista do seletor](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-arranging-columns-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntarrangingcolumns%2Festados)

## Anatomia

1. **Coluna:** o nome dela num item com alça.
2. **Forma de mover sem arrastar:** um menu, na faixa, ou dois botões de seta, na lista.

A coluna Ativo é fixa. Por isso não aparece.

## Variantes

| Lugar | Peça | Como se move |
|---|---|---|
| Faixa acima da Tabela, no modo Organizar | `BenchColumnCells` | Alça e menu |
| Seletor de colunas, a qualquer hora | `BenchColumnList` | Alça e setas para cima e para baixo |

O seletor já é um balão aberto. Um menu dentro dele o fecharia, e por isso há dois botões.

## Estados

| Estado | O que muda |
|---|---|
| Erguida | Fundo violeta suave |
| Primeira ou última | A seta daquele lado desabilita |

## Quando usar e quando não usar

Use para:

- a Tabela de Meus ativos.

Não use para:

- abas e indicadores: use [CntArrangeCells](cnt-arrange-cells.md);
- outra tabela: as duas peças são de Meus ativos e leem as colunas dela.

O exemplo `CntArrangingColumns` fica no catálogo e não deve ser importado por uma tela.

## Acessibilidade

- **Teclado:** na alça, Enter ou Espaço erguem a coluna, as setas a movem, e Enter ou Espaço a soltam. Esc devolve ao lugar.
- **Sem arrastar:** os botões ou o menu fazem a mesma mudança.
- **Leitor de tela:** lê o nome da coluna e a posição, e anuncia a mudança.
- **Alvo de toque:** ao menos 44 px na alça e nos botões.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primarySoft`.
- [Raio](../../fundamentos/_gerado/radius.md): `control`.

O resto vem de [CntArrangeCells](cnt-arrange-cells.md) e de [CntIconButton](../acoes/cnt-icon-button.md).

## Código

- Peças do app: [bench_column_cells.dart](../../../../lib/features/assets/presentation/widgets/bench_column_cells.dart)
- História e exemplo: [arrange_assets.dart](../../../../lib/widgetbook/stories/arrange_assets.dart)

```dart
BenchColumnList(
  layout: layout,
  columns: columns,
  onChanged: changeLayout,
)
```

## Relacionados

- [CntArrangeCells](cnt-arrange-cells.md): o mesmo gesto, em abas.
- [CntArrangeBar](cnt-arrange-bar.md): entra e sai do modo.

Conferido em 2027-01-02.
