# CntProgressRing

Anel de progresso com o percentual no centro. Serve para uma grade de itens, cada um com a sua meta.

![CntProgressRing no tema claro: anéis em três tamanhos, com vários percentuais, completo e com a proporção oculta](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-progress-ring-claro.png#only-light)
![CntProgressRing no tema escuro: anéis em três tamanhos, com vários percentuais, completo e com a proporção oculta](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-progress-ring-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntprogressring%2Festados)

## Anatomia

1. **Trilho:** o círculo inteiro.
2. **Arco**, do alto, no sentido do relógio.
3. **Número**, no centro.

## Variantes

| Tamanho (`size`) | Diâmetro | Quando escolher |
|---|---|---|
| `sm` | 64 px | Lista ou card pequeno |
| `md` | 96 px | Grade com muitos itens |
| `lg` | 132 px | Grade em destaque. É o padrão |

`entrance: false` tira a subida inicial. Quem usa garante que ela aconteça uma vez por visita.

## Estados

| Estado | O que aparece |
|---|---|
| Primeira exibição | O arco cresce do zero, devagar |
| Atualização | O arco anda até o valor novo, mais rápido |
| Acima de 100% | Anel cheio. `text` traz o número real |
| Valores ocultos, com `masked` | Some o arco, e o número vira pontos |

`masked` é para a proporção que revela uma quantidade, como a do Magic Number. Percentual comum continua à vista: não o passe. O componente não lê a preferência.

## Quando usar e quando não usar

Use para:

- a mesma meta medida em vários itens, lado a lado.

Não use para:

- linha ou tabela: use [CntProgress](cnt-progress.md);
- posição numa escala com faixas: use `CntMeter`;
- partes de um todo: use [CntSplitBar](cnt-split-bar.md).

## Conteúdo

- `text` é curto: "64%".
- `label` não aparece na tela. Escreva o nome do item junto do anel.

## Acessibilidade

- **Leitor de tela:** lê `label` e `text`: "KNCR11, Magic Number, 64%". Oculto, lê "valor oculto".
- **Teclado e toque:** não é um controle.
- **Escala do texto:** anel e número crescem juntos, até 130%.
- **Movimento reduzido:** o arco aparece direto.
- **Alto contraste:** o trilho fica mais forte.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `borderSubtle`, `borderStrong`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `sectionTitle`, `pageTitle`, `display`.
- [Medidas](../../fundamentos/_gerado/size.md): `progress`. [Movimento](../../fundamentos/_gerado/motion.md): `deliberate`, `base`.

## Código

- Componente: [cnt_progress_ring.dart](../../../../lib/core/widgets/cnt_progress_ring.dart)
- História: [income_stories.dart](../../../../lib/widgetbook/stories/income_stories.dart)

```dart
CntProgressRing(
  owned / needed,
  text: '64%',
  label: '$ticker, Magic Number',
  masked: hidden,
)
```

## Relacionados

- [CntProgress](cnt-progress.md): o mesmo andamento, em barra.
- [CntMagicNumber](cnt-magic-number.md): a conta completa de um ativo.

Conferido em 2027-01-02.
