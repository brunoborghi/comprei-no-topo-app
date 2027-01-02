# CntChoiceChips

Escolha única entre valores curtos, em linha.

![CntChoiceChips no tema claro: quatro percentuais com um escolhido, sem escolha e desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-choice-chips-claro.png#only-light)
![CntChoiceChips no tema escuro: quatro percentuais com um escolhido, sem escolha e desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-choice-chips-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntchoicechips%2Festados)

## Anatomia

1. **Chips**, um por opção. Cada um é um [CntFilterChip](cnt-filter-chip.md).
2. **Marca** antes do texto (`leading`), opcional.

O nome do grupo não aparece na tela. Escreva-o acima, se fizer falta.

## Variantes

Uma forma só. Os chips passam para a linha de baixo quando não cabem.

## Estados

| Estado | O que muda |
|---|---|
| Escolhido | Fundo violeta suave e texto violeta |
| Sem escolha (`value` nulo) | Todos com contorno |
| Desabilitado (`onChanged` nulo) | Todos esmaecem |

## Quando usar e quando não usar

Use para:

- três a seis valores curtos, como um rendimento desejado.

Não use para:

- trocar a visão da tela: use [CntSegmentedTabs](../navegacao/cnt-segmented-tabs.md);
- opções com texto longo: use [CntRadioGroup](cnt-radio-group.md);
- mais de uma escolha: use [CntFilterChip](cnt-filter-chip.md) com `multi`;
- um número livre: use [CntNumberField](cnt-number-field.md).

## Conteúdo

- Cada opção traz a unidade: "6%", "12 meses".
- `label` nomeia o grupo para o leitor de tela: "Rendimento desejado".

## Acessibilidade

- **Teclado:** o grupo é uma parada só do Tab. As setas mudam a escolha.
- **Leitor de tela:** lê o nome do grupo e cada chip como opção de escolha única.
- **Alvo de toque:** 44 px de altura, com margem invisível.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x2` entre os chips.

O resto vem de [CntFilterChip](cnt-filter-chip.md).

## Código

- Componente: [cnt_choice.dart](../../../../lib/core/widgets/cnt_choice.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntChoiceChips<int>(
  label: 'Rendimento desejado',
  options: const {4: '4%', 6: '6%', 8: '8%'},
  value: target,
  onChanged: choose,
)
```

## Relacionados

- [CntRadioGroup](cnt-radio-group.md): a mesma escolha, uma por linha.
- [CntFilterChip](cnt-filter-chip.md): o chip sozinho.

Conferido em 2027-01-02.
