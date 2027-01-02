# CntCount

Quantos itens há numa aba, num filtro ou num botão. O ponto diz só que há algo ali.

![CntCount no tema claro: contadores neutro, da marca e de alerta com um, dois e três algarismos e o ponto, e os dois num botão](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-count-claro.png#only-light)
![CntCount no tema escuro: contadores neutro, da marca e de alerta com um, dois e três algarismos e o ponto, e os dois num botão](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-count-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntcount%2Festados)

## Anatomia

1. **Cápsula.** Com um algarismo, é um círculo.
2. **Número**, ou nada no ponto.

## Variantes

| Variante | Quando escolher |
|---|---|
| `CntCount` | O número importa |
| `CntCount.dot` | Basta saber que há algo novo |

| Tom (`tone`) | Quando escolher |
|---|---|
| `neutral` | Quantidade comum: itens de uma aba. É o padrão do número |
| `brand` | Filtros ligados |
| `alert` | Pede atenção. É o padrão do ponto |

## Estados

| Estado | O que aparece |
|---|---|
| Até 99 | O número |
| Acima de 99 | "99+" |
| Zero | O zero. Quem usa decide não mostrar |
| Alto contraste | Ganha borda |
| Valores ocultos | Continua à vista: conta itens da tela, e não cotas |

## Quando usar e quando não usar

Use para:

- contagem junto de um controle ou de um título.

Não use para:

- estado em palavras: use [CntBadge](cnt-badge.md);
- quantidade de cotas ou de ações: use [CntMaskedValue](cnt-masked-value.md).

## Conteúdo

- O que se conta precisa estar no rótulo do controle: "3 alertas".
- Em `CntIconButton`, passe o contador em `badge`.

## Acessibilidade

- **Leitor de tela:** lê o número real, mesmo com "99+" na tela. O ponto não é lido: o nome do controle precisa dizer "Há alertas novos".
- **Teclado e toque:** não é um controle.
- **Escala do texto:** a cápsula cresce com o número.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `pressed`, `textSecondary`, `primaryButtonBg`, `textOnPrimary`, `negative`, `card`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `caption`.
- [Medidas](../../fundamentos/_gerado/size.md): `dot`. [Raio](../../fundamentos/_gerado/radius.md): `pill`.

## Código

- Componente: [cnt_badge.dart](../../../../lib/core/widgets/cnt_badge.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntIconButton(
  icon: LucideIcons.bell,
  tooltip: '$count alertas',
  onPressed: openAlerts,
  badge: CntCount(count, tone: CntCountTone.alert),
)
```

## Relacionados

- [CntBadge](cnt-badge.md): o estado, em palavras.

Conferido em 2027-01-02.
