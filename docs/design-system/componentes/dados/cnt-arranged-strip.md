# CntArrangedStrip

Faixa de indicadores na ordem que a pessoa escolheu. Fora do modo Organizar é uma [CntStatStrip](cnt-stat-strip.md) comum; no modo, cada indicador ganha alça e menu.

![CntArrangedStrip no tema claro: três indicadores em uso e os mesmos três no modo Organizar, com alça e menu](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-arranged-strip-claro.png#only-light)
![CntArrangedStrip no tema escuro: três indicadores em uso e os mesmos três no modo Organizar, com alça e menu](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-arranged-strip-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntarrangedstrip%2Festados)

## Anatomia

1. **Indicadores:** um [CntMetric](cnt-metric.md) por `id`.
2. **Alça**, só no modo Organizar: arrasta ou ergue o indicador.
3. **Menu de opções**, só no modo Organizar: move para um lado, para o outro ou para o início.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `surface` | A tela e a lista de indicadores que ela declara | Sempre. Vem de `<feature>_surfaces.dart` |
| `maxItemWidth` | Repassa o limite por item à faixa | Área larga, para os indicadores não se espalharem |

## Estados

| Estado | O que muda |
|---|---|
| Em uso | A faixa com divisores, sem alça nem menu |
| Organizando, a partir de 768 px | Cada indicador numa caixa com contorno, em grade |
| Organizando, no celular | As caixas ficam uma embaixo da outra, e o menu fala em cima e embaixo |
| Erguido | Fundo violeta suave e contorno violeta |
| Valores ocultos | Nada próprio: cada [CntAmount](cnt-amount.md) dentro dos indicadores se esconde |

## Quando usar e quando não usar

Use para:

- a faixa de indicadores de uma tela do investidor que já declara os blocos do modo Organizar.

Não use para:

- faixa de ordem fixa: use [CntStatStrip](cnt-stat-strip.md);
- o valor principal da tela: ele fica fora de `items` e não muda de lugar;
- ocultar um indicador: aqui só a ordem muda.

## Conteúdo

- O `id` de cada indicador vai para a conta da pessoa. Não mude nem reaproveite.
- Todo `id` de `items` precisa estar em `surface`, que dá o nome lido na alça e no menu.

## Acessibilidade

- **Teclado:** na alça, Espaço ou Enter ergue e solta; as setas movem; Esc desiste. Quem sai da alça com o indicador erguido o solta onde ele está. O menu faz o mesmo sem arrastar.
- **Leitor de tela:** cada caixa diz o nome e a posição, como "Proventos, posição 3 de 3", e a posição nova é anunciada.
- **No modo**, o conteúdo do indicador não recebe toque nem foco.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `borderSubtle`, `primarySoft`, `primaryBorder`.
- [Raio](../../fundamentos/_gerado/radius.md): `control`. [Espaço](../../fundamentos/_gerado/space.md): `x2` entre as caixas.

## Código

- Componente: [cnt_stat_strip.dart](../../../../lib/core/widgets/cnt_stat_strip.dart). A troca de lugar está em [cnt_arrange_cells.dart](../../../../lib/core/widgets/cnt_arrange_cells.dart).
- História: [arrange_stories.dart](../../../../lib/widgetbook/stories/arrange_stories.dart)

```dart
CntArrangedStrip(
  surface: surface,
  items: {
    'investido': CntMetric(label: 'Valor investido', value: CntAmount(invested)),
    'proventos': CntMetric(label: 'Proventos', value: CntAmount(income)),
  },
)
```

## Relacionados

- [CntStatStrip](cnt-stat-strip.md): a mesma faixa, sem ordem da pessoa.
- `CntArrangeCells`: o que dá alça e menu também às abas.
- `CntArrangeBlocks`: a ordem dos blocos da página.

Conferido em 2027-01-02.
