# CntSegmentedTabs

Escolha curta que muda o que um bloco mostra: período, escala ou visão. Todas as opções ficam à vista.

![CntSegmentedTabs no tema claro: do tamanho do texto, na largura toda, dentro de um card com uma opção desabilitada e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-segmented-tabs-claro.png#only-light)
![CntSegmentedTabs no tema escuro: do tamanho do texto, na largura toda, dentro de um card com uma opção desabilitada e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-segmented-tabs-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntsegmentedtabs%2Festados)

## Anatomia

1. **Trilho** cinza, com cantos arredondados.
2. **Opções**, lado a lado.
3. **Placa** clara, que desliza até a opção escolhida.

## Variantes

| Opção | Quando escolher |
|---|---|
| Do tamanho do texto | Ao lado de um título. É o padrão |
| `expand` | Na largura toda, no celular ou no topo de um painel |

Dentro de um card, o trilho perde a borda. `order` liga as opções ao modo Organizar: ver [CntArrangeCells](cnt-arrange-cells.md).

## Estados

| Estado | O que muda |
|---|---|
| Escolhida | Placa clara e texto forte |
| Nenhuma escolhida (`selected` nulo) | Sem placa, como num período livre. Sem exemplo no catálogo |
| Cursor em cima | Véu cinza |
| Desabilitada (`disabled`) | Esmaece e não abre |
| Não cabem na largura | Quebram em linhas com a mesma quantidade |

## Quando usar e quando não usar

Use para:

- duas a quatro opções de uma ou duas palavras.

Não use para:

- mais de cinco opções: use [CntFilterMenu](../entrada/cnt-filter-menu.md);
- dividir a tela em partes: use [CntUnderlineTabs](cnt-underline-tabs.md);
- um valor de formulário: use [CntChoiceChips](../entrada/cnt-choice-chips.md) ou [CntRadioGroup](../entrada/cnt-radio-group.md).

## Conteúdo

- As opções têm a mesma forma: "6 meses", "12 meses", "Tudo".

## Acessibilidade

- **Teclado:** Tab para em cada opção. As setas para os lados, Home e End movem o foco sem escolher. Enter e Espaço escolhem.
- **Leitor de tela:** lê a opção e se está escolhida. O grupo não tem nome: se fizer falta, envolva-o em `Semantics`.
- **Alvo de toque:** ao menos 44 px, com margem invisível. O desenho tem 36, ou 32 na densidade compacta.
- **Movimento reduzido:** a placa muda de lugar sem deslizar.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `elevated`, `card`, `borderSubtle`, `borderStrong`, `textPrimary`, `textSecondary`, `focus`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `label`, `labelStrong`.
- [Raio](../../fundamentos/_gerado/radius.md): `panel` no trilho e `control` na placa.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`.

## Código

- Componente: [cnt_tabs.dart](../../../../lib/core/widgets/cnt_tabs.dart)
- História: [navigation_stories.dart](../../../../lib/widgetbook/stories/navigation_stories.dart)

```dart
CntSegmentedTabs<int>(
  items: const [(id: 6, label: '6 meses'), (id: 12, label: '12 meses')],
  selected: months,
  onChanged: changePeriod,
)
```

## Relacionados

- [CntUnderlineTabs](cnt-underline-tabs.md): as abas da tela.
- [CntLensSwitch](cnt-lens-switch.md): um uso pronto, para a visão.

Conferido em 2027-01-02.
