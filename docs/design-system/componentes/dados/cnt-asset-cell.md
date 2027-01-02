# CntAssetCell

Logotipo, código e nome do ativo. É a primeira coluna de toda lista de ativos.

![CntAssetCell no tema claro: célula em uma linha, em duas linhas e no cabeçalho do ativo, com nome longo cortado e sem nome](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-asset-cell-claro.png#only-light)
![CntAssetCell no tema escuro: célula em uma linha, em duas linhas e no cabeçalho do ativo, com nome longo cortado e sem nome](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-asset-cell-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntassetcell%2Festados)

## Anatomia

1. **Logotipo:** [CntAssetLogo](cnt-asset-logo.md).
2. **Código**, em negrito.
3. **Nome**, opcional, menor e em cinza.

## Variantes

| Tamanho (`size`) | Aparência | Quando escolher |
|---|---|---|
| `sm` | Logotipo de 24 px; código e nome na mesma linha | Lista compacta ou campo de busca |
| `md` | Logotipo de 32 px; duas linhas. É o padrão | Lista e tabela |
| `lg` | Logotipo de 44 px; duas linhas | Cabeçalho do ativo |

`accentColor` é a cor da classe, usada quando não há logotipo. `brandCode` dá as iniciais de um ativo sem código de bolsa.

## Estados

| Estado | O que muda |
|---|---|
| Nome longo | Corta com reticências, e o balão traz o nome inteiro |
| Sem nome | Só o código, no centro da altura |
| Sem logotipo | As iniciais, na cor da classe |

## Quando usar e quando não usar

Use para:

- identificar um ativo em lista, tabela ou cabeçalho.

Não use para:

- item com valor à direita: use [CntRecord](cnt-record.md), com o logotipo em `leading`;
- cotação: use [CntQuoteTile](cnt-quote-tile.md);
- dentro de `IntrinsicWidth`: o componente mede a largura disponível e não funciona ali.

## Acessibilidade

- **Leitor de tela:** lê código e nome de uma vez, com o nome inteiro mesmo cortado. O logotipo não é lido.
- **Teclado e toque:** não é um controle. O balão do nome abre com o cursor e com toque longo.
- **Escala do texto:** o texto cresce; o logotipo, não.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong` e `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`, no nome.
- [Medidas](../../fundamentos/_gerado/size.md): `logoSm`, `logoMd`, `logoLg`.

## Código

- Componente: [cnt_asset_logo.dart](../../../../lib/core/widgets/cnt_asset_logo.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntAssetCell(
  ticker: asset.ticker,
  name: asset.name,
  accentColor: context.cnt.assetClassColor(asset.assetClass),
)
```

## Relacionados

- [CntAssetLogo](cnt-asset-logo.md): só o logotipo.
- [CntRecord](cnt-record.md): nome, apoio e valor.

Conferido em 2027-01-02.
