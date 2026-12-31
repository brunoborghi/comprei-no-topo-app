# Calendário próprio do sistema

## Por quê

O calendário de `showCntCalendar` é o `DatePickerDialog` do Material dentro do diálogo do sistema. Ele é a última camada do app que não segue a coreografia do Cume, e não há como ajustá-lo por fora:

- a altura do diálogo, ao trocar entre calendário e digitação, e a seta do título, ao abrir a lista de anos, levam 200 ms fixos, também com movimento reduzido;
- os botões internos (setas de mês e digitação) usam o tooltip do Material, com 150 e 75 ms, sem ler a preferência de movimento do app;
- a passagem de mês só respeita o movimento reduzido por uma física de rolagem feita para contornar o Material (`_StillMonthsPhysics`).

As três exceções estão escritas em [padroes.md](../../../docs/design-system/padroes.md), seção 5.1, aceitas em P-17 e P-25 de [cume-movimento](../archive/2026-12-31-cume-movimento/decisoes.md). O responsável pediu, em 30/12/2026, que o calendário próprio fosse uma proposta separada. É esta.

## O que muda

- `showCntCalendar` mantém a assinatura e o resultado (um dia, ou nada ao cancelar) e passa a abrir um calendário desenhado com os componentes do sistema: `CntIconButton`, `CntButton`, `CntTooltip`, `CntTextField`, `CntMotion`, `CntSpace`, `CntRadius` e as cores por papel.
- O calendário cobre o que o do Material cobre hoje: grade do mês, passagem de mês por botão, por gesto e por teclado, escolha de ano, digitação da data em `DD/MM/AAAA`, limites de primeiro e último dia, dia de hoje marcado, dia escolhido marcado, e os textos em português que já existem.
- Todo movimento vem de `CntMotion.of(context)`: nada com movimento reduzido.
- A exceção do calendário sai de `padroes.md`, e `material_check.cjs` passa a recusar `DatePickerDialog`, `showDatePicker`, `CalendarDatePicker` e `showDateRangePicker` em `lib`.
- `_CalendarMotion`, `_StillMonths` e `_StillMonthsPhysics` saem.

## O que não muda

- Nenhuma regra de negócio, rota HTTP, schema Firestore ou cálculo.
- Quem chama `showCntCalendar` (`CntDateField` e o intervalo de datas em `cnt_dates.dart`, e por eles o lançamento rápido, a edição de lançamento, o Extrato e as configurações do Imposto) não muda.
- O intervalo de datas continua sendo dois campos, cada um com o seu calendário. Um calendário de intervalo numa grade só não entra aqui.

## Impacto

- Código: `lib/core/widgets/cnt_calendar.dart` (reescrito), história e imagens de referência de `CntCalendar`, testes.
- Especificação: `shell-and-design-system`.
- Documentos: `padroes.md`, `componentes.md`.
- Risco: acessibilidade. O calendário do Material traz leitura por leitor de tela e navegação por teclado prontas; o próprio precisa das duas, com teste, antes de substituir.

## Antes de executar

As medidas e os textos que o tema não define estão em [decisoes.md](decisoes.md) como perguntas ao responsável. Nenhuma tarefa de tela começa sem as respostas.
