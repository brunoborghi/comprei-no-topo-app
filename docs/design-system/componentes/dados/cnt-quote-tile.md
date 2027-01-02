# CntQuoteTile

Cotação de um índice ou de um ativo: código, preço e variação do dia. Tem três formas, para três espaços.

![CntQuoteTile no tema claro: cotação em cartão, em linha e em ficha, com variação, preço anterior, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-quote-tile-claro.png#only-light)
![CntQuoteTile no tema escuro: cotação em cartão, em linha e em ficha, com variação, preço anterior, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-quote-tile-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntquotetile%2Festados)

## Anatomia

1. **Código** (`label`).
2. **Nome**, opcional.
3. **Preço.**
4. **Variação:** um [CntDelta](cnt-delta.md).
5. **Gráfico pequeno**, opcional, com `sparkline`.
6. **De quando é**, opcional: um [CntFreshness](cnt-freshness.md).

## Variantes

| Construtor | Aparência | Quando escolher |
|---|---|---|
| `CntQuoteTile` | Cartão com fundo, de ao menos 168 px | Faixa de índices |
| `CntQuoteTile.row` | Linha; o preço fica à direita | Lista de ativos |
| `CntQuoteTile.chip` | Ficha só com código e variação | Muitos ativos em pouco espaço |

`format` muda a unidade. O padrão é real; índice usa `CntFormat.points`.

## Estados

| Estado | O que aparece |
|---|---|
| Carregando | Código à vista e esqueleto no preço |
| Sem preço | "Indisponível", sem variação. Na ficha, um travessão |
| Preço de um pregão anterior (`previous`) | O selo "Anterior" no lugar da variação |
| Preço novo | Os algarismos rolam. No cartão, o fundo pisca |
| Escolhido (`selected`) | Fundo violeta suave. Na ficha, também a borda |
| Falta largura, na linha | O nome corta, e o código guarda o lugar dele |
| Valores ocultos | Nada muda: cotação é dado público |

## Quando usar e quando não usar

Use para:

- preço de mercado que se atualiza.

Não use para:

- saldo de uma posição: use [CntRecord](cnt-record.md) com [CntAmount](cnt-amount.md);
- ativo sem preço: use [CntAssetCell](cnt-asset-cell.md);
- múltiplo ou indicador: use [CntMetric](cnt-metric.md).

## Conteúdo

- Passe `freshness` quando o preço não for do momento.
- Não ponha quantidade nem saldo no código ou no nome: este componente não se esconde.

## Acessibilidade

- **Teclado:** com `onTap`, Tab chega à cotação, e Enter e Espaço acionam. Sem ele, não recebe foco.
- **Leitor de tela:** código, nome, preço e variação são lidos de uma vez. O gráfico pequeno não é lido.
- **Alvo de toque:** cartão e linha inteiros. A ficha é desenhada com ao menos 32 px, e o alvo em volta é maior.
- **Cor:** a variação tem sinal.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `labelStrong`, `caption`, `kpiSm`, `body`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `elevated`, `primarySoft`, `primaryBorder`, `borderSubtle`, `textTertiary`.
- [Raio](../../fundamentos/_gerado/radius.md): `panel` no cartão, `control` na linha e na ficha.
- [Densidade](../../fundamentos/_gerado/density.md): altura mínima da linha.

## Código

- Componente: [cnt_quote_tile.dart](../../../../lib/core/widgets/cnt_quote_tile.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntQuoteTile(
  label: 'IBOV',
  name: 'Ibovespa',
  price: index.price,
  format: CntFormat.points,
  change: index.changePct,
  freshness: const CntFreshness.delayed('Há 15 min'),
)
```

## Relacionados

- [CntFreshness](cnt-freshness.md): de quando é o preço.
- [CntRollingNumber](cnt-rolling-number.md): os algarismos que rolam.

Conferido em 2027-01-02.
