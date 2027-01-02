# CntUnderlineTabs

Abas que trocam o conteúdo da tela. Um traço violeta marca a aba atual.

![CntUnderlineTabs no tema claro: com contagem, com ícone, com uma aba desabilitada, na fonte de títulos e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-underline-tabs-claro.png#only-light)
![CntUnderlineTabs no tema escuro: com contagem, com ícone, com uma aba desabilitada, na fonte de títulos e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-underline-tabs-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntunderlinetabs%2Festados)

## Anatomia

1. **Aba:** ícone opcional, nome e contagem opcional.
2. **Linha de base**, embaixo de todas.
3. **Traço**, que desliza até a aba escolhida. É um `CntSlidingMark`.

## Variantes

| Opção | O que muda | Quando escolher |
|---|---|---|
| `CntUnderlineTabs` | Aceita contagem em cada aba. No celular, as abas dividem a largura | A quantidade ajuda a decidir, como em movimentações |
| `CntUnderlineTabs.labels` | Sem contagem. As abas têm o tamanho do texto | Só o nome basta |
| `iconFor` | Um ícone por aba | O desenho é conhecido e há espaço |
| `display` | Letra maior, na fonte de títulos | A aba é o título da página |
| `expand` | Liga ou desliga a divisão da largura. Não tem efeito a partir de 768 px | O padrão da forma não serve |

`order` liga as abas ao modo Organizar. Ver [CntArrangeCells](cnt-arrange-cells.md).

## Estados

| Estado | O que muda |
|---|---|
| Escolhida | Texto forte e traço violeta |
| Cursor em cima e pressionada | Véu cinza |
| Desabilitada (`disabled`) | Esmaece e não abre |
| Não cabem na largura | A fila rola, a borda esmaece, e a aba escolhida aparece |

## Quando usar e quando não usar

Use para:

- dividir uma tela em partes do mesmo assunto.

Não use para:

- período, escala ou visão dentro de um bloco: use [CntSegmentedTabs](cnt-segmented-tabs.md);
- ir a outra tela: use [CntPathList](cnt-path-list.md) ou o menu;
- filtrar uma lista: use [CntFilterChip](../entrada/cnt-filter-chip.md).

Guarde a aba na URL quando a pessoa puder voltar a ela por um link.

## Conteúdo

- Nomes de uma ou duas palavras, substantivos: "Resumo", "Proventos".

## Acessibilidade

- **Teclado:** Tab para em cada aba. As setas para os lados, Home e End movem o foco sem abrir. Enter e Espaço abrem.
- **Leitor de tela:** lê o nome, a contagem e se está escolhida.
- **Alvo de toque:** ao menos 44 px de altura e de largura.
- **Escala:** com a letra muito ampliada, as abas quebram em linhas, em vez de rolar.
- **Movimento reduzido:** o traço muda de lugar sem deslizar.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `textPrimary`, `textSecondary`, `borderFaint`, `focus`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `body` e `bodyStrong`, e `heading` com `display`.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`, `iconSm`.
- [Traço](../../fundamentos/_gerado/stroke.md): `focus` no traço e `hairline` na linha.
- [Movimento](../../fundamentos/_gerado/motion.md): `base`.

## Código

- Componente: [cnt_tabs.dart](../../../../lib/core/widgets/cnt_tabs.dart). O traço está em [cnt_sliding_mark.dart](../../../../lib/core/widgets/cnt_sliding_mark.dart).
- História: [navigation_stories.dart](../../../../lib/widgetbook/stories/navigation_stories.dart)

```dart
CntUnderlineTabs<String>(
  items: const [
    (id: 'resumo', label: 'Resumo', count: null),
    (id: 'proventos', label: 'Proventos', count: 12),
  ],
  selected: tab,
  onChanged: openTab,
)
```

## Relacionados

- [CntSegmentedTabs](cnt-segmented-tabs.md): escolha curta dentro da aba.
- [CntTabButton](cnt-tab-button.md): uma aba sozinha.

Conferido em 2027-01-02.
