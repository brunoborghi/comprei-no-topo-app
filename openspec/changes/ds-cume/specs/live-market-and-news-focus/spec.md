## ADDED Requirements

### Requirement: Gráfico do Mercado no tema do app
O gráfico do Mercado MUST receber do Flutter as cores de fundo, texto, grade, cursor, alta, baixa, série e indicadores, além do tamanho de fonte. A página do gráfico MUST NOT definir cores próprias quando o tema é enviado. O campo de tema MUST ser opcional no contrato da ponte.

#### Scenario: Alta e baixa
- **WHEN** o gráfico mostra velas
- **THEN** alta e baixa usam as cores de ganho e perda do tema ativo

#### Scenario: Troca de tema com o gráfico aberto
- **WHEN** a pessoa troca de tema
- **THEN** o gráfico muda de cor sem ser recriado e sem perder ampliação, período e indicadores

#### Scenario: Mensagem sem tema
- **GIVEN** uma mensagem de desenho sem o campo de tema
- **WHEN** a página do gráfico a recebe
- **THEN** o gráfico usa os valores padrão e desenha normalmente

### Requirement: Indicadores sem recriar o gráfico

O gráfico do Mercado SHALL ligar e desligar indicadores e trocar de tema sem recriar o gráfico, preservando o intervalo visível.

#### Scenario: Ligar um indicador com zoom aplicado

- **GIVEN** o gráfico com zoom em um trecho do período
- **WHEN** o usuário liga a média móvel de 50 períodos
- **THEN** a linha aparece e o trecho visível continua o mesmo

#### Scenario: Atualização automática com zoom aplicado

- **GIVEN** o gráfico com zoom em um trecho do período
- **WHEN** chegam velas novas do mesmo ativo, período e intervalo
- **THEN** as velas são atualizadas sem recriar o gráfico
- **AND** o trecho visível continua o mesmo

### Requirement: Contador e escala fora da página do gráfico

O tempo restante da vela e a ação "Restaurar escala" SHALL ser componentes do Flutter. A página do gráfico MUST NOT ter controles próprios.

#### Scenario: Tempo restante da vela

- **GIVEN** o gráfico em velas
- **WHEN** a leitura da vela é exibida
- **THEN** ela mostra o intervalo e o tempo restante, como "Vela diária · 05:56:40"
- **AND** em linha e em área o tempo restante não aparece

#### Scenario: Restaurar escala

- **GIVEN** o gráfico com zoom em um trecho do período
- **WHEN** a pessoa aciona "Restaurar escala"
- **THEN** o período inteiro volta a aparecer, sem recriar o gráfico

### Requirement: Legenda igual ao desenho

A legenda de indicadores SHALL usar a mesma cor da linha desenhada para cada indicador.

#### Scenario: Médias móveis

- **GIVEN** as médias de 9 e de 21 períodos ligadas
- **WHEN** o painel de indicadores é aberto
- **THEN** o ponto de cada média tem a cor da respectiva linha no gráfico

### Requirement: Compras do titular sobre as velas
O gráfico de velas MUST aceitar marcadores de compra, venda e provento e a linha do preço médio, enviados pelo Flutter, sem recriar o gráfico.

#### Scenario: Ativo que o titular possui
- **GIVEN** um ativo com compras registradas
- **WHEN** o gráfico de velas é exibido
- **THEN** cada compra aparece como marcador na vela da data
- **AND** o preço médio aparece como linha tracejada com etiqueta no eixo

#### Scenario: Ativo que o titular não possui
- **WHEN** o gráfico é de um ativo sem movimentações
- **THEN** nenhum marcador e nenhuma linha de preço médio aparecem
