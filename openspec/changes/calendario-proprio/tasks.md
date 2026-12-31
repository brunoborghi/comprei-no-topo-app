# Tarefas

## 0. Antes

- [x] 0.1 Respostas do responsável registradas em `decisoes.md` (C-02 a C-09), em 31/12/2026.

## 1. Calendário

- [ ] 1.1 Inventário do que o calendário de hoje faz, por teste: limites, dia inicial fora do limite, textos, teclado, leitor de tela. Os testes passam com o do Material e ficam como contrato.
- [ ] 1.2 `initialEntryMode` sai de `showCntCalendar` (C-03); ajustar quem chama.
- [ ] 1.3 Grade do mês, cabeçalho e estados do dia, com os componentes e as medidas do sistema.
- [ ] 1.4 Passagem de mês por botão, gesto e teclado: a grade desliza em `base` (C-05) e troca direto com movimento reduzido.
- [ ] 1.5 Escolha de ano por lista (C-04).
- [ ] 1.6 Sem modo de digitação (C-03): conferir por teste que `CntDateField` aceita a data digitada em todos os usos.
- [ ] 1.7 Teclado e Semantics de design 4, com testes.
- [ ] 1.8 `showCntCalendar` passa a abrir o calendário próprio; `_CalendarMotion`, `_StillMonths` e `_StillMonthsPhysics` saem.

## 2. Fechamento

- [ ] 2.1 História de `CntCalendar` e imagens clara e escura, do CI Linux.
- [ ] 2.2 `material_check.cjs` recusa `DatePickerDialog`, `showDatePicker`, `CalendarDatePicker` e `showDateRangePicker` em `lib`.
- [ ] 2.3 `padroes.md` sem a exceção do calendário; `componentes.md` com o calendário.
- [ ] 2.4 `flutter analyze`, `flutter test`, verificadores de design e arquitetura, `openspec validate calendario-proprio --strict`.
- [ ] 2.5 Conferência no Chrome, nos dois temas, com e sem movimento reduzido. Leitor de tela em aparelho, se houver; se não, dito como não conferido.
- [ ] 2.6 Conferência do responsável e arquivamento.
