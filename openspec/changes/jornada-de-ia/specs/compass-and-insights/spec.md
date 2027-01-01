# Delta: compass-and-insights

## ADDED Requirements

### Requirement: Página Bússola
O app MUST oferecer a página Bússola em `/bussola`, com as abas Achados, Carta, Perguntas, Espelho e E se. A aba aberta MUST ficar na URL, em `?tab=`. A página MUST ocupar a largura inteira da área útil.

#### Scenario: Abrir pela URL
- **WHEN** a pessoa abre `/bussola?tab=carta`
- **THEN** a aba Carta é exibida

#### Scenario: Trocar de aba
- **GIVEN** a aba Achados aberta
- **WHEN** a pessoa escolhe Perguntas
- **THEN** a URL passa a `/bussola?tab=perguntas`

#### Scenario: Aba ainda não ligada
- **GIVEN** uma aba cuja fonte de dados ainda não foi ligada
- **WHEN** a pessoa a abre
- **THEN** a aba informa que ainda não está disponível
- **AND** nenhum esqueleto fica em exibição permanente

### Requirement: Bússola sem recomendação
Nenhum texto da Bússola, calculado ou gerado por IA, MUST recomendar compra, venda ou manutenção de um ativo, nem prever preço. Os textos calculados MUST descrever o número e o critério.

#### Scenario: Achado de peso
- **WHEN** o achado de peso de um ativo é exibido
- **THEN** a frase informa o peso e o limite acompanhado
- **AND** não sugere vender nem reduzir a posição

### Requirement: Bússola com valores ocultos
A Bússola MUST mascarar dinheiro e quantidade e MUST manter visíveis percentuais, contagens, datas e tickers, na tela e nos rótulos de acessibilidade.

#### Scenario: Modo de privacidade ativo
- **WHEN** a aba E se é exibida com valores ocultos
- **THEN** as linhas em reais aparecem mascaradas
- **AND** o percentual de diferença continua visível

### Requirement: Estados desenhados em cada aba
Cada aba da Bússola MUST ter esqueleto com a forma do seu conteúdo, estado vazio com ação e estado de erro com "Tentar de novo". Uma falha MUST manter na tela o que já estava exibido.

#### Scenario: Falha ao atualizar
- **GIVEN** a carta da semana na tela
- **WHEN** a releitura das cartas falha
- **THEN** a carta continua exibida
- **AND** o aviso oferece "Tentar de novo"

### Requirement: Telas da Bússola no catálogo
Cada aba da Bússola, o painel de compra e os blocos de tese e de balanço MUST ter história no catálogo, com as variantes de carregando, vazio, erro, IA desligada e teto do dia, e MUST ser conferidos nas seis larguras, nos dois temas, com e sem valores ocultos.

#### Scenario: Aba em 2560
- **WHEN** a história da aba Achados é conferida em 2560 px
- **THEN** não há estouro, o conteúdo chega à margem direita e a prosa não passa de 680 px

### Requirement: Achados calculados da carteira
O app MUST derivar os achados da leitura da carteira já carregada, sem requisição nova e sem gravar nada. Os achados MUST ser determinísticos: a mesma carteira produz os mesmos achados, com os mesmos identificadores. Com leitura incompleta, o app MUST NOT exibir achado e MUST informar que o histórico está parcial.

#### Scenario: Carteira completa
- **GIVEN** uma carteira com leitura completa e um ativo com 31% do saldo
- **WHEN** a aba Achados é aberta
- **THEN** aparece o achado de peso do ativo, com 31%
- **AND** nenhuma requisição é feita para calculá-lo

#### Scenario: Leitura incompleta
- **GIVEN** uma leitura da carteira sem revisão confirmada
- **WHEN** a aba Achados é aberta
- **THEN** nenhum achado aparece
- **AND** a página informa que o histórico está parcial e oferece tentar de novo

#### Scenario: Nada fora do lugar
- **GIVEN** uma carteira sem nenhuma condição atendida
- **WHEN** a aba Achados é aberta
- **THEN** a página mostra o estado vazio "Nada fora do lugar", com ação

### Requirement: Limiares dos achados de peso e meta
Um achado de peso ou de meta MUST existir só quando a sua condição é atendida: ativo com 25% ou mais da carteira; três maiores com 60% ou mais, em carteira de seis posições ou mais; setor com 40% ou mais; classe com meta da pessoa maior que zero e desvio de 5 p.p. ou mais. Uma meta sugerida pelo app e ainda não gravada MUST NOT ser tratada como meta da pessoa. O desvio de 10 p.p. ou mais MUST ter nível de atenção. Um dado ausente MUST NOT ser tratado como zero.

#### Scenario: Peso abaixo do limite
- **GIVEN** o maior ativo com 24,9%
- **WHEN** os achados são calculados
- **THEN** não há achado de peso do ativo

#### Scenario: Classe sem meta
- **GIVEN** uma classe com 12% da carteira e meta zero
- **WHEN** os achados são calculados
- **THEN** não há achado de meta para essa classe

#### Scenario: Meta sugerida
- **GIVEN** uma conta que nunca gravou metas
- **WHEN** os achados são calculados
- **THEN** não há achado de meta
- **AND** o painel de compra não mostra meta

#### Scenario: Desvio grande
- **GIVEN** uma classe 11 p.p. acima da meta
- **WHEN** os achados são calculados
- **THEN** o achado de meta tem nível de atenção

### Requirement: Limiares dos achados de renda, risco e tese
Um achado de renda, de risco ou de tese MUST existir só quando a sua condição é atendida: um ativo com 40% ou mais dos proventos de 12 meses; par de ativos com correlação de 0,85 ou mais, amostra de 12 meses ou mais e os dois com 5% ou mais; carteira 10% ou mais abaixo do topo; carteira 2 p.p. ou mais abaixo do CDI nos 12 últimos meses fechados com o índice publicado; data-com nos próximos 7 dias; tese "Em dúvida" ou "Quebrada" conferida nos últimos 30 dias.

#### Scenario: Correlação com amostra curta
- **GIVEN** um par de ativos com correlação de 0,92 medida em 8 meses
- **WHEN** os achados são calculados
- **THEN** não há achado para o par

#### Scenario: Data-com em cinco dias
- **GIVEN** um provento a receber com data-com daqui a cinco dias
- **WHEN** os achados são calculados
- **THEN** há um achado de data-com próxima, com o ticker e a data

### Requirement: Achados de proventos com cobertura
Os achados de provento menor e de provento maior MUST comparar os proventos recebidos do ativo nos últimos 12 meses com os 12 anteriores, com variação de 20% ou mais, e MUST existir só para ativo em carteira, com dois pagamentos ou mais na janela anterior e com os 24 meses cobertos pela leitura.

#### Scenario: Provento cortado
- **GIVEN** um ativo em carteira com proventos 35% menores que nos 12 meses anteriores e os 24 meses cobertos
- **WHEN** os achados são calculados
- **THEN** há um achado de provento menor, de atenção, com -35%

#### Scenario: Leitura que não cobre 24 meses
- **GIVEN** uma leitura de proventos que começa há 15 meses
- **WHEN** os achados são calculados
- **THEN** não há achado de provento menor nem maior

### Requirement: Identificador e novidade do achado
Cada achado MUST ter identificador estável formado pelo tipo, pelo assunto e pelo período. O app MUST marcar como "Novo" o achado que a conta ainda não viu, em qualquer aparelho, e MUST registrar na conta os achados exibidos na aba Achados. Uma falha ao ler ou ao registrar MUST NOT virar erro na tela.

#### Scenario: Achado que persiste
- **GIVEN** um achado de peso exibido em janeiro
- **WHEN** a aba Achados é aberta em fevereiro, com o mesmo ativo acima do limite
- **THEN** o achado aparece sem o selo "Novo"

#### Scenario: Outro aparelho
- **GIVEN** um achado exibido na aba Achados do celular
- **WHEN** a mesma conta abre a aba na Web
- **THEN** o achado aparece sem o selo "Novo"

#### Scenario: Troca de titular
- **GIVEN** achados já vistos pela conta A
- **WHEN** a conta B entra no mesmo aparelho
- **THEN** o que a conta A viu não altera os achados da conta B

#### Scenario: Leitura dos vistos falha
- **WHEN** a leitura dos achados vistos falha
- **THEN** os achados aparecem sem o selo "Novo" e sem aviso de erro
- **AND** o item da navegação não traz o ponto

### Requirement: Achado de vacância sob demanda
O achado de vacância MUST existir para fundo imobiliário da carteira cuja vacância está 2 p.p. ou mais acima da de seis meses antes, com nível de atenção a partir de 5 p.p. A leitura da vacância MUST ocorrer só ao abrir a aba Achados, uma vez por sessão e por revisão da carteira, com no máximo três requisições simultâneas e 40 fundos, e MUST ser cancelada ao sair da página ou trocar de titular. Os outros achados MUST aparecer sem esperar por ela.

#### Scenario: Vacância em alta
- **GIVEN** um fundo da carteira com vacância de 9% hoje e 6% seis meses antes
- **WHEN** a leitura chega
- **THEN** o achado de vacância do fundo aparece, com 3 p.p.
- **AND** os achados que já estavam na tela não mudam de lugar

#### Scenario: Falha em um fundo
- **GIVEN** a falha da leitura de um fundo entre cinco
- **WHEN** o carregamento termina
- **THEN** os outros quatro são avaliados
- **AND** o rodapé informa um fundo não avaliado, com a ação de tentar de novo só ele

#### Scenario: Segunda visita
- **GIVEN** a vacância já lida nesta sessão, com a mesma revisão da carteira
- **WHEN** a pessoa volta à aba Achados
- **THEN** nenhuma requisição de vacância é feita

### Requirement: Duas vozes nos textos calculados
Cada texto calculado da Bússola (achados, leituras do Espelho e cenários do E se) MUST ter uma versão seca, que é a padrão, e uma versão descontraída, exibida só com a preferência "Tom descontraído". As duas versões MUST trazer os mesmos números, e nenhuma MUST citar valor em reais, recomendar nem qualificar o comportamento da pessoa.

#### Scenario: Preferência desligada
- **WHEN** um achado de peso é exibido sem a preferência
- **THEN** o texto é a versão seca

#### Scenario: Preferência ligada
- **WHEN** o mesmo achado é exibido com a preferência
- **THEN** o texto é a versão descontraída, com o mesmo percentual

#### Scenario: Carta no tom escolhido
- **GIVEN** a preferência ligada
- **WHEN** a carta da semana é pedida
- **THEN** o pedido informa o tom descontraído

### Requirement: Achado na tela a que pertence
A Visão geral MUST mostrar o achado de maior prioridade com o caminho para a Bússola. Proventos e Risco e metas MUST oferecer um caminho para o achado da sua área, dentro do limite de caminhos da página. O Raio-X MUST listar os achados do ativo aberto. Sem achado, nenhuma dessas peças MUST ocupar espaço.

#### Scenario: Visão geral com achado
- **GIVEN** dois achados, um de atenção
- **WHEN** a Visão geral é exibida
- **THEN** aparece o achado de atenção, com "Ver na Bússola"

#### Scenario: Visão geral sem achado
- **GIVEN** nenhum achado
- **WHEN** a Visão geral é exibida
- **THEN** a página aparece como hoje

### Requirement: Novidade só dentro do app
A Bússola MUST avisar de achado novo só por um ponto no item da navegação e pela peça da Visão geral. Ela MUST NOT emitir notificação do sistema, abrir modal nem usar animação comemorativa.

#### Scenario: Achado novo
- **GIVEN** um achado que a conta ainda não viu
- **WHEN** a navegação é exibida
- **THEN** o item Bússola traz um ponto
- **AND** nenhuma notificação é emitida

#### Scenario: Depois de ver
- **WHEN** a pessoa abre a aba Achados e volta
- **THEN** o item Bússola não traz o ponto

### Requirement: Resumo dos achados sem dados sensíveis
O resumo enviado à IA MUST conter no máximo oito achados, só com tipo, ticker, nome de classe ou setor, percentuais, contagens e datas. Ele MUST NOT conter valores em reais, saldos, quantidades nem texto escrito pela pessoa.

#### Scenario: Achado de peso no resumo
- **GIVEN** um achado de peso de um ativo
- **WHEN** o resumo é montado
- **THEN** ele leva o ticker e o percentual
- **AND** não leva o saldo nem a quantidade da posição

### Requirement: Texto da IA conferido antes de exibir
Todo texto gerado por IA na Bússola MUST ser exibido só depois de conferido no app, e MUST aparecer identificado como gerado por IA. Um texto vazio, acima do tamanho, com valor monetário, com recomendação de compra ou venda ou com percentual que não esteja entre os enviados MUST ser descartado, sem invalidar o restante da tela.

#### Scenario: Texto com recomendação
- **GIVEN** um item de carta com o texto "vale vender parte"
- **WHEN** a carta é lida
- **THEN** o item não é exibido
- **AND** os outros itens aparecem normalmente

#### Scenario: Percentual inventado
- **GIVEN** um resumo enviado com 31% e um texto que cita 45%
- **WHEN** o texto é conferido
- **THEN** ele é descartado

### Requirement: Resposta da IA restrita à sessão
Uma resposta da Bússola MUST ficar restrita à sessão que a pediu. Se o titular ou a sessão mudam antes da resposta, ela MUST ser descartada.

#### Scenario: Troca de conta durante a carta
- **GIVEN** um pedido de carta em curso na conta A
- **WHEN** a sessão passa para a conta B
- **THEN** a carta da conta A não aparece

### Requirement: Teto do dia informado
Quando a API recusa um pedido pelo teto do dia, o app MUST informar que o limite de hoje foi atingido e MUST manter utilizável tudo o que é cálculo. O app MUST mostrar quantas chamadas restam quando restam três ou menos.

#### Scenario: Teto atingido em Perguntas
- **GIVEN** o teto do dia atingido
- **WHEN** a pessoa toca "Explicar"
- **THEN** a resposta calculada continua na tela
- **AND** o aviso informa que o limite de hoje foi atingido, sem tratar como falha

### Requirement: Carta da semana
A aba Carta MUST mostrar a carta da semana corrente, uma por titular por semana, a mesma em todos os aparelhos da conta. Sem carta da semana, com a IA ligada e havendo achado ou resumo da Travessia, o app MUST pedir a carta uma vez ao abrir a aba. O pedido MUST NOT esperar pela Travessia.

#### Scenario: Primeira abertura da semana
- **GIVEN** uma semana sem carta e três achados
- **WHEN** a pessoa abre a aba Carta
- **THEN** o app pede a carta com o resumo dos achados
- **AND** a carta recebida é exibida

#### Scenario: Segundo aparelho
- **GIVEN** a carta da semana já escrita pelo celular
- **WHEN** a pessoa abre a aba Carta na Web
- **THEN** a mesma carta aparece, sem nova geração

#### Scenario: Nada a dizer
- **GIVEN** uma semana sem achado e sem resumo da Travessia
- **WHEN** a pessoa abre a aba Carta
- **THEN** nenhum pedido de geração é feito
- **AND** a página mostra "Nada novo esta semana" e o arquivo

#### Scenario: Carta aberta por link
- **GIVEN** uma tese cuja situação mudou e a leitura das teses em curso
- **WHEN** a aba Carta é aberta direto pelo endereço
- **THEN** a carta só é pedida depois da resposta das teses
- **AND** o pedido inclui o achado da tese

#### Scenario: Teses indisponíveis
- **WHEN** a leitura das teses falha
- **THEN** a carta é pedida com os outros achados

### Requirement: Carta ligada aos achados
Cada item da carta MUST apontar para um achado enviado no pedido, e MUST ser exibido com o cartão desse achado, que traz o número calculado e o caminho. Um item que aponta para achado desconhecido MUST ser descartado.

#### Scenario: Item com achado
- **WHEN** a carta traz um item sobre o peso de um ativo
- **THEN** o texto aparece com o cartão do achado abaixo, com o percentual e o caminho para o ativo

#### Scenario: Carta antiga com achado que não existe mais
- **GIVEN** uma carta de três semanas atrás sobre uma classe que voltou à meta
- **WHEN** a carta é aberta no arquivo
- **THEN** o texto aparece como foi escrito, sem o cartão do achado

### Requirement: Arquivo de cartas
A aba Carta MUST listar as cartas anteriores guardadas, da mais nova à mais antiga.

#### Scenario: Abrir carta anterior
- **WHEN** a pessoa escolhe a carta de uma semana anterior
- **THEN** ela é exibida com a semana a que se refere

### Requirement: Carta sem IA
Com a IA desligada, indisponível ou no teto do dia, a aba Carta MUST manter o arquivo legível e MUST informar por que a carta da semana não foi escrita, com a ação de tentar quando couber.

#### Scenario: IA desligada
- **GIVEN** a IA desligada pelo administrador
- **WHEN** a pessoa abre a aba Carta
- **THEN** as cartas guardadas continuam legíveis
- **AND** nenhuma carta fictícia é exibida

### Requirement: Texto da IA com limite de leitura
A carta, a explicação de uma pergunta, o motivo da tese e o balanço MUST limitar a linha do texto à largura de leitura do tema, em qualquer largura de área.

#### Scenario: Carta em 2560
- **WHEN** a carta é exibida numa área de 2244 px
- **THEN** a linha do texto não passa de 680 px

### Requirement: Perguntas prontas respondidas por cálculo
A aba Perguntas MUST oferecer uma lista fechada de perguntas, cada uma respondida por cálculo do app, com um gráfico e até quatro números, sem chamada de IA. Ela MUST NOT oferecer campo de pergunta livre. Uma pergunta sem dado suficiente MUST aparecer desabilitada, com o motivo.

#### Scenario: De onde vem minha renda
- **GIVEN** proventos recebidos nos últimos 12 meses
- **WHEN** a pessoa escolhe "De onde vem minha renda?"
- **THEN** a resposta mostra a participação por classe e os maiores pagadores
- **AND** nenhuma chamada de IA é feita

#### Scenario: Sem proventos
- **GIVEN** uma carteira sem proventos recebidos
- **WHEN** a lista é exibida
- **THEN** "De onde vem minha renda?" aparece desabilitada, com o motivo

### Requirement: Explicação sob demanda
A explicação da IA para uma pergunta MUST ser pedida só por ação da pessoa, com os fatos fechados daquela pergunta, e MUST aparecer abaixo da resposta calculada, sem substituí-la.

#### Scenario: Explicar
- **GIVEN** a resposta de "Onde estou concentrado?" na tela
- **WHEN** a pessoa toca "Explicar"
- **THEN** a explicação aparece abaixo dos números, rotulada como gerada por IA

#### Scenario: Explicação indisponível
- **WHEN** o pedido de explicação falha
- **THEN** a resposta calculada continua na tela
- **AND** o aviso oferece "Tentar de novo"

#### Scenario: Produto com nome próprio
- **GIVEN** uma posição cujo nome foi escrito pela pessoa
- **WHEN** a explicação da concentração é pedida
- **THEN** o nome não é enviado
- **AND** nenhum ativo menor é enviado como se fosse o maior

### Requirement: Espelho do histórico de compras
A aba Espelho MUST mostrar leituras do histórico de compras em percentuais e contagens, cada uma com o que foi medido e o tamanho da amostra, sem qualificar o comportamento e sem cor de ganho ou perda. Com menos de 12 compras, a aba MUST informar que o histórico é curto e MUST NOT mostrar número. A aba MUST informar quantas compras não puderam ser avaliadas.

#### Scenario: Compras perto da máxima
- **GIVEN** 40 compras avaliadas, 14 delas no terço superior da faixa de 52 semanas
- **WHEN** a aba Espelho é exibida
- **THEN** a leitura mostra 35%, "14 de 40 compras"

#### Scenario: Preços de um ativo indisponíveis
- **GIVEN** a carteira em dia e a falha dos preços de dois ativos
- **WHEN** a aba Espelho é exibida
- **THEN** o aviso informa dois ativos e a leitura em que as compras deles não entraram

#### Scenario: Histórico curto
- **GIVEN** uma carteira com 7 compras
- **WHEN** a aba Espelho é exibida
- **THEN** a página informa que o histórico é curto para ler padrões

### Requirement: Velas do Espelho sem requisição repetida
O Espelho MUST usar as velas já carregadas na sessão para a mesma revisão da carteira, com no máximo três requisições simultâneas e 40 ativos, e MUST cancelar o que estiver pendente ao sair da página ou trocar de titular.

#### Scenario: Depois da Travessia
- **GIVEN** as velas carregadas pela Travessia nesta sessão e revisão
- **WHEN** a pessoa abre a aba Espelho
- **THEN** nenhuma requisição de velas é feita

### Requirement: Cenários com os mesmos aportes
A aba E se MUST comparar o patrimônio com o que os mesmos aportes e retiradas mensais teriam rendido no CDI e no Ibovespa, mostrando as duas linhas e a diferença em percentual. Um mês sem o índice MUST interromper o cenário, e a tela MUST informar desde quando ele vale. O app MUST NOT estimar o índice ausente.

#### Scenario: Retirada no meio da história
- **GIVEN** uma carteira que rendeu o mesmo que o CDI e teve uma retirada
- **WHEN** o cenário do CDI é exibido
- **THEN** a retirada sai também do cenário, e a diferença é zero

#### Scenario: Cenário completo
- **GIVEN** três anos de aportes e o CDI de todos os meses
- **WHEN** o cenário do CDI é exibido
- **THEN** aparecem a linha da carteira, a do CDI e a diferença em percentual

#### Scenario: Ibovespa indisponível
- **GIVEN** a carteira em dia e a leitura do Ibovespa com falha
- **WHEN** a aba E se é exibida
- **THEN** o cenário do CDI continua na tela
- **AND** o aviso cita o Ibovespa e oferece "Tentar de novo"

#### Scenario: Índice faltando no meio
- **GIVEN** o Ibovespa ausente em um mês de 2025
- **WHEN** o cenário do Ibovespa é exibido
- **THEN** ele começa no mês seguinte ao ausente
- **AND** a tela informa desde quando a comparação vale
