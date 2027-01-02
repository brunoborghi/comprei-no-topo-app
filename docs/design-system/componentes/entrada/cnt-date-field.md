# CntDateField

Campo de data, que se digita, se cola ou se escolhe no calendário.

![CntDateField no tema claro: vazio, com valor, com erro e sem edição](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-date-field-claro.png#only-light)
![CntDateField no tema escuro: vazio, com valor, com erro e sem edição](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-date-field-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntdatefield%2Festados)

## Anatomia

1. **Moldura** de [CntFieldWell](cnt-field-well.md).
2. **Data**, no formato dia, mês e ano. As barras entram sozinhas.
3. **Botão do calendário**, à direita.

## Variantes

Uma forma só. O botão abre o calendário de `showCntCalendar`, limitado a `firstDate` e `lastDate`.

## Estados

| Estado | O que muda |
|---|---|
| Vazio | Mostra o formato esperado |
| Data inválida | "Use uma data válida, como 12/03/2026." Aparece ao sair do campo |
| Fora do período | O campo diz quais datas valem |
| Somente leitura (`onChanged` nulo) | Cadeado e fundo cinza. O catálogo chama este exemplo de "Desabilitado" |
| Desabilitado (`enabled` falso) | Esmaece. Sem exemplo no catálogo |

## Quando usar e quando não usar

Use para:

- a data de um evento: operação, pagamento, vencimento.

Não use para:

- um período de filtro: use [CntDateRange](cnt-date-range.md).

`onChanged` só recebe data completa e dentro do período. Enquanto o texto é inválido, `onValidityChanged` avisa: não grave nem aplique.

## Conteúdo

- O rótulo diz de que data se trata: "Data da operação", e não só "Data".

## Acessibilidade

- **Teclado:** a data inteira pode ser digitada sem abrir o calendário. Uma barra depois de um dígito completa o zero. Tab leva ao botão do calendário.
- **Colar:** aceita outros formatos, entre eles ano, mês e dia.
- **Leitor de tela:** lê o rótulo e a data. O botão diz "Abrir calendário de" e o nome do campo.
- **Alvo de toque:** 48 px de altura no celular.

## Tokens

Usa os tokens de [CntFieldWell](cnt-field-well.md) e de [CntIconButton](../acoes/cnt-icon-button.md). Não tem medida nem cor próprias.

## Código

- Componente: [cnt_dates.dart](../../../../lib/core/widgets/cnt_dates.dart). O calendário está em [cnt_calendar.dart](../../../../lib/core/widgets/cnt_calendar.dart).
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntDateField(
  label: 'Data da operação',
  value: date,
  firstDate: DateTime(2000),
  lastDate: today,
  onChanged: (value) => setState(() => date = value),
  errorText: dateError,
)
```

## Relacionados

- [CntDateRange](cnt-date-range.md): duas datas e os atalhos.
- [CntTextField](cnt-text-field.md): texto sem formato.

Conferido em 2027-01-02.
