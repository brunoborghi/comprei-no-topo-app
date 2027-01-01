# journey-and-milestones Specification

## Purpose

Define a Travessia: marcos derivados do histórico da carteira, retrospectiva do ano, topos superados, trilha da renda, hábitos de aporte e a nota no boletim, sem valores sensíveis nem recompensa de jogo.

## Requirements

### Requirement: Marcos derivados do histórico
O sistema MUST derivar os marcos da Travessia da leitura da carteira já carregada, sem requisição nova e sem gravar nada. Os marcos MUST ser determinísticos: a mesma carteira produz os mesmos marcos, com os mesmos identificadores. O sistema MUST NOT criar marco a partir de rentabilidade nem de quantidade de operações.

#### Scenario: Carteira com histórico
- **GIVEN** uma carteira com leitura completa, compras desde 2023 e proventos recebidos
- **WHEN** a página Travessia é aberta
- **THEN** aparecem o marco da primeira compra, o do primeiro provento e um aniversário por ano completo
- **AND** nenhuma requisição é feita

#### Scenario: Leitura incompleta
- **GIVEN** uma leitura da carteira com cobertura incompleta
- **WHEN** a página Travessia é aberta
- **THEN** nenhum marco aparece
- **AND** a página informa que o histórico está parcial e oferece tentar de novo

#### Scenario: Topos em meses seguidos
- **GIVEN** três meses consecutivos em que o patrimônio superou todos os anteriores
- **WHEN** os marcos são calculados
- **THEN** há um só marco de novo topo, no terceiro mês, com a contagem de três meses

#### Scenario: Mês sem saldo
- **GIVEN** um mês da série sem valor de patrimônio
- **WHEN** os marcos são calculados
- **THEN** esse mês não é tratado como zero e não cria marco

### Requirement: Recorde de proventos com folga
O marco "Mês recorde de proventos" MUST existir só quando o total do mês é pelo menos 20% maior que o do maior mês anterior, a partir do sétimo mês desde o primeiro provento. O maior mês anterior MUST contar mesmo que não tenha virado marco.

#### Scenario: Alta menor que 20%
- **GIVEN** um recorde anterior de R$ 100,00
- **WHEN** um mês soma R$ 119,00
- **THEN** nenhum marco de recorde é criado

#### Scenario: Alta de 20%
- **GIVEN** um recorde anterior de R$ 100,00
- **WHEN** um mês soma R$ 120,00
- **THEN** há um marco de recorde nesse mês

#### Scenario: Altas pequenas em sequência
- **GIVEN** meses de R$ 100,00, R$ 110,00, R$ 121,00 e R$ 133,00
- **WHEN** o mês seguinte soma R$ 150,00
- **THEN** nenhum marco de recorde é criado, porque a comparação é com R$ 133,00

### Requirement: Retrospectiva do ano
A página Travessia MUST oferecer a retrospectiva de cada ano com histórico: meses com aporte, proventos do ano e variação contra o ano anterior, maior pagador, ativo mais comprado, meses de novo topo e distância do topo. Um número sem dado MUST ficar ausente, e MUST NOT aparecer como zero.

#### Scenario: Ano com ano anterior
- **GIVEN** proventos recebidos em 2025 e em 2026
- **WHEN** a retrospectiva de 2026 é exibida
- **THEN** a variação dos proventos aparece em percentual

#### Scenario: Primeiro ano
- **GIVEN** uma carteira que começou em 2026
- **WHEN** a retrospectiva de 2026 é exibida
- **THEN** a tela de variação dos proventos não existe no palco nem no índice

#### Scenario: Janeiro
- **GIVEN** a data atual em janeiro de 2027
- **WHEN** a página é aberta
- **THEN** o ano selecionado é 2026

### Requirement: Travessia com valores ocultos
A Travessia MUST mascarar dinheiro e quantidade e MUST manter visíveis percentuais, contagens, datas e tickers. A frase de acessibilidade de cada tela e de cada cartão MUST seguir a mesma regra.

#### Scenario: Modo de privacidade ativo
- **WHEN** a página Travessia é exibida com valores ocultos
- **THEN** nenhum valor em reais aparece na tela nem nos rótulos de acessibilidade
- **AND** meses com aporte e variações em percentual continuam visíveis

### Requirement: Duas vozes nos marcos
Cada texto da Travessia MUST ter uma versão seca, que é a padrão, e MAY ter uma versão descontraída, exibida só com a preferência "Tom descontraído". Nenhuma das versões MUST citar valor em reais.

#### Scenario: Preferência desligada
- **WHEN** um marco de novo topo é exibido sem a preferência
- **THEN** o título é "Novo topo do patrimônio"

#### Scenario: Preferência ligada
- **WHEN** o mesmo marco é exibido com a preferência
- **THEN** o título é a versão descontraída

### Requirement: Retrospectiva compartilhável sem dados sensíveis
A imagem compartilhada da retrospectiva MUST conter só percentuais e contagens. Ela MUST NOT conter valores em reais, quantidades nem tickers, com ou sem o modo de privacidade.

#### Scenario: Compartilhar com valores visíveis
- **GIVEN** o modo de privacidade desligado
- **WHEN** a pessoa compartilha a retrospectiva
- **THEN** a imagem não traz valores em reais nem tickers

### Requirement: Travessia sem recompensa de jogo
A Travessia MUST NOT usar pontos, níveis, medalhas, ranking, confete ou notificação que use perda como pressão.

#### Scenario: Novo marco
- **WHEN** um marco novo passa a existir
- **THEN** ele aparece na lista de marcos
- **AND** nenhuma animação comemorativa ou modal é exibido

### Requirement: Retrospectiva em palco
A retrospectiva MUST apresentar um número por tela, em um palco com voltar e avançar, e MUST oferecer abaixo dele um índice com todos os números do ano. O palco MUST NOT avançar sozinho.

#### Scenario: Avançar
- **GIVEN** a retrospectiva de 2026 na tela de aportes
- **WHEN** a pessoa aciona avançar
- **THEN** o palco mostra a tela de proventos do ano

#### Scenario: Ir pelo índice
- **WHEN** a pessoa toca o cartão "Maior pagador" no índice
- **THEN** o palco mostra a tela do maior pagador
- **AND** esse cartão fica destacado

#### Scenario: Trocar de ano
- **GIVEN** o palco na quarta tela de 2026
- **WHEN** a pessoa escolhe 2025
- **THEN** o palco mostra a primeira tela de 2025

### Requirement: Marcos identificados por forma e cor
Cada marco MUST mostrar o grupo dele (topos, marcos ou hábitos) por um glifo próprio além da cor. A cor MUST NOT ser o único sinal do grupo. O grupo topos MUST usar o dourado, para se separar do fundo violeta da Travessia.

#### Scenario: Marco de topo
- **WHEN** um marco do grupo topos é exibido
- **THEN** ele traz o glifo de triângulo, em dourado

### Requirement: Movimento só de entrada
A Travessia MUST limitar o movimento à entrada do conteúdo, uma vez por visita, e MUST exibir tudo no estado final, sem animação, quando o sistema pede movimento reduzido.

#### Scenario: Movimento reduzido
- **GIVEN** o sistema com movimento reduzido
- **WHEN** a página Travessia é aberta
- **THEN** nenhum elemento é animado

#### Scenario: Atualização de dados
- **GIVEN** a página já aberta
- **WHEN** a carteira é atualizada
- **THEN** a animação de entrada não se repete

### Requirement: Museu dos topos
A página Travessia MUST listar as compras perto da máxima da carteira, separadas entre as que estão em travessia e as superadas, com a duração e a variação em percentual de cada uma. O sistema MUST informar quantas compras não puderam ser avaliadas.

#### Scenario: Topo superado
- **GIVEN** uma compra perto da máxima cujo preço ficou abaixo do pago por 14 meses e hoje está acima
- **WHEN** a aba Topos é exibida
- **THEN** a compra aparece em Superados com "em 14 meses" e a variação em percentual

#### Scenario: Compra em travessia
- **GIVEN** uma compra perto da máxima com o preço atual abaixo do pago e a posição mantida
- **WHEN** a aba Topos é exibida
- **THEN** a compra aparece em Em travessia com o tempo decorrido e a distância em percentual

#### Scenario: Oscilação curta
- **GIVEN** uma compra perto da máxima cujo preço voltou ao pago em menos de 30 dias
- **WHEN** as travessias são calculadas
- **THEN** a compra não gera marco de topo superado

#### Scenario: Compra anterior ao histórico de preços
- **GIVEN** uma compra anterior à primeira vela disponível
- **WHEN** a aba Topos é exibida
- **THEN** a compra fica fora das duas listas
- **AND** o rodapé informa a contagem de compras não avaliadas

### Requirement: Marcos de queda atravessada
O sistema MUST criar um marco quando a posição de um ativo foi mantida, sem venda, de um pico até a recuperação depois de uma queda de 20% ou mais. O sistema MUST NOT criar marco para queda ainda não recuperada, nem marco que registre uma venda.

#### Scenario: Queda recuperada sem venda
- **GIVEN** um ativo que caiu 25% do pico, voltou ao pico, e não teve venda no período
- **WHEN** os marcos são calculados
- **THEN** existe um marco de posição mantida, na data da recuperação, com a profundidade em percentual

#### Scenario: Queda em andamento
- **GIVEN** um ativo 30% abaixo do pico, ainda sem recuperação
- **WHEN** os marcos são calculados
- **THEN** não existe marco para esse episódio

#### Scenario: Venda durante a queda
- **GIVEN** uma venda do ativo entre o pico e a recuperação
- **WHEN** os marcos são calculados
- **THEN** não existe marco de posição mantida para esse episódio
- **AND** nenhum marco registra a venda

### Requirement: Linha da Travessia com alfinetes por mês
A aba inicial da Travessia MUST mostrar a evolução do patrimônio com os marcos como alfinetes, um por mês com a contagem, e um filtro por tipo. O gráfico da Visão geral MUST continuar sem alfinetes.

#### Scenario: Vários marcos no mesmo mês
- **GIVEN** quatro marcos em março de 2026
- **WHEN** a linha é exibida
- **THEN** há um alfinete em março de 2026 com a contagem 4
- **AND** tocar o alfinete lista os quatro marcos

#### Scenario: Filtro
- **WHEN** a pessoa escolhe o filtro Topos
- **THEN** só os meses com marcos de topo têm alfinete
- **AND** a lista abaixo do gráfico mostra só esses marcos

### Requirement: Avaliação de preços sob demanda
A avaliação das travessias MUST carregar as velas uma vez por sessão ao abrir a Travessia, com no máximo três requisições simultâneas e 40 ativos, e MUST cancelar o que estiver pendente ao sair da página ou trocar de titular. Ela MUST NOT usar timer nem repetição automática.

#### Scenario: Segunda visita na mesma sessão
- **GIVEN** as travessias já avaliadas nesta sessão, com a mesma revisão da carteira
- **WHEN** a pessoa volta à página
- **THEN** nenhuma requisição de velas é feita

#### Scenario: Saída durante o carregamento
- **WHEN** a pessoa sai da página com requisições pendentes
- **THEN** as requisições são canceladas
- **AND** uma resposta atrasada não altera o estado de outra conta

#### Scenario: Falha em um ativo
- **GIVEN** a falha das velas de um ativo entre dez
- **WHEN** o carregamento termina
- **THEN** os outros nove aparecem avaliados
- **AND** há a ação de tentar de novo só o que falhou

### Requirement: Leitura mês a mês na linha
O gráfico da aba Linha MUST permitir ler o patrimônio de cada mês com o ponteiro ou com o dedo, mostrando o mês, o valor e a distância para o topo, e MUST voltar ao valor de hoje quando a leitura termina. O valor lido MUST respeitar o modo de privacidade.

#### Scenario: Ponteiro sobre um mês
- **WHEN** o ponteiro fica sobre março de 2025 no gráfico
- **THEN** o bloco do alto mostra "Março de 2025", o patrimônio daquele mês e a distância para o topo

#### Scenario: Leitura com valores ocultos
- **GIVEN** o modo de privacidade ativo
- **WHEN** o ponteiro fica sobre um mês
- **THEN** o valor aparece mascarado
- **AND** o mês e o percentual continuam visíveis

### Requirement: Peça do museu com o vale atravessado
Cada compra do museu MUST ser exibida com a curva do preço desde a compra, o preço pago como nível tracejado e o dia da compra marcado. A área entre a curva e o nível MUST distinguir o trecho abaixo do preço pago do trecho acima. A peça MUST NOT disparar requisição própria.

#### Scenario: Compra superada
- **GIVEN** uma compra com situação superada
- **WHEN** a peça é exibida
- **THEN** a curva termina acima do nível do preço pago
- **AND** a peça traz a duração da travessia e o percentual desde a compra

### Requirement: Renda mensal média da trilha
A trilha da renda MUST medir a renda pela média mensal dos proventos recebidos nos últimos 12 meses, dividindo sempre por 12. Proventos a receber e projetados MUST NOT entrar na conta.

#### Scenario: Doze meses de história
- **GIVEN** R$ 6.000 de proventos recebidos nos últimos 12 meses
- **WHEN** a trilha é calculada
- **THEN** a renda mensal média é R$ 500

#### Scenario: Seis meses de história
- **GIVEN** R$ 1.200 de proventos recebidos, todos nos últimos 6 meses
- **WHEN** a trilha é calculada
- **THEN** a renda mensal média é R$ 100

### Requirement: Degraus da trilha da renda
A trilha MUST oferecer uma escada padrão em 10%, 25%, 50%, 75% e 100% da renda mensal da meta de independência, e MUST permitir até 12 degraus próprios com rótulo e valor mensal. O sistema MUST NOT alterar a meta de independência.

#### Scenario: Degrau coberto
- **GIVEN** uma renda mensal média de R$ 300 e o degrau próprio "Conta de luz" de R$ 250
- **WHEN** a trilha é exibida
- **THEN** o degrau aparece como coberto, com o mês em que foi coberto pela primeira vez

#### Scenario: Próximo degrau
- **GIVEN** uma renda mensal média de R$ 300 e o degrau "Mercado" de R$ 1.200
- **WHEN** a trilha é exibida
- **THEN** "Mercado" aparece em 25%
- **AND** é o próximo degrau quando nenhum degrau menor está descoberto

#### Scenario: Renda que caiu
- **GIVEN** um degrau coberto em março de 2025 e a renda média hoje abaixo dele
- **WHEN** a trilha é exibida
- **THEN** o degrau aparece como já coberto, com o percentual de hoje
- **AND** o marco de março de 2025 continua existindo

#### Scenario: Sem meta de independência
- **GIVEN** uma leitura da carteira sem meta de renda
- **WHEN** a trilha é exibida
- **THEN** só os degraus próprios aparecem
- **AND** sem degraus próprios, a página convida a criar o primeiro

### Requirement: Marco de degrau da renda
O sistema MUST criar um marco para cada degrau no primeiro mês em que a renda mensal média o cobriu. O marco MUST permanecer se a renda cair depois.

#### Scenario: Degrau criado hoje
- **GIVEN** um degrau próprio criado hoje, com valor que a renda média cobre desde 2024
- **WHEN** os marcos são calculados
- **THEN** o marco do degrau tem data de 2024

### Requirement: Degraus próprios gravados na conta
Os degraus próprios MUST ser gravados no documento do titular, no banco nomeado, e MUST estar disponíveis em outro aparelho da mesma conta. A gravação MUST preservar os demais campos do documento. Uma falha de gravação MUST manter a edição na tela e MUST NOT ser apresentada como sucesso.

#### Scenario: Falha de rede ao gravar
- **WHEN** a gravação de um degrau falha
- **THEN** o formulário continua aberto com os dados digitados
- **AND** a página informa a falha e oferece tentar de novo

#### Scenario: Troca de conta durante a gravação
- **GIVEN** uma gravação em curso na conta A
- **WHEN** a sessão passa para a conta B
- **THEN** o resultado da gravação não altera o estado da conta B

### Requirement: Bola de neve por ativo
A aba Renda MUST mostrar, por ativo elegível, o progresso em direção ao Magic Number e os proventos recebidos como percentual da posição, usando o cálculo de Magic Number que já existe. Com valores ocultos, o percentual do Magic Number MUST ficar mascarado, porque revela a quantidade de cotas. O sistema MUST NOT atribuir data ao Magic Number atingido sem ter o histórico para isso.

#### Scenario: Magic Number em andamento
- **GIVEN** um fundo com 40 cotas e Magic Number de 100
- **WHEN** a bola de neve é exibida
- **THEN** o ativo aparece em 40%

#### Scenario: Valores ocultos
- **WHEN** o modo de privacidade está ativo
- **THEN** as cotas e o percentual do Magic Number ficam mascarados, na tela e no leitor de tela
- **AND** o percentual dos proventos sobre a posição continua visível

### Requirement: Escada da renda
A trilha MUST ser exibida como uma escada, do menor degrau ao maior, com o trecho coberto diferenciado do restante e a posição atual marcada entre o último degrau coberto e o próximo. O valor de cada degrau MUST estar escrito, porque a altura dos patamares indica ordem e MUST NOT ser apresentada como proporção.

#### Scenario: Entre dois degraus
- **GIVEN** a renda média entre o segundo e o terceiro degrau
- **WHEN** a aba Renda é exibida
- **THEN** os dois primeiros patamares aparecem como cobertos
- **AND** o ponto "Você está aqui" fica na subida para o terceiro

#### Scenario: Leitor de tela
- **WHEN** a escada é lida por um leitor de tela
- **THEN** cada degrau é anunciado com rótulo e situação
- **AND** com valores ocultos nenhum valor em reais é anunciado

### Requirement: Constância de aportes
O sistema MUST calcular a sequência de meses com aporte a partir do histórico da carteira, sem gravar nada. Um mês sem aporte MUST ser perdoado quando não houve outra folga nos 11 meses anteriores. O mês corrente sem aporte MUST NOT quebrar a sequência.

#### Scenario: Uma folga em doze meses
- **GIVEN** aportes em 11 de 12 meses consecutivos, com um mês sem aporte no meio
- **WHEN** a constância é calculada
- **THEN** a sequência atravessa o mês sem aporte
- **AND** esse mês aparece como folga no calendário

#### Scenario: Dois meses seguidos sem aporte
- **GIVEN** dois meses consecutivos sem aporte
- **WHEN** a constância é calculada
- **THEN** a sequência termina no último mês com aporte antes deles

#### Scenario: Mês corrente
- **GIVEN** uma sequência de 8 meses e o mês corrente ainda sem aporte
- **WHEN** a constância é exibida
- **THEN** a sequência atual é de 8 meses

#### Scenario: Retirada
- **GIVEN** um mês com retirada e sem entrada de dinheiro
- **WHEN** a constância é calculada
- **THEN** esse mês não conta como mês com aporte

### Requirement: Fechamento mensal
O sistema MUST oferecer, a partir do dia 1, o fechamento do mês anterior em quatro passos: proventos, aporte, alocação e imposto. O fechamento MUST poder ser concluído mesmo com um passo sem dado. A situação do imposto MUST ser a mesma que Imposto de Renda mostra para o mês. Só o mês anterior e o que veio antes dele MUST poder ser fechados, e um mês fechado MUST NOT ser reaberto.

#### Scenario: Fechamento completo
- **GIVEN** o dia 3 de dezembro e novembro ainda não fechado
- **WHEN** a pessoa percorre os quatro passos e confirma
- **THEN** novembro passa a constar como fechado

#### Scenario: Relatório fiscal indisponível
- **GIVEN** a falha da leitura do relatório fiscal
- **WHEN** a pessoa chega ao passo de imposto
- **THEN** o passo mostra "A conferir"
- **AND** o fechamento pode ser concluído

#### Scenario: A mesma situação de Imposto de Renda
- **GIVEN** um mês que Imposto de Renda mostra como "Sem DARF", ainda que provisório
- **WHEN** a pessoa chega ao passo de imposto e fecha o mês
- **THEN** o passo mostra "Sem DARF"
- **AND** o fechamento guarda a mesma situação

#### Scenario: Detalhes com valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** a pessoa percorre os passos
- **THEN** o total e os pagamentos do mês aparecem mascarados
- **AND** os pesos, as metas e os desvios das classes continuam visíveis

#### Scenario: Sem metas por classe
- **GIVEN** uma carteira sem metas de alocação
- **WHEN** a pessoa chega ao passo de alocação
- **THEN** o passo informa que não há meta
- **AND** o fechamento não conta para a sequência de meses dentro da meta

#### Scenario: Mês antigo
- **GIVEN** o mês de setembro não fechado e a data atual em dezembro
- **WHEN** a aba Hábitos é exibida
- **THEN** setembro não é oferecido para fechamento

### Requirement: Registro do fechamento sem valores
O registro do fechamento MUST conter só a data, situações e percentuais. Ele MUST NOT conter valores em reais nem quantidades. A gravação MUST preservar os demais dados da Travessia e do documento do titular, e MUST recusar um mês já fechado.

#### Scenario: Mesmo mês em dois aparelhos
- **GIVEN** novembro fechado no celular
- **WHEN** a pessoa tenta fechar novembro na Web com a tela ainda aberta
- **THEN** a gravação é recusada
- **AND** a página recarrega e mostra novembro como fechado

#### Scenario: Sem rede
- **WHEN** a gravação do fechamento falha
- **THEN** o mês continua disponível para fechamento
- **AND** a página informa a falha, sem indicar sucesso

### Requirement: Sequências a partir dos fechamentos
O sistema MUST criar marcos para meses fechados em sequência, para fechamentos seguidos com a carteira dentro da meta, para doze fechamentos seguidos com o imposto em dia e para o primeiro fechamento em que um ativo atingiu o Magic Number. Esses marcos MUST contar só a partir dos fechamentos gravados, e MUST NOT ser estimados para meses anteriores.

#### Scenario: Três meses fechados
- **GIVEN** os fechamentos de setembro, outubro e novembro
- **WHEN** os marcos são calculados
- **THEN** existe um marco de três meses fechados em sequência

#### Scenario: Carteira antes do primeiro fechamento
- **GIVEN** uma carteira com cinco anos de história e nenhum fechamento
- **WHEN** os marcos são calculados
- **THEN** não existe marco de carteira dentro da meta nem de imposto em dia

### Requirement: Hábitos sem pressão
A Travessia MUST NOT emitir notificação do sistema, e MUST NOT destacar o fim de uma sequência com cor de erro, contagem regressiva ou lembrança na Visão geral.

#### Scenario: Sequência encerrada
- **GIVEN** uma sequência de 9 meses que terminou
- **WHEN** a aba Hábitos é exibida
- **THEN** a maior sequência mostra 9 meses
- **AND** a Visão geral não mostra lembrança sobre o fim da sequência

### Requirement: Anéis de aporte com alternativa em lista
A constância MUST ser exibida em anéis, um por ano, com um segmento por mês em três estados (aporte, folga, sem aporte). Cada mês MUST ser alcançável pelo leitor de tela com o nome do mês e o estado. A aba MUST oferecer os mesmos meses em lista, e a lista MUST ser a apresentação padrão em telas estreitas e com escala de texto ampliada.

#### Scenario: Leitor de tela em um mês
- **WHEN** o leitor de tela alcança o segmento de março de 2026
- **THEN** ele anuncia "Março de 2026: aporte"

#### Scenario: Tela estreita
- **GIVEN** uma tela com menos de 480 px de largura
- **WHEN** a aba Hábitos é aberta
- **THEN** a constância aparece em lista
- **AND** a pessoa pode alternar para os anéis

### Requirement: Próximos passos da Travessia
A página Travessia MUST mostrar até dois próximos passos, calculados pelo app, nesta prioridade: fechamento disponível, degrau da renda a partir de 80%, mês corrente sem aporte depois do dia 20, e compra em travessia a 5% ou menos do preço pago. Os próximos passos MUST NOT virar notificação nem aparecer fora da página Travessia, e MUST NOT levar ao registro de uma compra a partir do passo de topo.

#### Scenario: Dois passos disponíveis
- **GIVEN** o fechamento de novembro disponível e o próximo degrau em 85%
- **WHEN** a página Travessia é exibida
- **THEN** aparecem os dois passos, o fechamento primeiro

#### Scenario: Mais de dois passos
- **GIVEN** quatro passos possíveis
- **WHEN** a página é exibida
- **THEN** só os dois de maior prioridade aparecem

#### Scenario: Topo quase superado
- **GIVEN** uma compra em travessia a 3% do preço pago
- **WHEN** a pessoa toca o passo
- **THEN** o Raio-X do ativo é aberto
- **AND** o formulário de compra não é aberto

### Requirement: Narração da Travessia sem dados sensíveis
O resumo da Travessia enviado ao boletim MUST conter só tipos de marco, datas, tickers, percentuais e contagens. Ele MUST NOT conter valores em reais, quantidades nem rótulos de degraus próprios. O pedido do boletim MUST NOT esperar pela Travessia.

#### Scenario: Travessia ainda carregando
- **GIVEN** a Travessia ainda não calculada
- **WHEN** o boletim é pedido
- **THEN** o pedido segue sem o resumo da Travessia

#### Scenario: Degrau próprio
- **GIVEN** um degrau próprio chamado "Aluguel da Rua X" em 85%
- **WHEN** o resumo é montado
- **THEN** o resumo leva o percentual
- **AND** não leva o rótulo nem o valor do degrau

### Requirement: Nota da Travessia como narração
A nota gerada pela IA MUST aparecer identificada como gerada por IA, e MUST ser exibida só depois de validada. Uma nota vazia, com mais de 280 caracteres, com valor monetário ou com recomendação de compra ou venda MUST ser descartada, sem invalidar o boletim. Sem nota, a página MUST mostrar só os próximos passos, à esquerda, sem texto no lugar da nota.

#### Scenario: Nota com recomendação
- **GIVEN** uma nota com o texto "compre mais"
- **WHEN** a resposta do boletim é lida
- **THEN** a nota não é exibida
- **AND** o restante do boletim é exibido normalmente

#### Scenario: API sem o campo
- **GIVEN** uma resposta do boletim sem `journeyNote`
- **WHEN** a página Travessia é exibida
- **THEN** a página não mostra a linha de narração
- **AND** os próximos passos ocupam a esquerda

#### Scenario: Troca de conta
- **GIVEN** uma nota recebida na conta A
- **WHEN** a sessão passa para a conta B
- **THEN** a nota da conta A não aparece

### Requirement: Travessia na largura toda
A Travessia MUST ocupar a largura inteira da área útil. O número de colunas da aba Topos MUST vir da grade do sistema, com a largura mínima de item que a aba já usa. Redimensionar a janela MUST NOT repetir a entrada dos grafismos. Cada aba MUST ter esqueleto com a forma do seu conteúdo.

#### Scenario: Topos em 2560
- **WHEN** a aba Topos é exibida numa janela de 2560 px
- **THEN** as peças ocupam a largura toda, em mais colunas que em 1440 px

#### Scenario: Redimensionar não repete a entrada
- **WHEN** a pessoa alarga a janela de 1440 para 2560 px com a aba Linha aberta
- **THEN** o gráfico não repete a animação de entrada

#### Scenario: Aba carregando
- **WHEN** uma aba é aberta antes de o dado chegar
- **THEN** ela mostra o esqueleto com a forma do seu conteúdo

### Requirement: Data do marco perto do título
Na lista de marcos da Travessia e da retrospectiva, a linha de um marco MUST parar na largura de leitura (680 px), com a data no fim dela. Em área mais estreita, a linha MUST ocupar a área toda.

#### Scenario: Marcos em 2560
- **WHEN** a lista de marcos é exibida numa janela de 2560 px
- **THEN** a linha de cada marco mede 680 px, e a data fica no fim dessa linha

#### Scenario: Marcos em 390
- **WHEN** a lista de marcos é exibida numa janela de 390 px
- **THEN** a linha vai de margem a margem

### Requirement: Travessia em cores próprias
A página Travessia e o cabeçalho do app sobre ela MUST usar as cores próprias da Travessia: violeta no tema escuro e lilás no claro. A barra lateral e a barra inferior MUST continuar com as cores do tema. Cada aba MUST ter no máximo um palco em gradiente, no bloco principal dela. Listas e blocos de apoio MUST usar cards comuns. Em alto contraste, a página MUST usar as cores do tema, e o palco MUST ser um card.

#### Scenario: Entrar na Travessia
- **WHEN** a pessoa abre a Travessia
- **THEN** a página e o cabeçalho ficam em violeta, sem emenda entre os dois
- **AND** a barra lateral não muda

#### Scenario: Sair da Travessia
- **WHEN** a pessoa vai da Travessia para a Visão geral
- **THEN** o cabeçalho volta às cores do tema

#### Scenario: Alto contraste
- **GIVEN** o alto contraste ligado
- **WHEN** a Travessia é exibida
- **THEN** não há violeta de fundo nem gradiente
