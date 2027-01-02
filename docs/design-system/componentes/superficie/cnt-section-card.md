# CntSectionCard

Uma seção da tela: título, ação, conteúdo e rodapé numa superfície. É o bloco mais comum do app.

![CntSectionCard no tema claro: seção completa, com contagem e rodapé, aberta e fechada, sem cabeçalho, dentro de outra superfície, em destaque, em área estreita e carregando no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-section-card-claro.png#only-light)
![CntSectionCard no tema escuro: seção completa, com contagem e rodapé, aberta e fechada, sem cabeçalho, dentro de outra superfície, em destaque, em área estreita e carregando no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-section-card-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntsectioncard%2Festados)

## Anatomia

1. **Título**, opcional, lido como cabeçalho.
2. **Contagem** (`count`), opcional, ao lado do título.
3. **Subtítulo**, opcional, em uma linha de apoio.
4. **Ação** (`action`), opcional, à direita do título. Ocupa até 56% da largura.
5. **Conteúdo.**
6. **Rodapé** (`footer`), opcional, depois de um [CntDivider](cnt-divider.md).

## Variantes

| Variante | O que muda | Quando escolher |
|---|---|---|
| Padrão | Card com borda | Uma seção da página |
| `tone` | Os tons de [CntCardSurface](cnt-card-surface.md) | Destacar uma seção, ou marcar a área de perigo |
| `embedded` | Sem superfície. Aceita só o tom `standard` | Seção dentro de um card, de um painel ou de uma camada |
| `collapsible` | O título abre e fecha o conteúdo. Exige título | Conteúdo de consulta eventual |

`initiallyExpanded` diz se a seção recolhível começa aberta. `rememberAs` guarda a escolha enquanto a página existir.

## Estados

| Estado | O que muda |
|---|---|
| Carregando (`loadingPlaceholder`) | O esqueleto entra no lugar do conteúdo, e o cabeçalho continua. A espera é a de [CntPending](../retorno/cnt-pending.md) |
| Aberta e fechada | A seta gira e o conteúdo entra ou sai. Ver [CntDisclosure](cnt-disclosure.md) |
| Área estreita | A ação desce para baixo do título |

**Quando a ação desce.** Com `minInlineWidth`, quando o card fica mais estreito que esse valor; o limite cresce com o tamanho do texto. Sem ele, quando a janela tem menos de 768 px, quando o card tem menos de 840 ou quando o texto está ampliado.

A margem interna é a da densidade. Numa janela com menos de 640 px, é `x4`.

## Quando usar e quando não usar

Use para:

- cada assunto de uma página, com um título curto;
- um assunto dentro de um painel, com `embedded`.

Não use para:

- um item de uma lista de atalhos: use [CntLinkCard](cnt-link-card.md);
- conteúdo sem título: use [CntCardSurface](cnt-card-surface.md);
- várias perguntas em sequência, que abrem e fecham: use `CntDisclosureGroup`, em [CntDisclosure](cnt-disclosure.md).

## Conteúdo

- O título é um substantivo curto: "Alocação por classe".
- Até duas ações à vista. As demais vão para `CntActionMenu`.
- O subtítulo diz o período, a base ou a unidade. Não repete o título.

## Acessibilidade

- **Teclado:** a seção não recebe foco. A ação e o conteúdo recebem. Na recolhível, o título recebe foco, e Enter e Espaço abrem e fecham.
- **Leitor de tela:** o título é um cabeçalho, e a pessoa pula de seção em seção por ele. Ao carregar, ouve "Carregando" e o nome da seção.
- **Alvo de toque:** na recolhível, o cabeçalho tem ao menos 44 px de altura.
- **Texto ampliado:** a ação desce antes de apertar o título.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `sectionTitle` e `caption`.
- [Densidade](../../fundamentos/_gerado/density.md): `cardPadding` e `titleGap`.
- [Espaço](../../fundamentos/_gerado/space.md): `x1`, `x2`, `x3` e `x4`.
- Cores, borda e canto: os de [CntCardSurface](cnt-card-surface.md).

## Código

- Componente: [cnt_primitives.dart](../../../../lib/core/widgets/cnt_primitives.dart)
- História: [surface_stories.dart](../../../../lib/widgetbook/stories/surface_stories.dart)

```dart
CntSectionCard(
  title: 'Alocação por classe',
  subtitle: 'Peso na carteira',
  action: CntButton.ghost(label: 'Ver metas', onPressed: openTargets),
  child: chart,
)
```

## Relacionados

- [CntCardSurface](cnt-card-surface.md): a superfície, sem cabeçalho.
- [CntDisclosure](cnt-disclosure.md): abre e fecha fora de um card.
- [CntPending](../retorno/cnt-pending.md): a espera por trás de `loadingPlaceholder`.

Conferido em 2027-01-02.
