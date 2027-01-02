# CntRecord

Item de lista: imagem, nome, apoio e valor. É a forma que a linha de tabela toma no celular.

![CntRecord no tema claro: item completo com logotipo, o mesmo no celular e um com valor longo, que desce de linha](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-record-claro.png#only-light)
![CntRecord no tema escuro: item completo com logotipo, o mesmo no celular e um com valor longo, que desce de linha](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-record-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntrecord%2Festados)

## Anatomia

1. **Imagem**, opcional: em geral um [CntAssetLogo](cnt-asset-logo.md).
2. **Título**, em negrito.
3. **Apoio**, opcional, abaixo do título.
4. **Valor**, opcional, à direita.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `minInlineWidth` | A largura abaixo da qual o valor desce. Padrão: 270, ou 315 com imagem | Valores mais longos que o normal |

## Estados

| Estado | O que muda |
|---|---|
| Sem largura | O valor desce para a própria linha, à direita, em vez de espremer o nome |
| Valores ocultos | Nada próprio: ponha [CntAmount](cnt-amount.md) ou [CntMaskedValue](cnt-masked-value.md) no valor |

## Quando usar e quando não usar

Use para:

- item de lista com um valor, no celular ou em coluna estreita.

Não use para:

- várias colunas de número: use [CntDataRow](cnt-data-row.md) ou, no celular, [CntMetricGrid](cnt-metric-grid.md);
- rótulo e valor sem apoio: use [CntKeyValue](cnt-key-value.md);
- só logotipo, código e nome: use [CntAssetCell](cnt-asset-cell.md).

O componente não responde ao toque. Para abrir algo, ponha-o num [CntDataRow](cnt-data-row.md) com `onTap`.

## Conteúdo

- O título diz o que é o item; o apoio, quando ou quanto.
- Título, apoio e valor já recebem o estilo certo: passe só o texto.

## Acessibilidade

- **Leitor de tela:** lê título, apoio e valor em ordem. Dentro de uma linha com toque, é lido junto.
- **Teclado:** não recebe foco.
- **Escala do texto:** a largura mínima cresce com o texto, e o valor desce antes.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong` e `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`, no apoio.
- [Espaço](../../fundamentos/_gerado/space.md): `x3` entre imagem, texto e valor.

## Código

- Componente: [cnt_table.dart](../../../../lib/core/widgets/cnt_table.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntRecord(
  leading: CntAssetLogo(ticker: ticker),
  title: Text(ticker),
  subtitle: Text(name),
  trailing: CntAmount(balance, size: CntAmountSize.body),
)
```

## Relacionados

- [CntPagedList](cnt-paged-list.md): a lista que os reúne.
- [CntDataRow](cnt-data-row.md): o toque, o divisor e a seleção.

Conferido em 2027-01-02.
