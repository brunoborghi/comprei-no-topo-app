## ADDED Requirements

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
