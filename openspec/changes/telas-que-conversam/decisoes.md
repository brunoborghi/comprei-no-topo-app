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
| T-07 | Os nomes do patrimônio (Q-02) | Um nome só para as três contas iguais: "Patrimônio" (`CntTerm.patrimonio`) na Visão geral, em Meus ativos e na Independência. Com filtro, "Patrimônio filtrado". No modo manual, "Patrimônio simulado". Falta preço, "Patrimônio parcial". Na Travessia, "Patrimônio no último fechamento". "Patrimônio acumulado", na Independência, é projeção e fica |
| T-08 | Estilo da frase (Q-03) | `lead` em todas as telas |
| T-09 | Contagem de compras em travessia sem os preços (Q-04) | Não pedir preços fora da Travessia |
| T-10 | Frase da Independência com valores ocultos (Q-05) | A frase some com os valores ocultos (T-21) |
| T-11 | Textos de borda da onda 1 (Q-06) | Os textos de borda da onda 1 ficam, menos os que T-15, T-20 e T-22 mudam |
| T-12 | Mercado: de onde vem a máxima de 52 semanas (Q-07) | Pela Brapi. Até lá a frase traz só o peso na carteira, e o requisito diz isso |
| T-13 | Mercado: altura do gráfico (Q-08) | Deixar como está |
| T-14 | Panorama: manchete repetida (Q-09) | O painel não repete a manchete que abre a página. A frase termina com ponto. O Focus de fonte ilustrativa continua sem frase, e a frase continua dentro da seção |
| T-15 | Proventos: janeiro, ano sem renda e próximo pagamento (Q-10) | "Todos os meses" só a partir de três meses. Antes disso, "Renda em 1 mês de 2027.". Ano sem renda de quem já recebeu: "Nenhum provento em 2027 até agora." ou, no ano que acabou, "Nenhum provento em 2024.". O caminho do próximo pagamento só aparece sem a data no indicador A receber, que sempre a mostra: o caminho saiu. Mapa anual sem frase |
| T-16 | Extrato: soma e caminho (Q-11) | A frase fecha a soma: "102 movimentações: 8 compras, 91 proventos, 1 aporte e 2 a receber.". O caminho "N pagamentos a receber" some quando a seção está na mesma tela, o que acontece sempre: o caminho saiu |
| T-17 | Visão geral: percentual repetido na nota do gráfico (Q-12) | A nota do último ponto do gráfico não traz a distância do topo quando a frase já a disse. A frase continua depois do aviso e não aparece sem o preço de um ativo |
| T-18 | Risco e metas: dois percentuais da queda (Q-13) | Um número só: o gráfico da queda não traz percentual. A regra do desenho e a legenda ficam, e a frase de abertura continua a da concentração |
| T-19 | Meus ativos: altura da lista (Q-14) | Deixar como está |
| T-20 | Raio-X: de quem é o topo (Q-15) | Dizer de quem é o topo: "Sua posição está 7,9% abaixo do topo, há 91 dias." e "Sua posição está no topo desde 30 de novembro.". No topo e com compra em travessia, só "Em travessia há 7 meses." |
| T-21 | Independência: valores ocultos e "Prazo estimado" (Q-16) | A frase continua escondida com os valores ocultos, sem a idade. "Prazo estimado" saiu da tela, também no celular |
| T-22 | Explorar: Alertas, Fundos e Comparador (Q-17) | Alertas: "5 alertas, 1 disparado.". Fundos: "3 de 40 fundos, ordenados por DY.". Comparador: compara os que têm DY e diz quantos são. O catálogo ganhou o estado "Todos com DY" |
| T-23 | Pendências e Imposto de Renda (Q-18) | O caminho some quando o mês já está à vista. A frase de Pendências fica |
| T-24 | Carregando (Q-19) | Reservar a linha em todas as telas em que a frase é esperada. O Extrato continua com "Carregando extrato" |
| T-25 | Lugar e largura dos caminhos (Q-20) | Logo depois dos indicadores, na largura de leitura, em todas as telas |
| T-26 | Quebra de linha (Q-21) | Corrigido em `CntLeadLine`: valor, unidade e data não quebram, e a última linha não fica com uma palavra só |

T-07 a T-26 foram respondidas em 30/12/2026, por questionário, depois da conferência da onda 8.

## Perguntas em aberto

O executor não escolhe: registra aqui o que achou e segue.

| # | Pergunta | Recomendação |
|---|---|---|
| Q-22 | Extrato: a frase conta compras, vendas, proventos, aportes, retiradas e o que falta receber. Bonificação, desdobramento, grupamento, amortização e taxa só entram no total, e com um deles a soma não fecha. Como nomear? | Uma parte só para eles, no fim: "e 3 outras" |
| Q-23 | Mercado: o caminho "VALE3 está na sua carteira" subiu para depois da faixa de índices (T-25), acima do gráfico. Quando o ativo é da carteira, ele desce o gráfico em 105 px em 1440 por 900, que T-13 mandou deixar como estava. Vale a regra única mesmo assim? | Pôr o caminho ao lado da busca, na mesma linha, em tela larga |
| Q-24 | Independência no celular: sem "Prazo estimado", quem ajusta os parâmetros não vê a resposta mudar, porque a frase está no topo. Repetir a frase junto dos parâmetros? | Não repetir agora. Rever com o uso |
| Q-25 | Carregando: a tela reserva uma linha. No celular a frase ocupa duas ou três, e o conteúdo ainda desce quando ela chega. Reservar mais? | Manter uma linha: a altura da frase não é conhecida antes dos dados |

### Achados da onda 8 sem decisão a tomar

- **Corrigido:** em Meus ativos, a busca perdia o foco quando os caminhos entravam ou saíam da lista. Em Proventos, a conferência com o arquivo fechava pelo mesmo motivo. As duas têm teste.
- **Aberto:** em Pendências, abaixo de 1200 px, um bloco aberto fecha quando a leitura se recupera de uma falha. Em Proventos acontece o mesmo quando o aviso de falha dos eventos ou o de carteira parcial entra ou sai. As duas são anteriores a esta mudança e não têm teste.

### Achado da tarefa 1.9 (Q-02)

Pela leitura do código, não são todas a mesma conta. Os nomes abaixo são os de antes de T-07.

| Nome | De onde sai | Quando difere |
|---|---|---|
| "Patrimônio total" (Visão geral) | `summary.totalBalanceBrl`, a soma de `balanceBrl` de todos os ativos | Vira "Patrimônio parcial" quando falta preço |
| "Saldo em ativos" (Meus ativos) | `PositionInsights.visibleBalance`, a mesma soma, só das posições mostradas | Com filtro, vira "Saldo filtrado" |
| "Saldo da carteira" (Independência) | `summary.totalBalanceBrl`, sem ficar abaixo de zero | No modo manual, vira "Saldo simulado" |
| "Patrimônio hoje" (Travessia) | O último ponto da série mensal de `WealthHistory` | Se o mês corrente não tem ponto, por exemplo quando falta preço de um ativo, é o fechamento do mês anterior |

As três primeiras coincidem sem filtro e fora do modo manual. A quarta pode ser de outra data. O app não registra caixa: "sem caixa" não descreve nenhuma delas.
