# Ícones

Para quem põe um ícone numa tela. Ao fim, você sabe qual desenho usar para cada ideia, em que tamanho e quando dar um nome a ele.

Os ícones são os da biblioteca Lucide, pelo pacote `lucide_icons_flutter`. Os do Material e os do iOS não entram. [Ver no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=fundamentos%2F%C3%ADcones%2Fexemplo).

## Um desenho por ideia

`CntIcons` guarda o vocabulário. A mesma ideia tem sempre o mesmo ícone, em qualquer tela.

| Grupo | Ideias e nomes |
|---|---|
| Agir | Registrar `register`, editar `edit`, apagar `delete`, copiar `copy`, baixar `download`, importar `upload`, atualizar `refresh` |
| Achar | Buscar `search`, filtrar `filter`, ordenar `sort` |
| Ir e abrir | Seguir adiante `forward`, abrir em outro lugar `openElsewhere`, abrir e fechar `expand`, fechar `close`, mais ações `more` |
| Entender | Ajuda de termo `help`, informação `info`, aviso `warning`, erro `error`, sucesso `success` |
| Ler o dado | Alta `up`, baixa `down`, estável `flat`, data `date`, horário do dado `time` |
| Privacidade | Ocultar valores `hideValues`, mostrar valores `showValues` |

Se a ideia está na lista, use o nome, e não o desenho da Lucide. Ideia nova usada em mais de uma tela entra na lista, com o nome dela para o catálogo. Ícones de destino, como os do menu, ficam com o destino.

## Tamanho

Os valores estão em [Medidas](_gerado/size.md).

| Tamanho | Onde usar |
|---|---|
| `xs` | Dentro de selo, de chip e ao lado de texto pequeno |
| `sm` | Dentro de botão e de linha |
| `md` | O padrão: barra lateral, botão só de ícone e item de lista |
| `lg` | Botão grande e área de soltar arquivo |
| `xl` | Tela ou seção vazia |

A barra inferior do celular usa 22 px, fora da escala.

## Cor

`CntIcon` usa a cor do texto em volta. Para dar significado, passe um `CntTone`. Ver [Cor](cor.md#significado).

## Traço

O traço é o do desenho da Lucide e é igual em todo estado. O item ativo do menu se distingue pelo fundo, pela cor e pela marca ao lado. Os tokens `icon` e `iconActive`, de [Traço](_gerado/stroke.md), estão publicados e nenhum componente os lê.

## Acessibilidade

- **Ícone ao lado de texto é decorativo.** Deixe sem `label`, e o leitor de tela o ignora.
- **Ícone sozinho precisa de nome.** Passe `label` ou, se ele faz alguma coisa, use `CntIconButton`, que exige o nome e o mostra no balão.
- **Alvo de toque** de 44 px, mesmo com o desenho menor.
- **Contraste** de 3:1 quando o ícone é o que informa.

## Código

`CntIcon`, `CntIconSize` e `CntIcons` estão em [cnt_icon.dart](../../../lib/core/widgets/cnt_icon.dart).

```dart
const CntIcon(CntIcons.warning, size: CntIconSize.sm, tone: CntTone.warning)
```

Conferido em 2027-01-02.
