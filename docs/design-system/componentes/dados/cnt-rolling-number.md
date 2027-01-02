# CntRollingNumber

Número em que só os algarismos que mudaram rolam. Chama a atenção para um valor que se atualiza com a tela aberta.

![CntRollingNumber no tema claro: um número e os botões Subir e Cair, que mudam o valor](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-rolling-number-claro.png#only-light)
![CntRollingNumber no tema escuro: um número e os botões Subir e Cair, que mudam o valor](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-rolling-number-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntrollingnumber%2Festados)

## Anatomia

1. **Algarismos**, com largura fixa: nada ao lado se move.
2. **Realce do fundo**, opcional, na cor da subida ou da queda.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `format` | Escreve o número: pontos, reais, dólares | Sempre. É obrigatório |
| `flash` | O fundo pisca na cor da mudança | Cotação num cartão, onde a mudança importa. Não em lista |
| `style` | Troca a tipografia | Destaque maior que o indicador pequeno |

## Estados

| Estado | O que acontece |
|---|---|
| Primeira exibição | O número aparece parado |
| Subiu | Os algarismos rolam para cima, da direita para a esquerda |
| Caiu | Rolam para baixo |
| Mudou numa aba escondida | Ao voltar, o número novo já está lá |
| Movimento reduzido | Troca direta, sem realce |
| Valores ocultos | Não se esconde. Para dinheiro da pessoa, use `CntAmount` com `rolling` |

## Quando usar e quando não usar

Use para:

- cotação ou índice que muda com a tela aberta.

Não use para:

- patrimônio ou saldo: use [CntAmount](cnt-amount.md) com `rolling`, que respeita os valores ocultos;
- tabela: muitos números rolando juntos distraem;
- valor que só muda quando a pessoa troca de tela.

## Acessibilidade

- **Leitor de tela:** lê o número novo, como texto comum. A mudança não é anunciada.
- **Cor:** o realce não é lido. Ponha um [CntDelta](cnt-delta.md) ao lado, para a direção não depender dele.
- **Teclado:** não recebe foco.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `kpiSm`, por padrão.
- [Cor por papel](../../fundamentos/_gerado/color.md): `positiveSoft` e `negativeSoft`, no realce.
- [Movimento](../../fundamentos/_gerado/motion.md): `base` na rolagem, `deliberate` no realce.
- [Raio](../../fundamentos/_gerado/radius.md): `tag`.

## Código

- Componente: [cnt_numbers.dart](../../../../lib/core/widgets/cnt_numbers.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntRollingNumber(
  price,
  format: CntFormat.brl,
  flash: true,
)
```

## Relacionados

- [CntAmount](cnt-amount.md): dinheiro da pessoa, com a mesma rolagem.
- [CntQuoteTile](cnt-quote-tile.md): a cotação completa, que já usa este componente.

Conferido em 2027-01-02.
