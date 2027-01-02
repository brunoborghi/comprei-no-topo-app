# CntIcon

Um ícone num dos cinco tamanhos do app, na cor do texto em volta. Cada conceito tem um só desenho, em `CntIcons`.

![CntIcon no tema claro: os cinco tamanhos, os seis tons e o vocabulário de ícones](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-icon-claro.png#only-light)
![CntIcon no tema escuro: os cinco tamanhos, os seis tons e o vocabulário de ícones](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-icon-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fmarca%2Fcnticon%2Festados)

## Anatomia

1. **Desenho** da família Lucide, só em traço.

## Variantes

| Tamanho (`size`) | Medida |
|---|---|
| `xs` | 14 px |
| `sm` | 16 px |
| `md` | 18 px. É o padrão |
| `lg` | 20 px |
| `xl` | 24 px |

| Cor | Quando escolher |
|---|---|
| Sem `tone` | O ícone acompanha o texto. É o comum |
| `neutral`, `brand`, `positive`, `negative`, `warning`, `info` | O ícone tem um papel, como alta ou atenção |

## Quando usar e quando não usar

Use para:

- acompanhar um texto ou dizer o tipo de um aviso.

Não use para:

- uma ação: use `CntIconButton`, que tem nome, foco e área de toque;
- o logo de um ativo: use `CntAssetLogo`;
- enfeitar um título;
- um desenho diferente para um conceito que já está em `CntIcons`.

## Conteúdo

- Para um conceito novo, acrescente um nome a `CntIcons`. Não escolha o desenho na tela.

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** sem `label`, o ícone é decorativo e não é lido. Dê um `label` quando ele diz algo que o texto não diz.
- **Cor:** o tom nunca é a única diferença. O desenho ou o texto também muda.

## Tokens

- [Medidas](../../fundamentos/_gerado/size.md): `iconXs`, `iconSm`, `iconMd`, `iconLg` e `iconXl`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`, `primary`, `positive`, `negative`, `warning` e `info`.

## Código

- Componente e vocabulário: [cnt_icon.dart](../../../../lib/core/widgets/cnt_icon.dart). Os tons são os de [cnt_tone.dart](../../../../lib/core/widgets/cnt_tone.dart).
- História: [brand_stories.dart](../../../../lib/widgetbook/stories/brand_stories.dart)

```dart
const CntIcon(
  CntIcons.warning,
  tone: CntTone.warning,
  label: 'Atenção',
)
```

## Relacionados

- [CntNotice](../retorno/cnt-notice.md): traz o ícone do tipo.

Conferido em 2027-01-02.
