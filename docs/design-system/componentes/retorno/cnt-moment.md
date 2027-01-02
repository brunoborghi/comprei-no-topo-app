# CntMoment

O destaque de um marco, como um novo Topo: um aviso flutuante maior, com a arte da marca. Aparece uma vez por acontecimento.

![CntMoment no tema claro: o destaque de um novo topo, com a arte e o valor no título, no computador e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-moment-claro.png#only-light)
![CntMoment no tema escuro: o destaque de um novo topo, com a arte e o valor no título, no computador e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-moment-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntmoment%2Festados)

## Anatomia

1. **Arte** (`CntMomentArt`): a linha passa do topo antigo, e uma única onda sai do ponto de chegada.
2. **Título.** Com `amount`, termina no valor.
3. **Mensagem**, opcional, sempre sem valor.
4. **Ação**, opcional.
5. **Fechar.**

## Variantes

| Variante | Quando escolher |
|---|---|
| Aviso sem ação | Novo Topo, meta de independência atingida e primeiro registro. Fica 6 segundos |
| Aviso com ação | O aviso de medição, que usa o mesmo destaque. Fica 12 segundos |
| `CntMomentArt` sozinha | Importação concluída: a arte fica dentro da tela de conclusão, sem aviso. Com `play` falso, fica parada |

**De onde vem a sombra e o lugar na tela.** São os de [CntToast](cnt-toast.md).

**Largura.** Quando o texto fica com menos de 260 px, a arte sobe e o texto vai para baixo.

## Estados

| Estado | O que muda |
|---|---|
| Já visto neste aparelho | `showCntMoment` devolve falso e nada aparece |
| Valores ocultos | O valor some do título |

## Quando usar e quando não usar

Use para:

- um dos quatro momentos: novo Topo, meta atingida, importação concluída e primeiro registro.

Não use para:

- lucro, rentabilidade ou número de operações: o app não comemora resultado nem giro;
- o resultado de uma ação comum: use [CntToast](cnt-toast.md);
- divulgar uma novidade.

## Conteúdo

- O título funciona sozinho, com e sem o valor.
- A mensagem é uma frase, e não traz valor: ela aparece também com os valores ocultos.
- `event` diz o acontecimento e fica gravado no aparelho. Não leva valor nem dado pessoal.

## Acessibilidade

- **Teclado:** Tab chega à ação e ao fechar. O tempo para com o foco dentro.
- **Leitor de tela:** lê o título e a mensagem. A arte não é lida.
- **Movimento reduzido:** a onda não acontece.
- **Som:** nenhum. Também não há confete.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `sectionTitle` e `body`. [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`.
- [Espaço](../../fundamentos/_gerado/space.md): `x1`, `x2`, `x3` e `x4`. [Movimento](../../fundamentos/_gerado/motion.md): `base` e `ripple`.

## Código

- Componente: [cnt_moment.dart](../../../../lib/core/widgets/cnt_moment.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
showCntMoment(
  context,
  preferences: preferences,
  event: event,
  title: 'Novo topo',
  amount: total,
)
```

## Relacionados

- [CntToast](cnt-toast.md): a mesma camada, para o dia a dia.
- [CntPinArt](../marca/cnt-pin-art.md): a arte, sem a onda.

Conferido em 2027-01-02.
