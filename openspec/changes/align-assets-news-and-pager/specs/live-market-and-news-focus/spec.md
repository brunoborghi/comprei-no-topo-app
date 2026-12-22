# Spec Delta: live-market-and-news-focus

## ADDED Requirements

### Requirement: Feed de notícias alinhado à esquerda
Cada item do feed de `Notícias` MUST ocupar a largura útil do card. Título, veículo, tickers e a ação de abrir a matéria MUST compartilhar a mesma borda esquerda da busca e do título da seção. Manchetes de tamanhos diferentes MUST NOT centralizar cada uma no próprio eixo.

#### Scenario: Manchetes longas e curtas na mesma borda
- **GIVEN** o feed de `Notícias` com pelo menos duas manchetes de comprimentos diferentes em um viewport `>= 768px`
- **WHEN** a lista renderiza
- **THEN** os títulos começam na mesma borda esquerda
- **AND** veículo, tickers e `Ler matéria` alinham-se a essa mesma borda
- **AND** nenhum item fica centralizado no meio do card

#### Scenario: Estado vazio continua centralizado
- **GIVEN** um filtro de notícias sem resultado
- **WHEN** o feed renderiza o estado vazio
- **THEN** a mensagem de vazio pode permanecer centralizada
- **AND** a busca e o título da seção continuam alinhados à esquerda

### Requirement: Manchetes antes do briefing
A aba `Notícias` MUST mostrar o feed antes do resumo de IA. O briefing permanece disponível como apoio, sem empurrar as manchetes para baixo da primeira dobra.

#### Scenario: Abrir Notícias com feed carregado
- **GIVEN** o feed de notícias já respondeu
- **WHEN** o usuário abre a aba `Notícias`
- **THEN** as manchetes aparecem antes do bloco de briefing
- **AND** o briefing continua acionável

### Requirement: Símbolo inicial e OHLCV do Mercado
`Mercado ao Vivo` MUST abrir no ativo listado de maior peso da carteira. Sem carteira listada, MUST abrir um índice de referência. OHLCV MUST usar `pt_BR`. No mobile, o candlestick MUST ficar visível sem empilhar faixa, busca, chips, toolbar e OHLCV inteiros acima dele.

#### Scenario: Carteira com posição dominante
- **GIVEN** a carteira tem um ativo listado de maior peso diferente de `PETR4`
- **WHEN** o usuário abre `Mercado ao Vivo` sem símbolo na rota
- **THEN** o gráfico abre nesse ativo de maior peso

#### Scenario: Gráfico mobile acima da dobra
- **GIVEN** `Mercado ao Vivo` em viewport `< 768px`
- **WHEN** a tela renderiza
- **THEN** o candlestick aparece sem rolagem longa pela faixa, busca e chips
- **AND** os preços OHLCV usam vírgula decimal
