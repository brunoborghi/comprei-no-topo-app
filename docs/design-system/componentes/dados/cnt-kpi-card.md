# CntKpiCard

Um [CntMetric](cnt-metric.md) no próprio card, para uma fileira de indicadores. O card inteiro pode levar a uma tela.

![CntKpiCard no tema claro: card normal, em destaque com ícone, dentro de outro card, carregando e que leva a uma tela](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-kpi-card-claro.png#only-light)
![CntKpiCard no tema escuro: card normal, em destaque com ícone, dentro de outro card, carregando e que leva a uma tela](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-kpi-card-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntkpicard%2Festados)

## Anatomia

1. **Card**, conforme o tom.
2. **Ícone**, só no destaque.
3. **Rótulo**, com seta quando o card leva a uma tela.
4. **Valor, variação e legenda**, como em [CntMetric](cnt-metric.md).

## Variantes

| Tom (`tone`) | Aparência | Quando escolher |
|---|---|---|
| `standard` | Card com borda | O padrão |
| `featured` | Borda violeta e ícone | O destaque da fileira. Um só |
| `inset` | Fundo suave, sem borda, valor menor | Dentro de outro card |

## Estados

| Estado | O que muda |
|---|---|
| Carregando (`value` nulo) | O rótulo continua e o valor vira esqueleto |
| Leva a uma tela (`onTap`) | Seta ao lado do rótulo; o card responde ao cursor e ao toque |
| Valores ocultos | O [CntAmount](cnt-amount.md) se esconde. A variação em percentual continua |

Abaixo de 680 px, ou na densidade compacta, o respiro interno diminui.

## Quando usar e quando não usar

Use para:

- poucos indicadores de mesmo peso, cada um no seu card.

Não use para:

- indicadores que se leem juntos: [CntStatStrip](cnt-stat-strip.md) ocupa menos e não repete bordas;
- o valor principal da tela: use `CntMetric.hero`;
- termo com explicação ou origem: este card só aceita `label`. Use [CntMetric](cnt-metric.md) dentro de um `CntCardSurface`.

## Conteúdo

- `icon` só aparece em `featured`.
- Os textos seguem as regras de [CntMetric](cnt-metric.md).

## Acessibilidade

- **Teclado:** com `onTap`, o card recebe foco, e Enter e Espaço acionam. Sem ele, é só conteúdo.
- **Leitor de tela:** lê rótulo, valor, variação e legenda. O ícone não é lido.
- **Alvo de toque:** o card inteiro.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x4` no respiro interno; `x3` quando apertado.
- [Tipografia](../../fundamentos/_gerado/typography.md): `kpi`, e `kpiSm` em `inset`.
- As cores do card são as de `CntCardSurface`.

## Código

- Componente: [cnt_card.dart](../../../../lib/core/widgets/cnt_card.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntKpiCard(
  label: 'Valor investido',
  value: CntAmount(invested),
  caption: const Text('18 ativos'),
  onTap: openAssets,
)
```

## Relacionados

- [CntMetric](cnt-metric.md): o indicador sem card.
- [CntStatStrip](cnt-stat-strip.md): a faixa com divisores.
- `CntCardSurface`: o card vazio.

Conferido em 2027-01-02.
