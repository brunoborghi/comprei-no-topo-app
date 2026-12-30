## ADDED Requirements

### Requirement: Frase de abertura do Mercado
O Mercado MUST abrir com uma frase sobre o ativo selecionado: a distância entre o preço e a máxima de 52 semanas e, se o ativo está na carteira, o peso dele. A frase MUST usar só o que o estado da tela já tem. A busca de ativo MUST ficar depois da frase.

#### Scenario: Ativo da carteira
- **GIVEN** VALE3 selecionado, 4,2% abaixo da máxima de 52 semanas e com 12,8% da carteira
- **WHEN** o Mercado é exibido
- **THEN** a frase informa os dois percentuais

#### Scenario: Ativo fora da carteira
- **WHEN** o ativo selecionado não está na carteira
- **THEN** a frase informa só a distância da máxima

#### Scenario: Sem a faixa de 52 semanas
- **WHEN** a tela não tem a máxima de 52 semanas do ativo
- **THEN** a frase traz só o peso na carteira, ou não aparece se o ativo não está nela

#### Scenario: Troca de ativo
- **WHEN** a pessoa seleciona outro ativo
- **THEN** a frase passa a ser a do novo ativo, sem animação

### Requirement: Frase de abertura do Panorama
A aba Notícias MUST abrir com a manchete do resumo do dia, com a marca de que foi gerada por IA, e, sem resumo, com a contagem de notícias e de quantas citam ativos da carteira. A aba Boletim Focus MUST abrir com a Selic e o IPCA projetados para o ano. As demais abas MUST NOT mostrar frase de abertura.

#### Scenario: Notícias com resumo
- **WHEN** a aba Notícias é exibida com o resumo do dia disponível
- **THEN** a manchete do resumo abre a página, marcada como gerada por IA

#### Scenario: Notícias sem resumo
- **GIVEN** 4 notícias, 2 delas sobre ativos da carteira, e nenhum resumo
- **WHEN** a aba Notícias é exibida
- **THEN** a frase informa 4 notícias e 2 sobre a carteira

#### Scenario: Boletim Focus
- **GIVEN** Selic de 14,00% e IPCA de 4,30% projetados para 2026
- **WHEN** a aba Boletim Focus é exibida
- **THEN** a frase informa os dois números e o ano
