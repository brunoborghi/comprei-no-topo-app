# CntKeyValue

Um rótulo e o valor dele, numa linha. Para várias, `CntKeyValueList` põe os divisores.

![CntKeyValue no tema claro: grupo com ajuda, cópia, variação e total, uma linha com pontilhado e uma com o valor abaixo](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-key-value-claro.png#only-light)
![CntKeyValue no tema escuro: grupo com ajuda, cópia, variação e total, uma linha com pontilhado e uma com o valor abaixo](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-key-value-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntkeyvalue%2Festados)

## Anatomia

1. **Rótulo.**
2. **Ajuda**, opcional, com `term`.
3. **Pontilhado**, opcional, com `leader`.
4. **Valor:** texto, [CntAmount](cnt-amount.md) ou [CntDelta](cnt-delta.md).
5. **Botão de copiar**, opcional, com `copyText`.

`CntKeyValueList` empilha as linhas com um divisor entre elas.

## Variantes

| Variante (`kind`) | Quando escolher |
|---|---|
| `row` | Rótulo à esquerda e valor à direita. É o padrão |
| `stacked` | Valor abaixo do rótulo, para valor longo ou coluna estreita |
| `emphasis` | Linha de total: divisor acima e valor maior |

## Estados

| Estado | O que muda |
|---|---|
| Sem largura | Abaixo de 200 px, que crescem com o texto, a linha passa sozinha para valor abaixo |
| Copiado | O ícone vira um sinal de certo por dois segundos |
| Valores ocultos | [CntAmount](cnt-amount.md) se esconde sozinho. Outro texto com dinheiro ou quantidade vai em [CntMaskedValue](cnt-masked-value.md) |

O valor usa até 60% da linha. O que não cabe quebra.

## Quando usar e quando não usar

Use para:

- detalhes de um ativo, de um registro ou de uma conta;
- o total de uma lista, com `emphasis`.

Não use para:

- número em destaque: use [CntMetric](cnt-metric.md);
- várias colunas: use [CntTableHeader](cnt-table-header.md) e [CntDataRow](cnt-data-row.md).

## Conteúdo

- Copiar é para o que não é valor da carteira: CNPJ, código, endereço. O botão copia o texto inteiro, mesmo com os valores ocultos.
- O tamanho do [CntAmount](cnt-amount.md) é escolhido pela linha.

## Acessibilidade

- **Leitor de tela:** rótulo e valor são lidos juntos. O botão se chama "Copiar" mais o rótulo; depois do toque, "Copiado" é anunciado.
- **Teclado:** só a ajuda e o botão de copiar recebem foco.
- **Escala do texto:** com texto ampliado, o valor desce antes de apertar.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `label` e `bodyStrong`; no total, `bodyStrong` e `kpiSm`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `borderFaint` entre linhas, `borderSubtle` no total, `borderControl` no pontilhado.
- [Espaço](../../fundamentos/_gerado/space.md): `x8` de altura mínima.

## Código

- Componente: [cnt_key_value.dart](../../../../lib/core/widgets/cnt_key_value.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntKeyValueList(
  children: [
    CntKeyValue(label: 'CNPJ', value: Text(cnpj), copyText: cnpj),
    CntKeyValue(
      label: 'Total',
      value: CntAmount(total),
      kind: CntKeyValueKind.emphasis,
    ),
  ],
)
```

## Relacionados

- [CntMetric](cnt-metric.md): o número com mais destaque.
- [CntRecord](cnt-record.md): item de lista com nome, apoio e valor.

Conferido em 2027-01-02.
