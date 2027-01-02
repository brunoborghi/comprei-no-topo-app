# CntSplitBar

Um todo dividido em duas a quatro partes, com a legenda embaixo.

![CntSplitBar no tema claro: barra em duas partes com valor em dinheiro e barra em três partes, uma delas muito pequena](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-split-bar-claro.png#only-light)
![CntSplitBar no tema escuro: barra em duas partes com valor em dinheiro e barra em três partes, uma delas muito pequena](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-split-bar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntsplitbar%2Festados)

## Anatomia

1. **Barra**, com um vão pequeno entre as partes.
2. **Legenda:** um [CntLegend](cnt-legend.md) em linha, com o nome e o valor de cada parte.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `text`, em cada `CntSplitPart` | O valor na legenda. Sem ele, o percentual com uma casa | Dinheiro ou contagem |
| `private: false` | Não se esconde com os valores ocultos | Dado de mercado, contagem ou divisão em percentual |

## Estados

| Estado | O que muda |
|---|---|
| Parte menor que 2% | É desenhada com 2%, para continuar visível. A legenda diz o valor real |
| Parte zero | Some da barra e continua na legenda |
| Total zero | Só o trilho |
| Valores ocultos, com `private` | A barra vira um trilho sem divisão, e a legenda mostra cinco pontos no lugar de cada valor. Vale também para o percentual |

`private` é o padrão. Se a barra só mostra percentual, que não é coberto, passe `private: false`.

## Quando usar e quando não usar

Use para:

- duas a quatro partes que somam um todo.

Não use para:

- cinco partes ou mais: use `CntAllocationBar`;
- andamento até uma meta: use [CntProgress](cnt-progress.md);
- partes com valor negativo: elas contam como zero.

## Conteúdo

- Ordene as partes pelo sentido: o que se quer destacar vem primeiro.
- Nomes curtos: a legenda fica em linha.

## Acessibilidade

- **Leitor de tela:** a barra não é lida; a legenda diz tudo. Oculta, lê "valor oculto" em cada parte.
- **Cor:** nome e valor estão na legenda, na ordem da barra.
- **Teclado e toque:** não é um controle.
- **Movimento:** não há.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): as cores das partes, e `elevated` no trilho vazio.
- [Espaço](../../fundamentos/_gerado/space.md): `x2` de altura, `x0_5` no vão.
- [Raio](../../fundamentos/_gerado/radius.md): `pill`.

## Código

- Componente: [cnt_progress.dart](../../../../lib/core/widgets/cnt_progress.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntSplitBar(
  private: false,
  parts: [
    CntSplitPart(label: 'Altas', value: up, color: c.positive),
    CntSplitPart(label: 'Quedas', value: down, color: c.negative),
  ],
)
```

## Relacionados

- [CntPayoutBar](cnt-payout-bar.md): o lucro distribuído e o retido, com esta barra.
- [CntLegend](cnt-legend.md): a legenda sozinha.
- `CntAllocationBar`: a alocação da carteira.

Conferido em 2027-01-02.
