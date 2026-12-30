# Decisões

Respondidas pelo responsável em 30/12/2026, por questionário, depois de ver a auditoria e as maquetes de Risco e metas e de Proventos nas duas vozes.

| # | Pergunta | Resposta |
|---|---|---|
| T-01 | Qual é a voz das telas | A da Travessia: toda tela abre com uma frase calculada pelos dados. A voz seca, só com rótulos, deixa de ser a abertura |
| T-02 | O que acontece com o número principal onde ele já existe | Fica. A frase entra acima, e o número mantém o tamanho e a posição entre os indicadores |
| T-03 | Quais telas entram | Todas: Visão geral, Pendências, Meus ativos, Raio-X, Proventos, Extrato, Risco e metas, Mercado, Panorama, Explorar, Independência e Imposto de Renda. O risco de rever Mercado, Panorama e Explorar depois da Brapi foi aceito |
| T-04 | Próximos passos fora da Travessia | Não. Cada tela ganha caminhos próprios, até três, tirados dos dados dela. Os próximos passos da Travessia continuam só na página dela, e a regra atual fica |
| T-05 | O texto da frase de cada tela | Aprovado em questionário, tela por tela, para Visão geral, Meus ativos, Proventos, Extrato, Risco e metas, Raio-X, Mercado, Panorama (Notícias), Explorar (Buscar e Fundos), Independência, Imposto de Renda e Pendências: vale a tabela de design.md, seção 3. As frases do Comparador, dos Alertas e do Boletim Focus não foram vistas uma a uma: seguem a tabela e são revistas nas capturas da onda 8 |
| T-06 | Frase da Independência | A que já existe em `cnt_readouts.dart` ("Você chega lá em 2040, aos 51 anos."), no lugar de "Prazo estimado: 2040". O ano sai com valores ocultos |

## Perguntas em aberto

O executor não escolhe: para na tarefa, registra aqui o que achou e segue com as tarefas que não dependem da resposta.

| # | Pergunta | Recomendação de quem planejou |
|---|---|---|
| Q-02 | "Patrimônio total" (Visão geral), "Saldo em ativos" (Meus ativos), "Patrimônio hoje" (Travessia) e "Saldo da carteira" (Independência) são a mesma conta? A auditoria não verificou | Se a tarefa 1.9 mostrar que são a mesma conta, um nome só: "Patrimônio". Se forem contas diferentes, cada nome diz a diferença ("Patrimônio" e "Saldo em ativos, sem caixa", por exemplo) |
| Q-03 | Nas telas sem número principal (Risco e metas, Extrato, Pendências, Panorama, Explorar), a frase usa o estilo `lead` ou um estilo de cartaz? | `lead`, o mesmo da nota da Travessia, em todas as telas. Tamanho único evita uma segunda regra |
| Q-04 | A contagem de compras em travessia só existe depois que a Travessia foi aberta na sessão, porque só ela pede os preços (`journey-and-milestones`, "Avaliação de preços sob demanda"). Meus ativos e Risco e metas devem pedir os preços quando a contagem falta, com até 40 consultas? | Não pedir. O caminho aparece depois da primeira visita à Travessia e some quando a carteira muda de revisão. É o que a onda 1 fez |
| Q-05 | Com valores ocultos, a frase da Independência ainda distingue "Você já chegou lá." de "A meta fica depois do período projetado.". Hoje o painel mostra sempre a mesma frase, sem dizer se a meta foi alcançada. Isso pode aparecer? | Manter a função como está (T-06): nem o ano nem um valor aparecem. Se for sensível, a frase some com os valores ocultos |
| Q-06 | A tabela não traz o adjetivo da concentração nas pontas nem o texto de alguns casos de borda. A onda 1 usou: "Concentração baixa" para "Diversificada" e "Concentração alta" para "Concentrada"; "Nenhum alerta ativo, 1 disparado."; "VALE3 está na máxima de 52 semanas."; "igual a 2025" sem variação; "40 ativos carregados" quando há mais páginas; nenhuma frase no Comparador com empate ou DY ausente. Servem? | Sim. Rever nas capturas da onda 8, com as frases que T-05 deixou para lá |

### Achado da tarefa 1.9 (Q-02)

Pela leitura do código, não são todas a mesma conta. Nada foi renomeado.

| Nome | De onde sai | Quando difere |
|---|---|---|
| "Patrimônio total" (Visão geral) | `summary.totalBalanceBrl`, a soma de `balanceBrl` de todos os ativos | Vira "Patrimônio parcial" quando falta preço |
| "Saldo em ativos" (Meus ativos) | `PositionInsights.visibleBalance`, a mesma soma, só das posições mostradas | Com filtro, vira "Saldo filtrado" |
| "Saldo da carteira" (Independência) | `summary.totalBalanceBrl`, sem ficar abaixo de zero | No modo manual, vira "Saldo simulado" |
| "Patrimônio hoje" (Travessia) | O último ponto da série mensal de `WealthHistory` | Se o mês corrente não tem ponto, por exemplo quando falta preço de um ativo, é o fechamento do mês anterior |

As três primeiras coincidem sem filtro e fora do modo manual. A quarta pode ser de outra data. O app não registra caixa: "sem caixa" não descreve nenhuma delas.
