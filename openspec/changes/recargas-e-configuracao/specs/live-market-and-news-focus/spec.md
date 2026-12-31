# Spec Delta: live-market-and-news-focus

## ADDED Requirements

### Requirement: Panorama carrega por aba
O Panorama SHALL pedir os dados de cada aba quando ela é aberta pela primeira vez, e SHALL recarregar por mudança da carteira só as abas já abertas.

#### Scenario: Abrir em Notícias
- **WHEN** o usuário abre o Panorama na aba Notícias
- **THEN** o app pede as notícias e não pede Tesouro, fluxo nem agenda

#### Scenario: Trocar para Mercados
- **GIVEN** o Panorama aberto em Notícias
- **WHEN** o usuário abre a aba Mercados pela primeira vez
- **THEN** o app pede Tesouro e fluxo nesse momento

### Requirement: Índice sem resposta não mostra número de reserva
A faixa de índices SHALL mostrar só preço e variação devolvidos pela API. Sem resposta, o índice SHALL aparecer sem dado.

#### Scenario: API sem o índice
- **WHEN** a API não devolve a cotação de um índice da faixa
- **THEN** o cartão mostra "—" no preço e na variação
- **AND** nenhum valor escrito no código aparece

### Requirement: Recarga do gráfico pela classe do ativo
O gráfico do Mercado SHALL recarregar no intervalo da classe do ativo exibido. Para ativo da B3 o intervalo SHALL ser o da B3, sem opção mais rápida; para os demais, o seletor SHALL oferecer só intervalos iguais ou acima do mínimo configurado.

#### Scenario: Ação da B3
- **WHEN** o gráfico mostra uma ação da B3 com o pregão aberto
- **THEN** a série recarrega no intervalo da B3 e o seletor de intervalo não aparece

#### Scenario: Cripto
- **WHEN** o gráfico mostra um ativo cripto
- **THEN** o seletor oferece 15, 30 e 60 segundos e a recarga continua no fim de semana

### Requirement: Índice da B3 segue o pregão da B3
O rótulo de sessão SHALL classificar `^BVSP` e os índices da B3 pelo pregão da B3.

#### Scenario: Ibovespa de manhã
- **WHEN** o rótulo de `^BVSP` é calculado às 11h de Brasília num dia de pregão
- **THEN** o rótulo é o de pregão aberto
