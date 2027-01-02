# CntAmount

Valor em dinheiro como dado principal: patrimônio, saldo, provento ou preço. O número fica em destaque, e o símbolo da moeda e os centavos, em segundo plano.

![CntAmount no tema claro: nove tamanhos, forma curta, dólar, sinal e cor, oculto, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-amount-claro.png#only-light)
![CntAmount no tema escuro: nove tamanhos, forma curta, dólar, sinal e cor, oculto, sem dado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-amount-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntamount%2Festados)

## Anatomia

1. **Sinal:** o de menos aparece sempre; o de mais, só com `signed`.
2. **Símbolo:** R$ ou US$, em cinza.
3. **Parte inteira**, em destaque.
4. **Centavos**, em cinza. Na forma curta, a casa decimal fica em destaque e vem a magnitude: "mil", "mi" ou "bi".

De `posterXl` a `kpiSm`, o símbolo e os centavos têm 62% do corpo do número. Em `body` e `caption`, só a cor muda. O valor nunca quebra de linha.

## Variantes

**Tamanho** (`size`). É o papel na tela, e não o gosto:

| Tamanho | Quando escolher |
|---|---|
| `posterXl`, `poster`, `posterSm` | Cartaz das páginas narrativas |
| `hero` | O valor principal da tela. No máximo um por tela |
| `figure` | Card pequeno e resumo das páginas narrativas |
| `kpi` | Indicador. É o padrão |
| `kpiSm` | Indicador menor |
| `body`, `caption` | Valor em linha de lista, tabela ou nota |

Dentro de `CntMetric`, não diga o tamanho: o indicador escolhe.

**Forma:**

| Opção | O que faz | Quando usar |
|---|---|---|
| `compact` | "R$ 184,2 mil" | O valor exato não muda a leitura |
| `showCents: false` | Tira os centavos | Valor alto, em que centavo é ruído |
| `decimals` | Mais casas; acima de duas, os zeros do fim ficam apagados | Preço de cripto, alinhado por coluna |
| `signed` | Mostra "+" no positivo | Resultado ou movimentação |
| `tone` | Cor de ganho ou de perda, pelo sinal | Resultado. Com `signed`, para a cor não ser a única diferença |
| `currency` | Real ou dólar | A moeda do ativo |
| `rolling` | Os algarismos rolam quando o valor muda | Valor que muda com a tela aberta. Não use em tabela |

## Estados

| Estado | O que aparece |
|---|---|
| Normal | O valor completo |
| Sem largura | Passa sozinho para a forma curta, com o valor completo no balão de ajuda. Se nem ela couber, o texto encolhe: número cortado engana |
| Zero | Sem sinal e sem cor, mesmo com `signed` e `tone` |
| Oculto | O símbolo e cinco pontos. A largura é a mesma para qualquer valor, para não revelar a ordem de grandeza |
| Sem dado (valor nulo) | Um travessão, em cinza |
| Carregando (`loading`) | Esqueleto na largura esperada |

## Quando usar e quando não usar

Use para:

- todo valor em dinheiro que é o dado principal do lugar.

Não use para:

- variação, em dinheiro ou percentual: use `CntDelta`;
- dinheiro no meio de uma frase da carteira: use `CntMaskedValue`, que também some com os valores ocultos;
- número que não é dinheiro e rola ao mudar: use `CntRollingNumber`;
- dentro de `IntrinsicWidth`: o componente mede a largura disponível e não funciona ali.

## Conteúdo

- **O valor da pessoa segue a preferência de valores ocultos.** É o padrão: não passe `masked`.
- **Preço de mercado é público:** passe `masked: false`.
- Falta de dado é nulo, e não zero. Zero é um valor.

## Acessibilidade

- **Leitor de tela:** lê por extenso, com a moeda: "184 mil 213 reais e 56 centavos". Na forma curta, lê o valor completo. Oculto, lê "valor oculto"; nulo, lê "sem dado".
- **Teclado e toque:** não é um controle e não recebe foco.
- **Escala do texto:** acompanha a do aparelho. Nos tamanhos de `posterXl` a `figure`, para em 130%.
- **Cor:** com `tone`, o sinal diz o mesmo que a cor.
- **Movimento:** ao revelar os valores, o número aparece com esmaecimento; com movimento reduzido, aparece direto.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): o papel de mesmo nome do tamanho; `body` usa `bodyStrong`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textPrimary`, `textSecondary`, `textTertiary`, `positive`, `negative`.
- [Movimento](../../fundamentos/_gerado/motion.md): `fast`, ao revelar.

## Código

- Componente: [cnt_numbers.dart](../../../../lib/core/widgets/cnt_numbers.dart). O formato do número e o texto por extenso estão em [cnt_format.dart](../../../../lib/core/utils/cnt_format.dart).
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntAmount(balance, size: CntAmountSize.hero)

// Cotação: pública, na moeda do ativo.
CntAmount(quote, currency: CntCurrency.usd, masked: false)
```

## Relacionados

- `CntDelta`: a variação, com seta e sinal.
- `CntMetric`: o valor com rótulo, variação e nota.
- `CntMaskedValue`: texto que some com os valores ocultos.

Conferido em 2027-01-02.
