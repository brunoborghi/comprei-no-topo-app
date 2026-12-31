## ADDED Requirements

### Requirement: Frase de abertura do Mercado
O Mercado MUST abrir com uma frase que informa o peso do ativo selecionado na carteira. Um ativo fora da carteira ou um índice MUST NOT ter frase. A frase MUST usar só o que o estado da tela já tem. A distância da máxima de 52 semanas entra na frase com a mudança da Brapi, quando a cotação trouxer a máxima. A busca de ativo MUST ficar depois da frase.

#### Scenario: Ativo da carteira
- **GIVEN** VALE3 selecionado, com 12,8% da carteira
- **WHEN** o Mercado é exibido
- **THEN** a frase informa VALE3 e 12,8%

#### Scenario: Ativo fora da carteira
- **WHEN** o ativo selecionado não está na carteira
- **THEN** não há frase de abertura e ela não ocupa espaço

#### Scenario: Troca de ativo
- **WHEN** a pessoa seleciona outro ativo
- **THEN** a frase passa a ser a do novo ativo, sem animação

### Requirement: Caminho do ativo no Mercado
Quando o ativo selecionado está na carteira, o Mercado MUST oferecer um caminho para o Raio-X dele. Em janela a partir de 1200 px, o caminho MUST ficar ao lado da busca, na mesma linha, e MUST NOT tirar altura do gráfico. Abaixo disso, ou quando o texto ampliado não couber na linha, MUST ficar no bloco de caminhos, depois da faixa de índices.

#### Scenario: Tela larga
- **GIVEN** VALE3 selecionado e na carteira, numa janela de 1440 px
- **WHEN** o Mercado é exibido
- **THEN** "VALE3 está na sua carteira" aparece ao lado da busca, na altura dela
- **AND** o toque abre o Raio-X de VALE3

#### Scenario: Celular
- **GIVEN** o mesmo ativo numa janela de 390 px
- **WHEN** o Mercado é exibido
- **THEN** o caminho aparece no bloco de caminhos, depois da faixa de índices

#### Scenario: Ativo fora da carteira
- **WHEN** o ativo selecionado não está na carteira
- **THEN** não há caminho, e a busca ocupa o lugar dele

### Requirement: Frase de abertura do Panorama
A aba Notícias MUST abrir com a manchete do resumo do dia, com a marca de que foi gerada por IA, e o painel do resumo MUST NOT repeti-la. Sem resumo, MUST abrir com a contagem de notícias e de quantas citam ativos da carteira. A aba Boletim Focus MUST abrir com a Selic e o IPCA projetados para o ano. As demais abas MUST NOT mostrar frase de abertura.

#### Scenario: Notícias com resumo
- **WHEN** a aba Notícias é exibida com o resumo do dia disponível
- **THEN** a manchete do resumo abre a página, marcada como gerada por IA e com ponto final
- **AND** não aparece de novo no painel do resumo

#### Scenario: Notícias sem resumo
- **GIVEN** 4 notícias, 2 delas sobre ativos da carteira, e nenhum resumo
- **WHEN** a aba Notícias é exibida
- **THEN** a frase informa 4 notícias e 2 sobre a carteira

#### Scenario: Boletim Focus
- **GIVEN** Selic de 14,00% e IPCA de 4,30% projetados para 2026
- **WHEN** a aba Boletim Focus é exibida
- **THEN** a frase informa os dois números e o ano
