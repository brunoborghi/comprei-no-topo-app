# Desenho

## 1. Contrato que não muda

`showCntCalendar({context, initialDate, firstDate, lastDate, helpText, confirmText, useRootNavigator, initialEntryMode})` devolve `Future<DateTime?>`: o dia escolhido, sem hora, ou `null` ao cancelar. O dia inicial fora dos limites abre no limite mais próximo, sem alterar o valor do formulário. `initialEntryMode` é um tipo do Material: a tarefa 1.2 decide, com Q-02, se o parâmetro sai ou ganha um tipo próprio, e ajusta quem chama.

## 2. Partes

- **Moldura:** `showCntDialog`, como hoje. Título (`helpText`), a data escolhida por extenso, o corpo e as ações Cancelar e `confirmText`, com `CntButton`.
- **Cabeçalho do mês:** mês e ano, botão que abre a escolha de ano, e duas setas (`CntIconButton`, com `CntTooltip`).
- **Grade:** sete colunas, cabeçalho dos dias da semana, dias do mês. Estados do dia: normal, hoje, escolhido, fora do limite (desativado), em foco, sob o ponteiro e pressionado. O realce segue a regra de respiro de `componentes.md`; a célula é um alvo próprio, com o tamanho de Q-01.
- **Escolha de ano:** conforme Q-03, limitada a `firstDate` e `lastDate`.
- **Digitação:** conforme Q-02.

## 3. Movimento

Tudo por `CntMotion.of(context)`. Abertura e fechamento são os do diálogo. Passagem de mês conforme Q-04. Troca entre grade e escolha de ano: troca direta, como o conteúdo de aba ("Conteúdo de aba troca direto"). Nenhuma duração escrita à mão.

## 4. Teclado e leitor de tela

- Setas movem o foco um dia ou uma semana; Page Up e Page Down, um mês; Home e End, início e fim da semana; Enter e Espaço escolhem; Esc cancela. O foco inicial é o dia escolhido.
- Passar do último dia visível troca o mês e mantém o foco.
- Cada dia é um botão com o rótulo da data por extenso, e diz se é hoje, se está escolhido e se está indisponível. A troca de mês é anunciada.
- A ordem de foco é: cabeçalho, grade (uma parada, com as setas por dentro) e ações.

## 5. Como conferir

- Testes de widget para cada estado, limite, tecla e para o movimento reduzido.
- Teste de Semantics para os rótulos e os anúncios.
- História com imagens clara e escura (`catalog_check.cjs`).
- Os testes de quem chama (`CntDateField`, intervalo, lançamento rápido, edição, Extrato, Imposto) passam sem mudança de expectativa, salvo a busca por widgets do Material.
- Conferência no Chrome e, se houver aparelho, com leitor de tela. O que não for conferido fica dito.
