# CntSelectField

Campo para escolher um valor entre opções conhecidas. Abre uma lista ao toque.

![CntSelectField no tema claro: normal, com erro, sem escolha, somente leitura, desabilitado e com a lista aberta em grupos](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-select-field-claro.png#only-light)
![CntSelectField no tema escuro: normal, com erro, sem escolha, somente leitura, desabilitado e com a lista aberta em grupos](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-select-field-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntselectfield%2Festados)

## Anatomia

1. **Moldura** de [CntFieldWell](cnt-field-well.md), com rótulo e linha de apoio.
2. **Valor escolhido** ou, sem escolha, o convite de `placeholder`.
3. **Seta** para baixo.
4. **Lista** flutuante, ao menos tão larga quanto o campo. A opção atual tem fundo violeta suave e um tique.

## Variantes

Uma forma só. `groups` divide a lista em grupos com nome, quando há muitas opções de tipos diferentes.

## Estados

| Estado | O que muda |
|---|---|
| Sem escolha | O convite aparece em cinza |
| Erro | O de [CntFieldWell](cnt-field-well.md) |
| Somente leitura (`onChanged` nulo) | Cadeado, e a lista não abre. O valor continua legível |
| Desabilitado (`enabled` falso) | Esmaece |

## Quando usar e quando não usar

Use para:

- escolher um valor num formulário, com quatro opções ou mais.

Não use para:

- poucas opções que cabem à vista: use [CntRadioGroup](cnt-radio-group.md) ou [CntChoiceChips](cnt-choice-chips.md);
- uma lista longa em que se procura pelo nome: use [CntCombobox](cnt-combobox.md);
- filtrar uma lista: use [CntFilterMenu](cnt-filter-menu.md);
- disparar ações: use [CntActionMenu](../acoes/cnt-action-menu.md).

## Conteúdo

- O convite diz o que escolher: "Escolha uma classe".
- As opções são substantivos curtos, na ordem em que a pessoa procura.

## Acessibilidade

- **Teclado:** Enter, Espaço ou as setas abrem. Dentro da lista, setas percorrem, Enter escolhe e Esc fecha. O foco volta ao campo.
- **Leitor de tela:** lê o rótulo e o valor. Na lista, a opção atual é lida como marcada.
- **Alvo de toque:** 48 px de altura no celular, e 44 por linha da lista.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `body`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `primarySoft` e `primary` na opção atual, `textTertiary` no convite e `textSecondary` na seta.

O resto vem de [CntFieldWell](cnt-field-well.md) e da lista de [CntActionMenu](../acoes/cnt-action-menu.md).

## Código

- Componente: [cnt_controls.dart](../../../../lib/core/widgets/cnt_controls.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntSelectField<String>(
  label: 'Classe',
  options: const {'acoes': 'Ações BR', 'fiis': 'FIIs'},
  placeholder: 'Escolha uma classe',
  value: assetClass,
  onChanged: (value) => setState(() => assetClass = value),
)
```

## Relacionados

- [CntDropdown](cnt-dropdown.md): a lista sem o campo pronto.
- [CntRadioGroup](cnt-radio-group.md): todas as opções à vista.
- [CntCombobox](cnt-combobox.md): escolhe digitando.

Conferido em 2027-01-02.
