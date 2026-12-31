# Decisões de calendario-proprio

## Decididas

| # | Assunto | Decisão |
|---|---|---|
| C-01 | Calendário próprio como mudança separada de `cume-movimento` | Pedido do responsável em 30/12/2026 |

## Perguntas em aberto

Todas são do responsável. A recomendação é de quem planejou.

| # | Pergunta | Recomendação |
|---|---|---|
| Q-01 | Tamanho da célula do dia e largura do calendário. O do Material usa célula de 48 px no toque. O tema tem alvo mínimo de 44 px | Célula de 44 px no toque e 36 px com ponteiro, pelos alvos que o tema já publica; a largura sai de sete células mais o respiro de `CntSpace` |
| Q-02 | Digitação da data: fica como um segundo modo dentro do calendário, como hoje, ou sai, já que `CntDateField` já aceita digitação no próprio campo? | Conferir primeiro se o campo aceita digitação em todos os usos. Se aceitar, tirar o modo: some a troca de altura, que é uma das exceções de hoje |
| Q-03 | Escolha de ano: lista de anos, como hoje, ou grade de anos e depois de meses? | Lista de anos, como hoje: é o que a pessoa já conhece e não cria tela nova |
| Q-04 | Passagem de mês com movimento: a grade desliza de lado, como hoje, ou troca esmaecendo? | Deslizar, em `base`, com a curva `standard`; troca direta com movimento reduzido |
| Q-05 | Primeiro dia da semana | Domingo, como o calendário de hoje em `pt_BR` |
| Q-06 | Onde o calendário abre em `>= 1200 px`: diálogo no meio, como hoje, ou popover preso ao campo? | Diálogo, como hoje. O popover é mudança de padrão e fica para outra proposta |
| Q-07 | Dias do mês vizinho na grade: aparecem esmaecidos ou ficam em branco? | Em branco, como hoje |
