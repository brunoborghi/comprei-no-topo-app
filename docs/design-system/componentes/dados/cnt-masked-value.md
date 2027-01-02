# CntMaskedValue

Texto da carteira que some com os valores ocultos. Serve para dinheiro ou quantidade no meio de outro texto.

![CntMaskedValue no tema claro: um valor em texto comum e outro no tamanho de indicador, com os valores à mostra](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-masked-value-claro.png#only-light)
![CntMaskedValue no tema escuro: um valor em texto comum e outro no tamanho de indicador, com os valores à mostra](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-masked-value-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntmaskedvalue%2Festados)

## Anatomia

1. **Texto**, enquanto os valores estão à mostra.
2. **Máscara:** cinco pontos, na largura de cinco algarismos do mesmo estilo.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `placeholder` | O texto da máscara. Cada grupo de pontos vira cinco. Padrão: "R$ •••••" | Quantidade, com "•••••", ou frase, com "••••• cotas" |
| `style` | A tipografia, igual nos dois estados | Sempre que o texto não for o do lugar |
| `maxLines` e `overflow` | Uma linha com reticências, por padrão | Frase que pode quebrar |

## Estados

| Estado | O que aparece |
|---|---|
| À mostra | O texto recebido |
| Oculto | A máscara, em cinza. A largura só depende do estilo, e não revela a ordem de grandeza |
| Ao revelar | O texto entra com esmaecimento |

A prancha mostra os valores. Para ver a máscara, use o controle de valores ocultos do catálogo.

## Quando usar e quando não usar

Use para:

- dinheiro ou quantidade da pessoa dentro de uma frase, de uma legenda ou de um detalhe;
- quantidade de cotas ou de ações.

Não use para:

- dinheiro que é o dado principal: use [CntAmount](cnt-amount.md), que também lê por extenso;
- variação: use [CntDelta](cnt-delta.md);
- percentual, data ou cotação: continuam à vista. A exceção é o percentual que revela a quantidade, como o do Magic Number.

## Conteúdo

- Mascare só o trecho sensível. O rótulo em volta continua à vista.
- O texto da máscara repete a unidade do valor, e nada mais.

## Acessibilidade

- **Leitor de tela:** oculto, lê "valor oculto".
- **Teclado e toque:** não é um controle.
- **Movimento reduzido:** o texto aparece direto.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`, na máscara.
- [Movimento](../../fundamentos/_gerado/motion.md): `fast`, ao revelar.

## Código

- Componente: [cnt_primitives.dart](../../../../lib/core/widgets/cnt_primitives.dart). A máscara está em [cnt_mask.dart](../../../../lib/core/widgets/cnt_mask.dart).
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntMaskedValue(
  '$shares cotas',
  placeholder: '••••• cotas',
  style: context.cntText.label,
)
```

## Relacionados

- [CntAmount](cnt-amount.md): dinheiro em destaque.
- [CntMarketValue](cnt-market-value.md): dado público, que não se esconde.

Conferido em 2027-01-02.
