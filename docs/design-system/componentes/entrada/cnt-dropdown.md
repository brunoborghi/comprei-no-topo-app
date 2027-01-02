# CntDropdown

Gatilho de lista para pôr dentro de um [CntFieldWell](cnt-field-well.md). É a peça de baixo de [CntSelectField](cnt-select-field.md).

![CntDropdown no tema claro: vazio, com valor e desabilitado, dentro da moldura de campo](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-dropdown-claro.png#only-light)
![CntDropdown no tema escuro: vazio, com valor e desabilitado, dentro da moldura de campo](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-dropdown-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntdropdown%2Festados)

## Anatomia

1. **Valor escolhido**, ou o convite (`hint`).
2. **Seta** para baixo.
3. **Lista** flutuante, a mesma de [CntActionMenu](../acoes/cnt-action-menu.md).

O rótulo e a borda são da moldura em volta.

## Variantes

| Opção | Quando escolher |
|---|---|
| `items` | Lista simples |
| `entries` | Lista com grupos e divisores |

## Estados

| Estado | O que muda |
|---|---|
| Foco | Quem desenha é a moldura. Fora de uma, o gatilho desenha o próprio anel |
| Desabilitado (`onChanged` nulo) | Não abre. Passe `enabled: false` à moldura para esmaecer |

## Quando usar e quando não usar

Use para:

- uma escolha que pode ficar vazia, com uma linha de conteúdo que [CntSelectField](cnt-select-field.md) não monta.

Não use para:

- o caso comum: use [CntSelectField](cnt-select-field.md), que já traz rótulo, erro e ajuda;
- filtrar uma lista: use [CntFilterMenu](cnt-filter-menu.md).

Hoje nenhuma tela o usa direto.

## Acessibilidade

- **Teclado:** Enter, Espaço ou as setas abrem. Esc fecha.
- **Leitor de tela:** a moldura dá o nome do campo. `label` dá nome à lista.
- **Alvo de toque:** a altura da moldura. Use `padding: EdgeInsets.zero` nela, para o poço inteiro responder ao toque.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `textPrimary`, `textSecondary`, `textTertiary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `body`.
- [Medidas](../../fundamentos/_gerado/size.md): `iconSm`.

## Código

- Componente: [cnt_fields.dart](../../../../lib/core/widgets/cnt_fields.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntFieldWell(
  label: 'Classe',
  padding: EdgeInsets.zero,
  child: CntDropdown<String>(
    value: assetClass,
    hint: const Text('Escolha uma classe'),
    items: items,
    onChanged: choose,
  ),
)
```

## Relacionados

- [CntSelectField](cnt-select-field.md): a mesma escolha, pronta para o formulário.

Conferido em 2027-01-02.
