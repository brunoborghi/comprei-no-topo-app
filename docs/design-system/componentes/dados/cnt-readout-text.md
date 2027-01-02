# CntReadoutText

A resposta de um gráfico em uma frase, antes do desenho. O dado principal fica em destaque no meio do texto.

![CntReadoutText no tema claro: três frases com o dado em destaque, duas de dados insuficientes e uma com valores ocultos](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-readout-text-claro.png#only-light)
![CntReadoutText no tema escuro: três frases com o dado em destaque, duas de dados insuficientes e uma com valores ocultos](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-readout-text-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntreadouttext%2Festados)

## Anatomia

1. **Frase**, em cinza.
2. **Dado principal**, em negrito e na cor do texto. É o trecho `strong` do `CntReadout`.

## Variantes

| Uso | O que faz | Quando escolher |
|---|---|---|
| `CntReadoutText.optional` | Devolve a frase, ou nulo quando a pessoa não a quer | Em gráfico e card analítico. É o caminho normal |
| `CntReadoutText(readout)` | Mostra sempre | Quando quem chama já decidiu |

`maxLines` corta com reticências. Sem ele, a frase quebra quantas vezes precisar.

## Estados

| Estado | O que aparece |
|---|---|
| Leitura desligada, que é o padrão | Nada na tela. A frase vai para o leitor de tela, por quem usa o componente |
| "Mostrar leitura dos gráficos" ligado | A frase |
| Dados insuficientes | O aviso do que falta, sempre, mesmo com a leitura desligada |
| Valores ocultos | A frase perde o dinheiro. Quem monta o `CntReadout` passa `masked`: o componente não lê a preferência |

## Quando usar e quando não usar

Use para:

- a frase de um gráfico ou de um card analítico.

Não use para:

- a frase que abre a página: use [CntLeadLine](cnt-lead-line.md), que aparece sempre;
- aviso de problema ou de prazo: use `CntNotice`;
- texto livre: a frase vem de `cnt_readouts.dart`, com teste.

## Conteúdo

- Uma frase nova entra em [cnt_readouts.dart](../../../../lib/core/utils/cnt_readouts.dart), e não na tela.
- `strong` precisa ser um trecho idêntico de `text`. Se não for, a frase sai sem destaque.

## Acessibilidade

- **Leitor de tela:** "p.p." é lido "pontos percentuais", e o sinal de menos, "menos".
- **Frase escondida:** quem usa `optional` leva `readout.spoken` ao `Semantics` do gráfico.
- **Teclado:** não recebe foco.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `body` e `bodyStrong`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary` e `textPrimary`.

## Código

- Componente: [cnt_readout_text.dart](../../../../lib/core/widgets/cnt_readout_text.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
Column(
  children: [
    ?CntReadoutText.optional(context, readout),
    chart,
  ],
)
```

## Relacionados

- [CntLeadLine](cnt-lead-line.md): a frase da página.
- `CntReadings`: a preferência que liga as frases.

Conferido em 2027-01-02.
