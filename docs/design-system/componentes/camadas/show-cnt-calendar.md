# showCntCalendar

A escolha de um dia, num diálogo em português. Devolve a data, ou nada quando a pessoa cancela.

![showCntCalendar no tema claro: o calendário com ponteiro, no toque e com a lista de anos](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/show-cnt-calendar-claro.png#only-light)
![showCntCalendar no tema escuro: o calendário com ponteiro, no toque e com a lista de anos](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/show-cnt-calendar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fcamadas%2Fshowcntcalendar%2Festados)

## Anatomia

1. **Título** (`helpText`), como "Data da operação".
2. **Dia escolhido**, por extenso.
3. **Mês e ano**, que abrem a lista de anos.
4. **Setas** do mês anterior e do próximo.
5. **Grade** do mês, a partir do domingo.
6. **Cancelar** e **Selecionar**.

Abre com [showCntDialog](show-cnt-dialog.md), que dá o véu e a sombra (`CntElevation.floating`).

## Variantes

| Aparelho | O que muda |
|---|---|
| Toque | Células de 44 px, sem vão |
| Ponteiro | Células de 36 px, com vão |

A célula depende da plataforma, e não da largura, e cresce com o tamanho do texto.

**Largura da tela.** É sempre um diálogo no centro, também no celular. Numa janela com menos de 768 px, a margem interna diminui.

## Estados

| Estado | Aparência |
|---|---|
| Escolhido | Fundo violeta cheio |
| Hoje, e este ano na lista | Contorno violeta |
| Fora do período (`firstDate` a `lastDate`) | Apagado, sem resposta ao toque |
| Lista de anos | No lugar da grade, com a mesma altura |

Os dias do mês vizinho ficam em branco. Se `initialDate` está fora do período, o calendário abre no limite mais próximo, e nada muda até a pessoa confirmar.

## Quando usar e quando não usar

Use para:

- o dia de uma operação, de um provento ou de um filtro. `CntDateField` já abre este calendário e aceita a data digitada.

Não use para:

- um período comum: use `CntDateRange`;
- mês ou ano apenas: use uma lista;
- o seletor de data do Material: o verificador recusa.

## Conteúdo

- O título diz de que data se trata.
- `confirmText` só muda quando "Selecionar" não serve.

## Acessibilidade

- **Teclado:** a grade é uma parada só do Tab. As setas andam por dia e por semana, Page Up e Page Down por mês, Home e End até a ponta da semana. Enter e Espaço escolhem sem fechar. Esc cancela.
- **Leitor de tela:** cada dia é um botão com a data por extenso, e diz se é hoje, se está escolhido e se está indisponível. A troca de mês é anunciada.
- **Gesto:** no toque, deslizar a grade muda o mês. As setas fazem o mesmo.
- **Movimento reduzido:** a troca de mês é imediata.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `pageTitle`, `bodyStrong`, `sectionTitle`, `label` e `labelStrong`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `primaryButtonBg`, `textOnPrimary`, `primary`, `textPrimary` e `textSecondary`.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`. [Densidade](../../fundamentos/_gerado/density.md): `controlHeight`. [Raio](../../fundamentos/_gerado/radius.md): `control`. [Traço](../../fundamentos/_gerado/stroke.md): `emphasis`.
- [Espaço](../../fundamentos/_gerado/space.md): `x1`, `x1_5`, `x2`, `x3`, `x4`, `x5` e `x6`. [Movimento](../../fundamentos/_gerado/motion.md): `base` e `standard`.

## Código

- Componente: [cnt_calendar.dart](../../../../lib/core/widgets/cnt_calendar.dart)
- História: [layer_stories.dart](../../../../lib/widgetbook/stories/layer_stories.dart)

```dart
final day = await showCntCalendar(
  context: context,
  initialDate: date,
  firstDate: first,
  lastDate: today,
  helpText: 'Data da operação',
);
```

## Relacionados

- [showCntDialog](show-cnt-dialog.md): a camada por baixo.

Conferido em 2027-01-02.
