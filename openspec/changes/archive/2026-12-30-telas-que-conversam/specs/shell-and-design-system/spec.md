## ADDED Requirements

### Requirement: Frase de abertura da página
Toda página da carteira, do mercado e do planejamento MUST abrir com uma frase calculada pelos dados que a própria página já tem, sem requisição nova. A frase MUST aparecer seja qual for a preferência "Mostrar leitura dos gráficos", MUST ser cabeçalho para o leitor de tela e MUST ter a versão seca como padrão. Com valores ocultos, MUST sair dela só o que é dinheiro ou quantidade de cotas. Só a manchete do resumo de notícias MAY vir de IA.

#### Scenario: Página com dados
- **GIVEN** uma carteira carregada
- **WHEN** a pessoa abre Risco e metas
- **THEN** a primeira linha do conteúdo é uma frase com a concentração da carteira
- **AND** o leitor de tela a anuncia como cabeçalho

#### Scenario: Leitura dos gráficos desligada
- **GIVEN** a preferência "Mostrar leitura dos gráficos" desligada
- **WHEN** uma página com dados é exibida
- **THEN** a frase de abertura aparece
- **AND** a frase de cada gráfico continua fora da tela

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** a Visão geral é exibida
- **THEN** a frase mostra a distância do topo em percentual e o tempo
- **AND** não mostra o valor do topo em reais

#### Scenario: Sem dado para a frase
- **WHEN** a página não tem o dado da frase nem o da reserva
- **THEN** a frase não aparece e não ocupa espaço

#### Scenario: Manchete do resumo de notícias
- **WHEN** a frase de abertura é a manchete do resumo do dia
- **THEN** ela traz a marca de que foi gerada por IA

#### Scenario: Carregando, vazia ou com falha
- **WHEN** a página está carregando, a carteira está vazia ou a leitura falhou
- **THEN** vale o estado que a página já tem, sem frase calculada

#### Scenario: Linha reservada na carga
- **WHEN** uma página em que a frase é esperada está carregando
- **THEN** o esqueleto guarda a altura de uma linha da frase
- **AND** uma frase de uma linha chega sem deslocar o conteúdo
- **AND** o Extrato mantém "Carregando extrato" no lugar da linha

### Requirement: Quebra de linha da frase de abertura
A quebra de linha da frase de abertura MUST NOT separar um valor da unidade nem o dia do mês, e MUST NOT deixar uma palavra curta sozinha na última linha.

#### Scenario: Valor no fim da linha
- **GIVEN** a frase com "R$ 440,6 mil" e uma largura de `390px`
- **WHEN** a linha quebra perto do valor
- **THEN** "R$ 440,6 mil" fica inteiro na mesma linha

#### Scenario: Última palavra
- **WHEN** a frase ocupa duas linhas
- **THEN** a segunda linha tem mais de uma palavra

### Requirement: Ordem de abertura da página
Toda página MUST abrir nesta ordem, do alto para baixo: aviso que exige ação, abas, frase de abertura, número principal com os indicadores, busca e filtros, conteúdo. Onde a página já tem número principal, a frase MUST ficar acima dele e o número MUST manter o destaque. A página Travessia é a exceção: abre com o título em cartaz.

#### Scenario: Página com número principal
- **WHEN** Proventos é exibida com renda no ano
- **THEN** a frase aparece acima de "Recebido" no ano
- **AND** o total recebido continua sendo o primeiro número da página

#### Scenario: Página com busca
- **WHEN** o Mercado é exibido
- **THEN** a busca de ativo aparece depois da frase

#### Scenario: Celular
- **GIVEN** uma largura de `390px`
- **WHEN** a Visão geral termina de carregar
- **THEN** aviso pendente, frase, patrimônio e resultado aparecem antes do gráfico

### Requirement: Caminhos da tela
Uma página MAY mostrar até três caminhos, calculados pelos dados dela, cada um com um texto e um destino em outra tela ou em outra seção. Um caminho MUST NOT aparecer sem destino que funcione, MUST NOT mostrar dinheiro nem quantidade de cotas, MUST NOT virar notificação e MUST NOT levar ao registro de uma compra. Sem nenhum caminho, o bloco MUST NOT ocupar espaço. Os próximos passos da Travessia continuam só na página dela.

#### Scenario: Caminho com destino
- **GIVEN** uma classe 9 pontos percentuais acima da meta
- **WHEN** a pessoa toca o caminho em Risco e metas
- **THEN** a aba Metas é aberta

#### Scenario: Mais de três caminhos possíveis
- **WHEN** a página tem quatro caminhos possíveis
- **THEN** só os três de maior prioridade aparecem

#### Scenario: Nenhum caminho
- **WHEN** nenhum caminho tem dado
- **THEN** o bloco não aparece e não ocupa espaço

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** os caminhos são exibidos
- **THEN** os textos são os mesmos, porque só usam percentual, data e código

### Requirement: Lugar dos caminhos
Em toda página que os tem, os caminhos MUST ficar logo depois dos indicadores, na largura de leitura. A exceção é o Mercado em janela a partir de 1200 px, em que o caminho fica ao lado da busca. A entrada ou a saída do bloco MUST NOT desfazer o estado do que vem depois dele. Um caminho cujo destino já está à vista MUST NOT aparecer.

#### Scenario: Risco e metas e Mercado
- **GIVEN** uma janela de 390 px
- **WHEN** Risco e metas e o Mercado mostram caminhos
- **THEN** o bloco aparece logo depois dos indicadores nas duas páginas

#### Scenario: O bloco entra durante o uso
- **GIVEN** a pessoa digitando na busca de Meus ativos
- **WHEN** a contagem de compras em travessia chega e o bloco aparece
- **THEN** a busca mantém o texto e o foco

### Requirement: Nome do patrimônio
A soma do saldo de todos os ativos MUST se chamar "Patrimônio" na Visão geral, em Meus ativos e em Independência financeira, com o rótulo vindo do catálogo de termos. Uma variação dessa conta MUST dizer qual é: "parcial" quando falta preço, "filtrado" com filtro e "simulado" com valor digitado. O último ponto da série mensal, na Travessia, MUST se chamar "Patrimônio no último fechamento".

#### Scenario: A mesma conta em três telas
- **WHEN** a pessoa vê a soma dos ativos na Visão geral, em Meus ativos sem filtro e na Independência com o saldo da carteira
- **THEN** o rótulo é "Patrimônio" nas três

#### Scenario: Meus ativos com filtro
- **WHEN** um filtro deixa parte das posições em Meus ativos
- **THEN** o rótulo é "Patrimônio filtrado"

#### Scenario: Travessia
- **WHEN** a pessoa vê o último ponto da linha na Travessia
- **THEN** o rótulo é "Patrimônio no último fechamento"

### Requirement: Nomes de topo e de independência
A distância entre o valor atual e o maior valor MUST se chamar "Distância do topo" como indicador e "abaixo do topo" dentro de frase, com o rótulo vindo do catálogo de termos. A meta de viver de renda MUST se chamar "Independência financeira" em todo rótulo; `FIRE` fica na busca e na ajuda.

#### Scenario: Distância do topo em três telas
- **WHEN** a pessoa vê a distância do topo em Meus ativos, no Raio-X e na Tabela
- **THEN** o rótulo é "Distância do topo" nas três

#### Scenario: Independência na Visão geral
- **WHEN** a Visão geral mostra o progresso da meta de renda
- **THEN** o título é "Independência financeira"

#### Scenario: Busca por FIRE
- **WHEN** a pessoa busca por `FIRE`
- **THEN** o resultado leva a Independência financeira
