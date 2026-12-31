# Tarefas

## 0. Antes

- [x] 0.1 Respostas do responsável registradas em `decisoes.md` (C-02 a C-09), em 31/12/2026.

## 1. Calendário

- [x] 1.1 Inventário do que o calendário de hoje faz, por teste: limites, dia inicial fora do limite, textos, teclado, leitor de tela. Os testes passam com o do Material e ficam como contrato.
- [x] 1.2 `initialEntryMode` sai de `showCntCalendar` (C-03); ajustar quem chama.
- [x] 1.3 Grade do mês, cabeçalho e estados do dia, com os componentes e as medidas do sistema.
- [x] 1.4 Passagem de mês por botão, gesto e teclado: a grade desliza em `base` (C-05) e troca direto com movimento reduzido.
- [x] 1.5 Escolha de ano por lista (C-04).
- [x] 1.6 Sem modo de digitação (C-03): conferir por teste que `CntDateField` aceita a data digitada em todos os usos.
- [x] 1.7 Teclado e Semantics de design 4, com testes.
- [x] 1.8 `showCntCalendar` passa a abrir o calendário próprio; `_CalendarMotion`, `_StillMonths` e `_StillMonthsPhysics` saem.

## 2. Fechamento

- [x] 2.1 História de `CntCalendar` e imagens clara e escura, do CI Linux. A história está pronta; faltam as duas imagens de `showCntCalendar`.
- [x] 2.2 `material_check.cjs` recusa `DatePickerDialog`, `showDatePicker`, `CalendarDatePicker` e `showDateRangePicker` em `lib`.
- [x] 2.3 `padroes.md` sem a exceção do calendário; `componentes.md` com o calendário.
- [x] 2.4 `flutter analyze`, `flutter test`, verificadores de design e arquitetura, `openspec validate calendario-proprio --strict`.
- [x] 2.5 Conferência no Chrome, nos dois temas, com e sem movimento reduzido. Leitor de tela em aparelho, se houver; se não, dito como não conferido.
- [x] 2.6 Arquivamento em 31/12/2026, pedido pelo responsável ("Arquivar agora"), sem conferência dele no app. Ficam para ele rever: CQ-01, CQ-02 e o tooltip "Escolher ano" sobre a data por extenso.
