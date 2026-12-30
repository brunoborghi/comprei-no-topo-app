## ADDED Requirements

### Requirement: Frase de abertura de Risco e metas
A aba Risco MUST abrir com uma frase que traz a leitura em palavras da diversificação e o peso das três maiores posições.

#### Scenario: Concentração moderada
- **GIVEN** diversificação lida como moderada e três posições com 67% da carteira
- **WHEN** a aba Risco é exibida
- **THEN** a frase informa a concentração moderada e os 67%

#### Scenario: Menos de três posições
- **WHEN** a carteira tem duas posições
- **THEN** a frase informa que toda a carteira está em duas posições

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** a aba Risco é exibida
- **THEN** a frase é a mesma

### Requirement: Maior queda com a linha do topo
A aba Risco MUST mostrar a queda máxima em um bloco próprio, antes da concentração, com uma frase que informa o tamanho e o período da queda e com a linha do patrimônio no período, o alfinete no topo de onde a queda partiu, o nível tracejado e o vão hachurado. O indicador de queda máxima MUST NOT se repetir no bloco de volatilidade. Sem a série do patrimônio, o bloco MUST mostrar a frase e as datas, sem desenho. O bloco MUST NOT pedir dado novo à API.

#### Scenario: Queda com série
- **GIVEN** uma queda máxima de 9,1% entre 03/02/2026 e 07/04/2026 e a série do patrimônio do período
- **WHEN** a aba Risco é exibida
- **THEN** o bloco informa 9,1%, de fevereiro a abril de 2026
- **AND** o desenho marca o topo e hachura o vão até a linha

#### Scenario: Sem série
- **WHEN** a série do patrimônio não está disponível
- **THEN** o bloco mostra a frase e as datas, sem desenho

#### Scenario: Nenhuma queda
- **WHEN** a queda máxima do período é zero
- **THEN** a frase informa que não houve queda no período analisado

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** o bloco é exibido
- **THEN** percentual, datas, nível e hachura permanecem
- **AND** a escala em reais não aparece

### Requirement: Um percentual só para a maior queda
No bloco da maior queda, o percentual MUST ser só o da frase. O desenho usa o saldo de fim de mês, que mede a queda de outro jeito, e MUST NOT trazer percentual próprio.

#### Scenario: Cursor no desenho
- **GIVEN** uma queda de 9,1% pela rentabilidade diária e de 8,9% pelo saldo mensal
- **WHEN** a pessoa passa pelos pontos do desenho
- **THEN** o desenho não mostra o percentual de cada ponto

### Requirement: Caminhos de Risco e metas
A aba Risco MUST oferecer como caminhos, quando houver dado: o maior desvio da meta a partir de 5 pontos percentuais, com destino na aba Metas; o número de compras em travessia, com destino na aba Topos da Travessia; e a maior posição a partir de 25% da carteira, com destino no Raio-X dela.

#### Scenario: Desvio acima do limite
- **GIVEN** Ações BR 9 pontos percentuais acima da meta
- **WHEN** a aba Risco é exibida
- **THEN** há um caminho com a classe e o desvio, que abre a aba Metas

#### Scenario: Desvio abaixo do limite
- **WHEN** o maior desvio é de 3 pontos percentuais
- **THEN** esse caminho não aparece
