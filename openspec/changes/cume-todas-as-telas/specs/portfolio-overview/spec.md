## ADDED Requirements

### Requirement: Visão geral na largura toda
A Visão geral MUST ocupar a largura inteira da área útil e MUST refluir os blocos pela largura da área, preservando a ordem de blocos de cada visão. Os blocos que vêm depois da coluna lateral MUST ocupar a largura toda. O valor principal MUST ficar fora de card, com os indicadores de apoio na mesma dobra. Redimensionar a janela MUST NOT remontar os blocos nem perder o período escolhido.

#### Scenario: Janela de 2560
- **WHEN** a Visão geral é exibida numa janela de 2560 px, em qualquer das duas visões
- **THEN** não há faixa vazia à direita do conteúdo nem abaixo da coluna lateral
- **AND** a ordem de leitura dos blocos é a mesma da janela de 1440 px
- **AND** "Renda passiva" e "Risco" dividem uma linha, com a mesma altura, os indicadores até o fim de cada card, os nomes completos e a ação na linha do título

#### Scenario: Redimensionar com período escolhido
- **WHEN** a pessoa escolhe "1A" no gráfico de evolução e alarga a janela de 1440 para 2560 px
- **THEN** o período continua "1A" e o gráfico não repete a animação de entrada

#### Scenario: Texto ampliado em tela larga
- **WHEN** a Visão geral é exibida em 1920 px a 150% ou em 2560 px a 200%
- **THEN** o painel de mercado da coluna lateral empilha os itens em vez de dividi-los em duas colunas estreitas

### Requirement: Pendências com estados completos
A tela de Pendências MUST mostrar a falha ocupando a área da página, com a ação de tentar de novo, e MUST informar a hora quando exibe dado antigo. O texto de cada pendência MUST respeitar a largura de leitura em telas largas.

#### Scenario: Falha na leitura
- **WHEN** a leitura da carteira falha e não há dado anterior
- **THEN** a falha ocupa a área do conteúdo, com "Tentar de novo"

#### Scenario: Dado antigo
- **WHEN** a tela mostra as pendências da última leitura válida
- **THEN** ela informa a data e a hora dessa leitura

#### Scenario: Janela de 2560
- **WHEN** a tela é exibida numa janela de 2560 px
- **THEN** o texto de cada pendência não passa de 680 px de largura

## MODIFIED Requirements

### Requirement: Visão geral ordenada pela lente
A Visão geral MUST ordenar seus blocos pela visão escolhida, Técnica ou Fundamentos, sem remover nenhum bloco. Evolução do patrimônio e rentabilidade MUST ser blocos separados, cada um com o próprio período. "Renda passiva" e "Risco" MUST ser vizinhos nas duas visões e MUST dividir a linha só quando os dois cabem inteiros, com os nomes completos dos indicadores e a ação na linha do título. Senão, MUST ficar um embaixo do outro.

#### Scenario: Troca de lente
- **GIVEN** a Visão geral com a visão Fundamentos
- **WHEN** a pessoa escolhe a visão Técnica
- **THEN** rentabilidade, rentabilidade mensal e risco e retorno passam a vir antes de proventos e alocação
- **AND** todos os blocos da visão anterior continuam na página

#### Scenario: Ordem em Fundamentos
- **WHEN** a Visão geral é exibida na visão Fundamentos, em qualquer largura
- **THEN** depois da evolução do patrimônio vêm, nesta ordem, proventos por mês, "Renda passiva", "Risco", alocação, posições, rentabilidade, risco e retorno, rentabilidade mensal e contribuição

#### Scenario: Ordem em Técnica
- **WHEN** a Visão geral é exibida na visão Técnica, em qualquer largura
- **THEN** depois da evolução do patrimônio vêm, nesta ordem, rentabilidade, rentabilidade mensal, risco e retorno, contribuição, alocação, proventos por mês, "Risco", "Renda passiva" e posições

#### Scenario: Renda passiva e Risco sem espaço lado a lado
- **WHEN** a Visão geral é exibida numa janela de 1440 ou de 1920 px com a barra lateral aberta, em qualquer das duas visões
- **THEN** "Renda passiva" e "Risco" ocupam a largura toda, um logo depois do outro, na ordem de leitura da visão

### Requirement: Evolução Patrimonial sem o botão Recalcular
O card `Evolução do patrimônio` da Visão geral MUST exibir a série do patrimônio e, como único controle, o período. A rentabilidade MUST ficar em outro bloco, e não numa aba do card. Os botões `Recalcular` e `Rebalancear` MUST NOT aparecer nesse card. O recálculo MUST ficar no painel da conta, em `Recalcular carteira`.

#### Scenario: Desktop mostra o gráfico sem Recalcular
- **GIVEN** a Visão geral em viewport `>= 768px` com histórico consolidado
- **WHEN** o card `Evolução do patrimônio` é exibido
- **THEN** o cabeçalho mostra o título e o período, sem `Recalcular`, sem `Rebalancear` e sem abas `Patrimônio` e `Retorno %`

#### Scenario: Mobile com desvio não esconde o recálculo atrás do gráfico
- **GIVEN** a Visão geral em viewport `< 768px` com desvio de alocação
- **WHEN** o card `Evolução do patrimônio` é exibido
- **THEN** o card mostra só o período e o gráfico
- **AND** `Recalcular carteira` continua disponível no painel da conta

### Requirement: Leitura contextual da carteira
A Visão Geral SHALL conservar unidade, período, cobertura e atualização durante a comparação.

#### Scenario: Mudança do gráfico e edição de metas
- **WHEN** a pessoa alterna a base e cancela uma edição
- **THEN** o gráfico explicita a referência, os totais próximos continuam distintos e a meta anterior permanece

#### Scenario: Primeira movimentação
- **WHEN** uma carteira vazia inicia registro ou revisão de arquivo
- **THEN** a pessoa pode explorar sem gravar, cancelar a revisão ou retornar à posição após confirmação

#### Scenario: Histórico insuficiente ou parcial
- **WHEN** o intervalo da Visão Geral tem lacunas ou não possui uma série comparável
- **THEN** a tela informa o intervalo efetivamente exibido, identifica cobertura parcial e exige dois meses consecutivos para desenhar uma linha
- **AND** índices sem dados ficam fora das opções de comparação e a consulta não sintetiza uma trajetória usando o saldo atual

#### Scenario: Simulação e persistência de metas
- **WHEN** a soma diverge de 100% além da tolerância de 0,05 ponto percentual
- **THEN** suspender o rateio e o salvamento, oferecer normalização e permitir cancelar a edição
- **AND** distribuir as sobras por maior fração, preservar classes zeradas quando houver peso positivo e fechar o aporte em centavos quando houver déficit
- **AND** uma atualização equivalente mantém o rascunho e o sucesso depende da confirmação do servidor

#### Scenario: Atualização de cotações durante a consulta
- **WHEN** os preços mudam entre duas leituras mensais
- **THEN** identificar o horário da atualização quando disponível e distinguir o saldo corrente da série mensal
- **AND** manter o estado indisponível dos indicadores sem base suficiente

#### Scenario: Carregamento inicial e primeiro acesso
- **WHEN** a carteira autenticada ainda não respondeu
- **THEN** usar os esqueletos do sistema, com a forma dos indicadores, da evolução e da saúde na Visão geral e a das posições em Meus ativos
- **AND** manter o pulso enquanto a espera durar, sem interpretar demora ou falha como carteira nova
- **AND** na atualização manter o conteúdo disponível e apresentar recuperação em caso de erro
- **AND** só oferecer o guia inicial após leitura concluída sem posições nem histórico, oferecendo extrato a quem já possui histórico

#### Scenario: Indicadores com sinais opostos
- **WHEN** o resultado sobre custo e a rentabilidade acumulada têm sinais distintos
- **THEN** cada percentual identifica a respectiva base e conserva o sinal
- **AND** com valores ocultos, só o dinheiro fica mascarado: os dois percentuais, o DY ponderado e a direção do ícone continuam à vista

#### Scenario: Retorno à primeira posição confirmada
- **WHEN** uma compra ou aporte cria uma posição de ticker e classe antes ausentes e a tentativa da mesma conta é confirmada
- **THEN** abrir o Raio-X da posição retornada com quantidade positiva em painel no desktop e página com retorno no celular
- **AND** preservar a origem no fechamento e não simular uma posição se a leitura após a escrita falhar

#### Scenario: Revisão de quantidade
- **WHEN** a pessoa altera a quantidade pelo teclado depois de usar um atalho
- **THEN** recalcular o total e destacar apenas o atalho que corresponde à quantidade atual
