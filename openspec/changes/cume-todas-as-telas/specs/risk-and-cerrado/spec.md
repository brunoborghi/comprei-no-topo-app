## ADDED Requirements

### Requirement: Carteira vazia em todas as abas de Risco e metas
Com a carteira vazia, toda aba de Risco e metas MUST mostrar o vazio de primeiro uso, com o motivo e a ação. Nenhuma aba MUST mostrar valores zerados como se fossem resultado.

#### Scenario: Aba Simulações sem carteira
- **WHEN** a carteira está vazia e a pessoa abre a aba Simulações
- **THEN** a aba mostra o vazio com a ação de registrar
- **AND** "R$ 0,00" não aparece como resultado de simulação

### Requirement: Nota identificada pelo ativo
Cada controle de nota MUST ter nome acessível com o ativo a que se refere. Falha, consulta em andamento e importação das notas MUST aparecer como estado da região, e não só no subtítulo do card.

#### Scenario: Leitor de tela na nota
- **WHEN** o leitor de tela foca o deslizante de nota de um ativo
- **THEN** ele anuncia o ativo e a nota atual

#### Scenario: Falha ao ler as notas
- **WHEN** a leitura das notas falha
- **THEN** a região mostra a falha com "Tentar de novo", e a prévia continua disponível

### Requirement: Risco e metas na largura toda
Risco e metas MUST ocupar a largura inteira da área útil. A matriz de correlação MUST dividir a linha com outro bloco em áreas largas, em vez de deixar o resto do card vazio. A legenda das metas MUST manter nome e valor próximos em qualquer largura. Passar o ponteiro sobre uma meta MUST NOT reconstruir o editor de metas.

#### Scenario: Correlação em 2560
- **WHEN** a aba Risco é exibida numa janela de 2560 px
- **THEN** o card da correlação divide a linha com outro bloco

#### Scenario: Legenda das metas em 2560
- **WHEN** a aba Metas é exibida numa janela de 2560 px
- **THEN** o valor de cada meta fica junto do nome, e não na outra ponta da linha

#### Scenario: Ponteiro sobre uma meta
- **WHEN** a pessoa passa o ponteiro sobre uma linha de meta durante a edição
- **THEN** só o realce da linha muda, e o campo em edição mantém o foco e o texto
