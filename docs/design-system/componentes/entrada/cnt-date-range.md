# CntDateRange

Período de uma lista ou de um relatório: quatro atalhos e duas datas.

![CntDateRange no tema claro: um atalho escolhido, o fim antes do início e a versão do celular sem limite](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-date-range-claro.png#only-light)
![CntDateRange no tema escuro: um atalho escolhido, o fim antes do início e a versão do celular sem limite](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-date-range-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntdaterange%2Festados)

## Anatomia

1. **Atalhos:** Este mês, Mês anterior, Ano e Tudo.
2. **De** e **Até:** dois [CntDateField](cnt-date-field.md).

## Variantes

Uma forma só. As datas ficam lado a lado a partir de 324 px e empilham abaixo disso.

## Estados

| Estado | O que muda |
|---|---|
| O período é o de um atalho | O atalho fica escolhido |
| Período livre | Nenhum atalho escolhido |
| Uma data vazia | Não há limite daquele lado |
| Fim antes do início | Erro no campo Até: "Escolha uma data igual ou posterior à inicial." |

## Quando usar e quando não usar

Use para:

- limitar uma lista ou um relatório por data.

Não use para:

- uma data só: use [CntDateField](cnt-date-field.md);
- o período de um gráfico, que já tem opções fixas: use [CntSegmentedTabs](../navegacao/cnt-segmented-tabs.md).

Ouça `onValidityChanged` e não aplique enquanto for falso. O período invertido chega em `onChanged` como está, e a data inválida chega vazia, que quer dizer sem limite. `CntDateRange.isValid` confere só a ordem das datas.

## Acessibilidade

- **Teclado:** Tab percorre os atalhos e depois as datas. Nos atalhos, as setas movem o foco, e Enter escolhe.
- **Leitor de tela:** lê o atalho escolhido e cada campo pelo rótulo. O erro é anunciado.
- **Alvo de toque:** 44 px nos atalhos e 48 nos campos, no celular.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x3` entre os atalhos e as datas.

O resto vem de [CntSegmentedTabs](../navegacao/cnt-segmented-tabs.md) e de [CntDateField](cnt-date-field.md).

## Código

- Componente: [cnt_dates.dart](../../../../lib/core/widgets/cnt_dates.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntDateRange(
  value: (from: from, to: to),
  firstDate: DateTime(2000),
  lastDate: today,
  today: today,
  onChanged: changePeriod,
)
```

## Relacionados

- [CntDateField](cnt-date-field.md): cada uma das datas.
- [CntFilterBar](cnt-filter-bar.md): o painel onde o período costuma ficar.

Conferido em 2027-01-02.
