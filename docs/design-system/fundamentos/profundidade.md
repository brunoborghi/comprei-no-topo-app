# Profundidade

Para quem decide se uma superfície tem sombra. Ao fim, você sabe qual dos três níveis usar e o que nunca leva sombra.

Os valores estão na [tabela de elevação](_gerado/elevation.md). [Ver no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=fundamentos%2Fprofundidade%2Fexemplo).

## A regra

Só tem sombra o que flutua por cima da tela. Todo o resto é plano e se separa pela borda e pelo fundo.

| Nível | Onde usar | Fundo | Borda |
|---|---|---|---|
| `flat` | Card, seção, tabela e moldura | `card` | `borderSubtle` |
| `raised` | O que nasce de um controle e sai rápido: balão, menu, sugestões, leitura do gráfico e aviso flutuante | `overlay` | `borderStrong` |
| `floating` | O que toma a atenção: painel lateral, diálogo, folha inferior, barra de comandos e o bloco erguido no modo Organizar | `overlay` | `borderStrong` |

No escuro, `raised` e `floating` ganham também um fio de luz no topo, mais forte no meio. Em alto contraste ele sai, porque a borda já basta.

## Como escolher

1. O elemento rola junto com a página? É `flat`.
2. A pessoa continua usando a tela com ele aberto? É `raised`.
3. Ele cobre a tela ou pede uma decisão? É `floating`, com o véu `scrim` atrás.

## O que não fazer

- Sombra em card, mesmo com o cursor em cima.
- Desfoque do fundo (`BackdropFilter`).
- Elevação do Material: ela não aceita duas sombras nem recuo. Use `CntElevation`.
- Um quarto nível. Para destacar um card, mude a borda ou o fundo.

## Ordem das camadas

O contrato publica uma ordem em `layer`, do conteúdo à barra de progresso do topo. É a ordem esperada na tela. Hoje ela é só referência: nenhum componente lê `CntLayer`, e quem decide o que fica por cima é a ordem em que o Flutter empilha as camadas.

## Código

`CntElevation` está em [cnt_tokens.dart](../../../lib/core/theme/cnt_tokens.dart). `decoration` entrega fundo, borda, canto, sombra e fio de luz de uma vez.

```dart
DecoratedBox(
  decoration: CntElevation.raised.decoration(context.cnt, CntRadius.panels),
  child: menu,
)
```

Conferido em 2027-01-02.
