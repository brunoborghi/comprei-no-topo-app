# CntMagicNumber

Quantas cotas são necessárias para o provento de um mês comprar mais uma, e quantas faltam.

![CntMagicNumber no tema claro: caminho até o Magic Number, já alcançado, fora da carteira, sem histórico e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-magic-number-claro.png#only-light)
![CntMagicNumber no tema escuro: caminho até o Magic Number, já alcançado, fora da carteira, sem histórico e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-magic-number-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntmagicnumber%2Festados)

## Anatomia

1. **Leitura:** um [CntReadoutText](cnt-readout-text.md), só quando a pessoa liga as leituras ou quando falta histórico.
2. **Faixa:** "Cotas necessárias" e "Faltam".
3. **Barra do caminho:** um [CntProgress](cnt-progress.md).
4. **Base da conta:** o preço e o provento médio por mês.

## Variantes

Não há variantes de aparência. `one` e `many` trocam "cota" por "ação", e `currency` muda a moeda.

## Estados

| Estado | O que aparece |
|---|---|
| A caminho | As necessárias, quantas faltam e a barra |
| Alcançado | "Nenhuma" em "Faltam", e a barra cheia |
| Fora da carteira (`held` nulo ou zero) | Só as necessárias e a base da conta |
| Menos de um ano de proventos (`monthsMissing`) | O aviso de quantos meses faltam, sem a conta |
| Carregando | Duas linhas de esqueleto |
| Valores ocultos | "Faltam" vira pontos, e a barra dá lugar a "••••• do caminho". As necessárias, o preço e o provento por cota continuam |

O percentual do caminho também some: as cotas necessárias são públicas, e com ele se chega à quantidade da pessoa. Depois de alcançado, "Nenhuma" continua à vista.

## Quando usar e quando não usar

Use para:

- um fundo ou uma ação que paga proventos, no Raio-X.

Não use para:

- vários ativos lado a lado: use [CntProgressRing](cnt-progress-ring.md), com `masked`;
- a meta de renda da carteira: use [CntProgress](cnt-progress.md).

## Conteúdo

- `dividendYield12m` vem em porcento.
- A conta fica em `magic_number.dart`. Não a repita na tela.
- É uma conta com o provento passado, e não uma promessa.

## Acessibilidade

- **Leitor de tela:** a barra é lida como "64% do caminho", arredondada para baixo: só diz 100% quando chegou. Oculta, lê "valor oculto".
- **Teclado e toque:** não há controle.
- **Movimento reduzido:** a barra aparece direto.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`.
- [Espaço](../../fundamentos/_gerado/space.md): `x3`, entre as partes.

## Código

- Componente: [cnt_magic_number.dart](../../../../lib/core/widgets/cnt_magic_number.dart). A conta está em [magic_number.dart](../../../../lib/core/utils/magic_number.dart).
- História: [lens_b_stories.dart](../../../../lib/widgetbook/stories/lens_b_stories.dart)

```dart
CntMagicNumber(
  price: quote.price,
  dividendYield12m: yield12m,
  held: position?.quantity,
)
```

## Relacionados

- [CntProgressRing](cnt-progress-ring.md): o mesmo caminho, numa grade.
- [CntMaskedValue](cnt-masked-value.md): a máscara da quantidade.

Conferido em 2027-01-02.
