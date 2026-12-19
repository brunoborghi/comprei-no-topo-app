# Spec Delta: live-market-and-news-focus

## ADDED Requirements

### Requirement: Coerência de Escala no Fallback Offline e Barra de Controles no Mobile
Quando `Mercado ao Vivo` operar com velas de fallback offline, o preço base gerado MUST refletir a ordem de grandeza real de índices e ativos de referência (`IFIX`, `IBOV`, `BTC`, etc.), e a barra de timeframes e tipo de gráfico no mobile MUST evitar recorte abrupto de controles.

#### Scenario: Escala realista de IFIX e índices no fallback offline
- **GIVEN** a requisição remota de velas falha e `Mercado ao Vivo` recorre ao fallback offline para um índice (ex.: `IFIX`, `IBOV`, `^BVSP`, `BTC`)
- **WHEN** o cabeçalho de cotação e as velas de fallback são gerados
- **THEN** o preço base MUST respeitar a escala realista do índice (ex.: `IFIX` em torno de `3.348` pontos, coerente com o carrossel superior, nunca `47`)
- **AND** a formatação do cabeçalho MUST acompanhar a unidade do símbolo (pontos inteiros com separador de milhar para índices, moeda para ações/FIIs/cripto).

#### Scenario: Barra de timeframe e tipo de gráfico sem corte abrupto no mobile
- **GIVEN** o usuário visualiza o card do gráfico em `Mercado ao Vivo` em viewport `< 768px`
- **WHEN** os seletores de timeframe (`1D` a `5A`) e o seletor de tipo de gráfico (`Candlestick` / `Linha`) são exibidos
- **THEN** todos os controles MUST permanecer acessíveis de forma limpa (seja em duas faixas compactas ou com rótulo curto/scroll com indicação clara), sem cortar palavras ao meio como `Cand`.
