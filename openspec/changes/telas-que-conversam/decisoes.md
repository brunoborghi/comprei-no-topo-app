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
