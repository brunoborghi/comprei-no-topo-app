## ADDED Requirements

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
Cada marco MUST mostrar o grupo dele (topos, marcos ou hábitos) por um glifo próprio além da cor. A cor MUST NOT ser o único sinal do grupo.

#### Scenario: Marco de topo
- **WHEN** um marco do grupo topos é exibido
- **THEN** ele traz o glifo de triângulo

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
