# CntCardIcon

Ícone de apoio num quadro pequeno, no canto de um card. Ajuda a achar o card, mas não diz nada sozinho.

![CntCardIcon no tema claro: ícone normal, em destaque, pequeno e em outra cor](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-card-icon-claro.png#only-light)
![CntCardIcon no tema escuro: ícone normal, em destaque, pequeno e em outra cor](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-card-icon-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntcardicon%2Festados)

## Anatomia

1. **Quadro** de cantos arredondados, com a cor do ícone bem suave.
2. **Ícone.**

## Variantes

| Opção | Aparência | Quando usar |
|---|---|---|
| Padrão | Ícone violeta sobre violeta suave, quadro de 26 px | Ao lado do título de um card |
| `featured` | Ícone claro sobre violeta cheio | O card de destaque |
| `small` | Quadro de 22 px | Junto de um rótulo |
| `color` | Troca o violeta pela cor dada | Cor de uma classe ou de um estado. Não vale com `featured` |

## Quando usar e quando não usar

Use para:

- reforçar o título de um card.

Não use para:

- ação: use `CntIconButton`;
- logotipo de um ativo: use [CntAssetLogo](cnt-asset-logo.md);
- estado: use [CntBadge](cnt-badge.md), que tem texto.

Dentro de [CntMetric](cnt-metric.md) e [CntKpiCard](cnt-kpi-card.md), passe `icon` ao indicador: ele monta o quadro.

## Acessibilidade

- **Leitor de tela:** não é lido. O nome do card precisa dizer tudo.
- **Teclado e toque:** não é um controle.
- **Escala do texto:** o quadro não cresce.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `primaryButtonBg`, `textOnPrimary`.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `iconFill`, no fundo.
- [Medidas](../../fundamentos/_gerado/size.md): `iconSm` e `iconXs`. [Raio](../../fundamentos/_gerado/radius.md): `control` e, no pequeno, `tag`.

## Código

- Componente: [cnt_card.dart](../../../../lib/core/widgets/cnt_card.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
const CntCardIcon(LucideIcons.wallet)
```

## Relacionados

- [CntKpiCard](cnt-kpi-card.md): mostra este ícone no card de destaque.
- `CntIcon`: o ícone sem quadro.

Conferido em 2027-01-02.
