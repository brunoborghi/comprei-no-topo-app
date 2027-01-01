# Capability: Visão Geral Executiva da Carteira

## Purpose
Fornece o painel executivo completo (`visao-geral`) consolidando patrimônio, rentabilidade, dividend yield, score fundamentalista, saúde de risco, maiores altas e baixas do dia, resumo de mercado, Independência financeira, próximos proventos e alertas disparados.

## Requirements

### Requirement: Faixa de 4 KPIs Executivos
The Overview screen MUST display a summary band with market terms as labels:
1. **Patrimônio** (BRL, masked when privacy is active) + valor investido.
2. **Resultado** sobre o custo (BRL e percentual).
3. **Proventos projetados (12m)** + Dividend Yield.
4. **Rentabilidade** acumulada, com o período de referência.

#### Scenario: Grade 2x2 no mobile para reduzir rolagem
- GIVEN the user opens the Overview screen on a mobile viewport (`< 768px`)
- WHEN the summary band renders
- THEN patrimônio e resultado MUST lead the band and the other indicators MUST follow with legible typography and zero text truncation or overflow
- AND the wealth evolution chart MUST become reachable with minimal vertical scrolling.

#### Scenario: Recálculo dinâmico com cotações ao vivo
- GIVEN live quotes are fetched from `GET /api/market/quotes`
- WHEN a listed asset price changes
- THEN the Overview screen MUST recalculate balance, percentage change and weight while preserving custom-curve assets (`Previdência / Outros`) untouched by exchange quotes.

#### Scenario: Só proventos anunciados
- **WHEN** a carteira conhece apenas pagamentos já anunciados
- **THEN** o terceiro indicador passa a ser `Proventos a receber`

#### Scenario: Indicadores conforme a visão
- **WHEN** a pessoa troca entre as visões Técnica e Fundamentos
- **THEN** a faixa pode trazer outros indicadores da visão, sem retirar patrimônio e resultado

#### Scenario: Resultado e rentabilidade com sinais opostos
- **WHEN** o resultado sobre o custo é negativo e a rentabilidade é positiva
- **THEN** cada valor mantém o próprio sinal e oferece a explicação da diferença

### Requirement: Blocos Analíticos de Profundidade
The Overview screen MUST display wealth evolution (with non-overlapping mobile X-axis labels), allocation vs class targets (distinguishing `Na meta` vs `Acima da meta`), daily movers & top positions, portfolio health (Volatility, Sharpe, Beta unified with `Risco e Metas`), market pulse & news (`pt_BR`), and FIRE progress unified with `Simulador FIRE` and `Proventos`.

#### Scenario: Consistência de Beta e Meta FIRE com demais telas
- GIVEN the user views `Saúde e Risco da Carteira` and `Independência financeira` on the Overview screen
- WHEN the user navigates to `Risco e Metas` or `Simulador FIRE` without changing portfolio data or preferences
- THEN the portfolio Beta vs IBOV and the FIRE target income/patrimony/progress MUST match identically across all screens.

#### Scenario: Edição de metas de alocação com persistência
- GIVEN the user adjusts target percentages across the 6 asset classes
- WHEN the sum of targets differs from `100%`
- THEN `Salvar metas` MUST remain disabled with an explicit inline explanation (and quick `Normalizar para 100%` action)
- AND WHEN the user saves valid targets summing `100%`, the targets MUST persist locally and sync to `/users/{uid}` in Firestore if signed in.

### Requirement: Responsive Mobile KPI Cards Without Truncated Currency Values
KPI cards displayed in 2x2 grids on mobile viewports SHALL scale or adapt primary monetary values and concise titles so financial totals are never truncated with ellipses.

#### Scenario: Viewing 2x2 KPI grids on a narrow mobile screen
- **WHEN** the user opens Overview or FIRE Simulator on a mobile viewport (`< 420px` width)
- **THEN** primary currency and metric values remain completely readable without ellipsis truncation and card headers fit cleanly

### Requirement: Full-Width Focus BCB Banner on Mobile Overview
The market expectations summary (Boletim Focus) inside the `Mercado hoje` section SHALL stretch to the full available width on mobile viewports, aligned with the market index grid above it.

#### Scenario: Viewing Market Pulse on mobile Overview
- **WHEN** the user scrolls to `Mercado hoje` on mobile
- **THEN** the market expectations summary spans the full card width rather than shrinking and centering inside the container

### Requirement: Pulse de cotações enquanto a Visão Geral estiver visível
Enquanto a Visão Geral estiver visível, o app MUST atualizar as cotações dos ativos listados e dos índices de referência em intervalo de 15 segundos. O pulse MUST pausar quando o app ou a aba estiver em background e MUST retomar ao voltar ao primeiro plano. Ativos de curva customizada (`Previdência / Outros`, Tesouro e Renda Fixa) MUST permanecer intocados pelas cotações de bolsa.

#### Scenario: Oscilação diária acompanha o pregão
- **GIVEN** a Visão Geral aberta com ativos listados e pregão em andamento
- **WHEN** passam 15 segundos com a tela visível
- **THEN** preços, saldos, pesos e a variação diária são recalculados com as cotações mais recentes de `GET /api/market/quotes`

#### Scenario: Pulse pausa em background
- **GIVEN** o pulse de cotações ativo na Visão Geral
- **WHEN** o app ou a aba vai para background
- **THEN** novas buscas de cotação param
- **AND** ao retornar ao primeiro plano o pulse retoma e busca cotações imediatamente

### Requirement: Maiores altas e baixas com pelo menos cinco ativos
O card `Maiores Altas e Baixas da Carteira` MUST listar até 5 ativos em alta e até 5 em queda, ordenados pela variação diária. A variação exibida MUST ser a oscilação do pregão, nunca o lucro acumulado desde o preço médio. Com o pulse de cotações ativo, a ordem e os percentuais MUST atualizar sem ação manual.

#### Scenario: Carteira com mais de cinco altas e cinco quedas
- **GIVEN** uma carteira com pelo menos 6 ativos listados em alta e 6 em queda no dia
- **WHEN** a Visão Geral renderiza o card de maiores altas e baixas
- **THEN** cada coluna mostra 5 ativos, do maior percentual para o menor em valor absoluto dentro do lado correspondente

#### Scenario: Pulse reordena o ranking
- **GIVEN** o card visível com o pulse de cotações ativo
- **WHEN** a variação diária de um ativo listado muda o bastante para alterar o top 5
- **THEN** o ranking e os percentuais refletem a nova cotação sem o usuário puxar para atualizar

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

### Requirement: Saúde da carteira com o mesmo cálculo de Risco
Volatilidade, Sharpe e beta da Visão Geral MUST ser os mesmos valores de `Risco e Metas`. A home MUST NOT estimar essas métricas por constante de classe.

#### Scenario: Saúde igual nas duas telas
- **GIVEN** a mesma carteira sem mudança de posição
- **WHEN** o usuário compara a saúde da Visão Geral com `Risco e Metas`
- **THEN** volatilidade, Sharpe e beta coincidem

### Requirement: Empty state da carteira com ação
Se a Visão Geral não tiver posição, a tela MUST oferecer importar, lançar ou explorar. Depois do skeleton, a UI MUST NOT permanecer em `Carregando carteira...` como estado final.

#### Scenario: Primeiro acesso sem posição
- **GIVEN** uma conta autenticada sem ativos
- **WHEN** a Visão Geral termina a carga
- **THEN** o empty state oferece o próximo passo
- **AND** não fica preso na mensagem de carregamento

### Requirement: Pulso e alocação em pt_BR
Percentuais da alocação e da Independência financeira na Visão Geral MUST usar vírgula decimal. A classe de produtos customizados MUST aparecer como `Outros Ativos`. Manchete do pulso MUST usar título em português quando a fonte ou o payload trouxer esse título. A UI MUST NOT inventar tradução.

#### Scenario: Alocação com vírgula e nome vigente
- **GIVEN** a Visão Geral com alocação e Independência financeira
- **WHEN** os percentuais e o nome da classe customizada renderizam
- **THEN** o percentual usa vírgula, como `35,5%`
- **AND** a classe aparece como `Outros Ativos`

### Requirement: Distância do topo
O gráfico de evolução do patrimônio MUST mostrar o nível do maior valor da série e a distância entre esse nível e o valor atual, e MUST ter uma frase que descreve essa distância no rótulo de acessibilidade. Junto do gráfico, a frase MUST aparecer na tela só com a preferência "Mostrar leitura dos gráficos". A mesma frase MUST abrir a Visão geral, como frase de abertura da página, seja qual for a preferência. O cálculo MUST usar a mesma série do gráfico, sem rota nova.

#### Scenario: Carteira abaixo do topo
- **GIVEN** uma série em que o último valor é menor que o maior valor
- **WHEN** o gráfico é exibido
- **THEN** o nível do topo aparece tracejado do maior valor até a borda direita
- **AND** o vão entre o nível e a série aparece hachurado
- **AND** a frase informa a distância em percentual, o valor do topo e há quantos dias

#### Scenario: Carteira no topo
- **GIVEN** uma série em que o último valor é o maior
- **WHEN** o gráfico é exibido
- **THEN** não há hachura
- **AND** a frase informa desde quando a carteira está no topo

#### Scenario: Valores ocultos
- **WHEN** o modo de privacidade está ativo
- **THEN** o nível e a hachura permanecem
- **AND** a frase não mostra valores em reais

#### Scenario: Frase na abertura com a leitura desligada
- **GIVEN** a preferência "Mostrar leitura dos gráficos" desligada
- **WHEN** a Visão geral é exibida com uma série abaixo do topo
- **THEN** a frase da distância aparece acima do patrimônio
- **AND** não aparece de novo junto do gráfico

#### Scenario: Série sem topo a medir
- **WHEN** a série tem menos de três valores ou é plana
- **THEN** a Visão geral não mostra frase de abertura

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

### Requirement: Recuperação da carteira por contexto
O painel SHALL diferenciar indisponibilidade, vazio confirmado e histórico sem posições.

#### Scenario: Falha inicial ou de atualização
- **WHEN** a consulta falha
- **THEN** há nova tentativa e dados anteriores sinalizados apenas para a mesma conta. Só o vazio confirmado sugere primeiro registro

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

### Requirement: Rentabilidade acumulada (TWR) e comparativo mensal Carteira vs CDI na Visão Geral
A tela `Visão Geral` MUST exibir a **Rentabilidade acumulada (TWR)** da carteira ao lado do **Resultado** sobre o custo, e apresentar a curva comparativa mensal **Carteira (TWR) vs CDI** com a série de retorno publicada pela API. `monthlyProfitability` MUST ser usada só quando a revisão não traz o relatório de retornos.

#### Scenario: Visualização da Rentabilidade TWR vs CDI na Visão Geral
- **GIVEN** um snapshot consolidado contendo `totalVariationPct`, `totalProfitabilityPct` e `monthlyProfitability`
- **WHEN** o usuário abre a `Visão Geral`
- **THEN** o card de retorno exibe tanto o Resultado quanto a Rentabilidade acumulada (TWR), e o gráfico de performance compara a curva TWR da carteira contra o CDI acumulado real do período

### Requirement: Rótulo da quantidade ajustada por desdobramento
A memória da rentabilidade e a tabela mensal de `Visão geral` MUST apresentar a estimativa `split_adjusted` como "Quantidade ajustada pelo desdobramento".

#### Scenario: Mês com quantidade ajustada
- **GIVEN** um mês cuja estimativa é `split_adjusted`
- **WHEN** o usuário consulta a memória da rentabilidade do ativo
- **THEN** o mês aparece como estimado, com o texto "Quantidade ajustada pelo desdobramento"

### Requirement: Visão geral em ordem de prioridade
A Visão geral MUST apresentar o patrimônio e os indicadores da carteira antes do gráfico de evolução, e os avisos que exigem ação antes deles. O patrimônio MUST NOT se repetir em destaque na mesma tela. Depois do gráfico, a ordem dos blocos MUST seguir `Visão geral ordenada pela lente`. Risco e metas MUST aparecer como resumo com acesso à tela completa.

#### Scenario: Primeira tela no celular
- **GIVEN** uma largura de `390px` e texto a 100%
- **WHEN** a carteira termina de carregar
- **THEN** aviso pendente, patrimônio e resultado aparecem antes do gráfico

#### Scenario: Resumo de risco e metas
- **WHEN** a pessoa chega ao resumo de risco e metas
- **THEN** vê os sinais de risco e os desvios da meta, com o caminho para Risco e metas

### Requirement: Patrimônio parcial explicado
Quando houver ativo sem preço, a Visão geral MUST informar junto do valor quantos ativos ficaram de fora e MUST comparar patrimônio e valor investido na mesma base.

#### Scenario: Dois ativos sem preço
- **GIVEN** 2 de 13 ativos sem preço
- **WHEN** a Visão geral mostra o patrimônio
- **THEN** o texto informa que 2 de 13 ativos ficaram fora do valor e permite ver quais
- **AND** o gráfico não sugere perda causada pela falta de preço

### Requirement: Lembrança da Travessia na Visão geral
A Visão geral MAY mostrar uma lembrança da Travessia, no máximo uma por vez, em uma linha dispensável abaixo do cabeçalho. Uma lembrança dispensada MUST NOT voltar. A lembrança MUST NOT disparar requisição, MUST NOT usar modal nem animação, e MUST NOT lembrar uma compra que hoje está abaixo do preço pago.

#### Scenario: Aniversário de uma compra com ganho
- **GIVEN** uma compra feita há um ano cujo ativo hoje vale 31% mais que o preço pago
- **WHEN** a Visão geral é aberta
- **THEN** a linha informa a compra de um ano atrás e a variação de 31%

#### Scenario: Compra com perda
- **GIVEN** uma compra feita há um ano cujo ativo hoje vale menos que o preço pago
- **WHEN** a Visão geral é aberta
- **THEN** essa compra não aparece como lembrança

#### Scenario: Lembrança dispensada
- **GIVEN** uma lembrança que a pessoa fechou
- **WHEN** a Visão geral é aberta de novo no mesmo aparelho
- **THEN** essa lembrança não aparece

#### Scenario: Sem lembrança
- **WHEN** não há lembrança a mostrar
- **THEN** a linha não ocupa espaço na página

### Requirement: Rentabilidade da classe pelo resumo gerencial
A lista de ativos MUST mostrar, no cabeçalho de cada classe, a rentabilidade de `managementScope.classes` quando o relatório a traz, com a nota de qualidade correspondente. Sem esse campo, o comportamento anterior MUST ser preservado.

#### Scenario: Classe estimada
- **GIVEN** um relatório com a classe em qualidade `estimated`
- **WHEN** a lista de ativos é exibida
- **THEN** o cabeçalho mostra a rentabilidade e a nota de estimativa

#### Scenario: Classe parcial
- **GIVEN** um relatório com a classe em qualidade `partial` e dois meses bloqueados
- **WHEN** a lista de ativos é exibida
- **THEN** o cabeçalho mostra a rentabilidade e a nota "2 meses sem dado"

#### Scenario: Classe indisponível
- **GIVEN** um relatório com a classe em qualidade `unavailable`
- **WHEN** a lista de ativos é exibida
- **THEN** o cabeçalho mostra o motivo do bloqueio no lugar do número

#### Scenario: Resumo sem o campo
- **GIVEN** um relatório sem `managementScope.classes`
- **WHEN** a lista de ativos é exibida
- **THEN** o cabeçalho usa a fonte anterior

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
A tela de Pendências MUST mostrar a falha ocupando a área da página, com a ação de tentar de novo, e MUST informar a hora quando exibe dado antigo. O texto de cada pendência MUST usar a largura do cartão em que está.

#### Scenario: Falha na leitura
- **WHEN** a leitura da carteira falha e não há dado anterior
- **THEN** a falha ocupa a área do conteúdo, com "Tentar de novo"

#### Scenario: Dado antigo
- **WHEN** a tela mostra as pendências da última leitura válida
- **THEN** ela informa a data e a hora dessa leitura

#### Scenario: Janela de 2560
- **WHEN** a tela é exibida numa janela de 2560 px
- **THEN** o texto de cada pendência só quebra quando não cabe na largura do cartão

### Requirement: Distância do topo dita uma vez
Quando a frase de abertura da Visão geral informa a distância do topo, a nota do último ponto do gráfico MUST NOT repetir o percentual. A nota dos demais pontos continua com ele.

#### Scenario: Último ponto do gráfico
- **GIVEN** a frase de abertura com a distância do topo
- **WHEN** a pessoa vê a nota do último ponto
- **THEN** ela diz só quanto o patrimônio está acima ou abaixo do investido

### Requirement: Frase de abertura de Pendências
Pendências MUST abrir com uma frase que conta os itens a conferir e os que se atualizam sozinhos.

#### Scenario: Itens a conferir
- **GIVEN** 2 itens a conferir e 1 em atualização automática
- **WHEN** Pendências é exibida
- **THEN** a frase informa os dois números

#### Scenario: Nada a conferir
- **WHEN** não há item a conferir
- **THEN** a frase informa que não há nada a conferir
