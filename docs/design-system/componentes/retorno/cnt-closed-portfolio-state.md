# CntClosedPortfolioState

A carteira em que todas as posições foram encerradas. O histórico continua no extrato, e o botão leva até lá.

![CntClosedPortfolioState no tema claro: a carteira sem posições abertas, com o botão para consultar o extrato](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-closed-portfolio-state-claro.png#only-light)
![CntClosedPortfolioState no tema escuro: a carteira sem posições abertas, com o botão para consultar o extrato](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-closed-portfolio-state-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntclosedportfoliostate%2Festados)

## Anatomia

1. **Arte** da marca.
2. **Título:** "Carteira sem posições abertas".
3. **Mensagem** e o botão "Consultar extrato".

## Variantes

Uma só, sem parâmetros. É um [CntEmptyState](cnt-empty-state.md) de página, do tipo `unavailable`.

## Quando usar e quando não usar

Use para:

- as telas que dependem de posição aberta, quando há movimentações mas nenhuma posição.

Não use para:

- quem nunca registrou um ativo: use [CntEmptyPortfolioState](cnt-empty-portfolio-state.md);
- uma posição encerrada entre outras abertas: ela aparece na lista.

## Acessibilidade

- **Teclado:** Tab chega ao botão, e Enter e Espaço acionam.
- **Leitor de tela:** o título é um cabeçalho. A arte não é lida.

## Tokens

- Os de [CntEmptyState](cnt-empty-state.md).

## Código

- Componente: [cnt_empty_portfolio_state.dart](../../../../lib/core/widgets/cnt_empty_portfolio_state.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
const CntClosedPortfolioState()
```

## Relacionados

- [CntEmptyPortfolioState](cnt-empty-portfolio-state.md): o primeiro acesso.

Conferido em 2027-01-02.
