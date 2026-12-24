## ADDED Requirements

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
- **THEN** usar CntAreaSkeleton com quatro indicadores, evolução e saúde na Visão Geral e a variante de posições em Meus Ativos
- **AND** interromper o pulso após 4,8 segundos, sem interpretar demora ou falha como carteira nova
- **AND** na atualização manter o conteúdo disponível e apresentar recuperação em caso de erro
- **AND** só oferecer o guia inicial após leitura concluída sem posições nem histórico, oferecendo extrato a quem já possui histórico

#### Scenario: Indicadores com sinais opostos
- **WHEN** o resultado sobre custo e a rentabilidade acumulada têm sinais distintos
- **THEN** cada percentual identifica a respectiva base e conserva o sinal
- **AND** a privacidade oculta os dois percentuais, o DY ponderado e a direção do ícone

#### Scenario: Retorno à primeira posição confirmada
- **WHEN** uma compra ou aporte cria uma posição de ticker e classe antes ausentes e a tentativa da mesma conta é confirmada
- **THEN** abrir o Raio-X da posição retornada com quantidade positiva em painel no desktop e página com retorno no celular
- **AND** preservar a origem no fechamento e não simular uma posição se a leitura após a escrita falhar

#### Scenario: Revisão de quantidade
- **WHEN** a pessoa altera a quantidade pelo teclado depois de usar um atalho
- **THEN** recalcular o total e destacar apenas o atalho que corresponde à quantidade atual
