# CntFilterMenu

Botão que abre uma lista e guarda uma escolha. Serve para filtrar ou ordenar em pouco espaço.

![CntFilterMenu no tema claro: normal, ativo, com prefixo e desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-filter-menu-claro.png#only-light)
![CntFilterMenu no tema escuro: normal, ativo, com prefixo e desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-filter-menu-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntfiltermenu%2Festados)

## Anatomia

1. **Ícone**, opcional.
2. **Prefixo** (`prefix`), opcional, e o **valor escolhido**: "Ordenar: Saldo".
3. **Seta** para baixo.
4. **Lista** de opções, a mesma de [CntActionMenu](../acoes/cnt-action-menu.md), com a atual marcada.

## Variantes

Uma forma só. `compact` esconde o prefixo quando falta largura.

## Estados

| Estado | O que muda |
|---|---|
| Normal | Botão secundário |
| Ativo (`active`) | Fundo violeta suave: a lista da tela está filtrada por este menu |
| Desabilitado (`enabled` falso) | Esmaece |

O catálogo não mostra a lista aberta nesta história. Ela está em [CntSelectField](cnt-select-field.md).

## Quando usar e quando não usar

Use para:

- ordenar uma lista;
- um filtro com mais de cinco opções.

Não use para:

- poucas opções que cabem à vista: use [CntSegmentedTabs](../navegacao/cnt-segmented-tabs.md) ou [CntFilterChip](cnt-filter-chip.md);
- vários filtros juntos: use [CntFilterBar](cnt-filter-bar.md);
- campo de formulário: use [CntSelectField](cnt-select-field.md);
- disparar ações: use [CntActionMenu](../acoes/cnt-action-menu.md).

Ordenação não é filtro. Nela, deixe `active` desligado.

## Conteúdo

- `tooltip` diz o que o menu muda: "Filtrar por classe".
- "Todas" é uma opção como as outras, com chave nula.

## Acessibilidade

- **Teclado:** Enter ou Espaço abrem, e o foco vai para a opção atual. Setas percorrem, Enter escolhe e Esc fecha. O foco volta ao botão.
- **Leitor de tela:** lê o valor no botão e o texto de `tooltip`, que também dá nome à lista.
- **Alvo de toque:** ao menos 44 px, com margem invisível.

## Tokens

Usa os tokens de [CntButton](../acoes/cnt-button.md), na variante secundária em `sm`, e os da lista de [CntActionMenu](../acoes/cnt-action-menu.md).

## Código

- Componente: [cnt_filter_bar.dart](../../../../lib/core/widgets/cnt_filter_bar.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntFilterMenu<String?>(
  tooltip: 'Filtrar por classe',
  prefix: 'Classe',
  options: const {null: 'Todas', 'fiis': 'FIIs'},
  selected: assetClass,
  active: assetClass != null,
  onSelected: filter,
)
```

## Relacionados

- [CntFilterBar](cnt-filter-bar.md): vários filtros num painel.
- [CntSelectField](cnt-select-field.md): a mesma lista, num formulário.

Conferido em 2027-01-02.
