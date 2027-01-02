# CntStartupLoader

A tela que aparece enquanto o app confere a sessão, antes da primeira página.

![CntStartupLoader no tema claro: a tela de espera no celular, com o trilho no alto, o símbolo, o nome do produto e a mensagem](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-startup-loader-claro.png#only-light)
![CntStartupLoader no tema escuro: a tela de espera no celular, com o trilho no alto, o símbolo, o nome do produto e a mensagem](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-startup-loader-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntstartuploader%2Festados)

## Anatomia

1. **Trilho** no alto: [CntTopProgress](cnt-top-progress.md), lido como "Verificando sua sessão".
2. **Símbolo:** [CntBrandMark](../marca/cnt-brand-mark.md) no maior peso.
3. **Nome:** "Comprei no Topo".
4. **Mensagem:** "Preparando sua carteira...".

## Variantes

Uma só. É igual em toda largura de tela, no centro da janela.

## Estados

| Estado | O que muda |
|---|---|
| Esperando | O símbolo se desenha de novo enquanto a espera durar |
| Movimento reduzido | O símbolo fica parado, e o trilho também |

## Quando usar e quando não usar

Use para:

- a conferência da sessão, na abertura do app.

Não use para:

- carregar uma lista ou um trecho da página: use [CntAreaSkeleton](cnt-area-skeleton.md) ou [CntPending](cnt-pending.md);
- uma espera depois da entrada: a moldura do app já está na tela.

## Acessibilidade

- **Teclado:** não há nada a focar.
- **Leitor de tela:** o trilho diz "Verificando sua sessão". O símbolo não é lido: o nome ao lado fala por ele.
- **Movimento reduzido:** nada se move.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `pageTitle` e `label`. [Cor por papel](../../fundamentos/_gerado/color.md): `canvas`.
- [Espaço](../../fundamentos/_gerado/space.md): `x3`, `x4` e `x6`. [Medidas](../../fundamentos/_gerado/size.md): `dialog`, como largura máxima.

## Código

- Componente: [cnt_startup_loader.dart](../../../../lib/core/widgets/cnt_startup_loader.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
const CntStartupLoader()
```

## Relacionados

- [CntBrandMark](../marca/cnt-brand-mark.md): o símbolo e o movimento dele.
- [CntAreaSkeleton](cnt-area-skeleton.md): a espera de uma lista.

Conferido em 2027-01-02.
