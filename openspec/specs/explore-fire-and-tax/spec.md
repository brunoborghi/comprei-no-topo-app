# Capability: Explorar Ativos, Simulador FIRE e Imposto de Renda

## Purpose
Agrupa as ferramentas de descoberta e planejamento de longo prazo: Buscador fundamentalista (Screener), painel especializado de FIIs, Comparador lado a lado (até 4 ativos), Alertas de Preço persistidos, Simulador FIRE interativo e apuração mensal/anual de IR e DARF.

## Requirements

### Requirement: Explorar Ativos (4 Sub-abas)
The `Explorar Ativos` workspace MUST organize 4 dedicated views, all backed by the authenticated market catalog rather than a synthetic local list:
1. **Buscador (Screener)**: filtros por classe, P/L máximo, P/VP máximo, DY mínimo, ROE mínimo e busca, com paginação de plataforma.
2. **FIIs**: tabela/cartões com tipo (Tijolo/Papel/Híbrido/FOF), P/VP, vacância física, cap rate, último rendimento e liquidez diária, a partir dos FIIs do catálogo, também paginados.
3. **Comparador**: comparação lado a lado de 1 a 4 ativos (persistido em `compareTickers`) por valuation, rentabilidade, eficiência e dividendos. O comparador MUST iniciar vazio até o usuário escolher ativos.
4. **Alertas de Preço**: regras `below_price`, `above_price`, `below_bazin`, `below_graham` e `pvp_below` persistidas em `/users/{uid}/priceAlerts/{alertId}`, com avaliação em tempo real contra cotações ao vivo.

#### Scenario: Disparo de alerta de preço
- GIVEN an active alert exists for `ITUB4` with `below_price` at `38.00` and the live quote is `36.80`
- WHEN alerts are evaluated
- THEN the alert MUST be flagged as triggered and counted in the shell alert badge.

#### Scenario: Screener paginado a partir do catálogo
- **GIVEN** o catálogo autenticado devolve mais de 10 ativos para o filtro atual
- **WHEN** o usuário abre o Buscador no desktop
- **THEN** a primeira página mostra 10 itens e o pager permite avançar
- **AND** os múltiplos exibidos vêm do catálogo/perfil, não de uma lista sintética local

#### Scenario: Comparador começa vazio
- **GIVEN** o usuário ainda não escolheu ativos para comparar
- **WHEN** ele abre o Comparador
- **THEN** a mesa de comparação está vazia, sem `ITUB4` e `BBAS3` pré-selecionados
- **AND** a UI orienta a adicionar de 1 a 4 ativos

#### Scenario: FIIs do catálogo, não de lista fixa
- **GIVEN** o catálogo contém FIIs além de um conjunto demo
- **WHEN** o usuário abre a aba FIIs
- **THEN** a lista reflete o catálogo paginado
- **AND** filtrar um tipo sem resultado mostra empty state com ação para limpar filtros

### Requirement: Ergonomia Mobile em Explorar (Screener, FIIs, Comparador e Alertas)
The `Explorar Ativos` tabs MUST present compact, scannable layouts on mobile (`< 768px`) with explicit empty states and clear action hierarchy.

#### Scenario: Screener e Radar de FIIs no mobile
- GIVEN the user browses `Buscador (Screener)` or `Fundos Imobiliários` on mobile (`< 768px`)
- WHEN asset rows render
- THEN the `Comparar` / `No Comparador` action MUST sit compactly without doubling row height unnecessarily and MUST clearly distinguish the active (`No Comparador`) state from the inactive (`Comparar`) state
- AND WHEN a filter combination (e.g., FII category `Híbrido`) returns zero items, the screen MUST display an explicit empty state message with an action to clear filters rather than a blank card.

#### Scenario: Comparador Lado a Lado e Alertas de Preço no mobile
- GIVEN the user opens `Comparador` or `Alertas de Preço` on mobile (`< 768px`)
- WHEN comparing assets side by side
- THEN metric names and compared asset values MUST remain readable together without clipping values or trophy badges
- AND on `Alertas de Preço`, form fields MUST use consistent full-width mobile alignment with plain Portuguese labels (e.g., `Preço cair para ou abaixo de` instead of raw `(<=)`).

### Requirement: Simulador FIRE (Independência Financeira)
The `Simulador FIRE` workspace MUST calculate projected wealth trajectory over time given current portfolio balance, monthly contribution, expected real annual return, safe withdrawal rate (SWR, default 4%), and target monthly passive income, comparing Conservative, Base, and Optimistic scenarios, sharing the exact same default/persisted FIRE target with the Overview and Dividends screens.

#### Scenario: Atualização instantânea via sliders
- GIVEN the user adjusts monthly contribution or target passive income
- WHEN the projection recalculates
- THEN the FIRE number (`(monthlyIncome * 12) / (swr / 100)`), estimated years to FIRE, and milestone chart MUST update in real time without network calls.

#### Scenario: Feedback visível e ergonomia no mobile
- GIVEN the user adjusts simulation parameters on mobile (`< 768px`)
- WHEN interacting with scenario tabs and sliders
- THEN the mobile layout MUST keep key summary feedback visible or easily reachable while adjusting parameters, using design-system segmented controls without Material ripple artifacts.

### Requirement: Apuração de Imposto de Renda e DARF
The `Imposto de Renda` workspace MUST aggregate sales by month and asset class (applying the R$ 20.000/month swing-trade exemption for Brazilian stocks, 15% swing-trade / 20% FIIs capital gain rules, and accumulated loss compensation) and produce the annual `Bens e Direitos` summary grouped by asset and average cost. The selected year MUST filter DARF, isenção e Bens e Direitos. The screen MUST expose the calculation premises, paginate long tables and use the available content width. The product MUST present the result as cálculo/simulação com premissas visíveis, not as tax advice.

#### Scenario: Isenção de R$ 20 mil em vendas de Ações BR
- GIVEN total `Ações BR` sales in a month are `<= R$ 20.000,00` with positive realized profit
- WHEN the Domain `ComputeTaxReportUseCase` runs
- THEN DARF due for that month on Brazilian stocks MUST be `R$ 0,00` (`Isento`).

#### Scenario: Trocar o ano recalcula a apuração
- **GIVEN** a carteira tem vendas em 2025 e 2026
- **WHEN** o usuário seleciona 2025
- **THEN** DARF, isenção e Bens e Direitos passam a refletir só 2025
- **AND** o total anual deixa de misturar os dois anos

#### Scenario: Premissas e paginação no IR
- **GIVEN** o ano selecionado tem mais de 10 linhas de DARF ou de Bens e Direitos no desktop
- **WHEN** a tela renderiza
- **THEN** as premissas (isenção de R$ 20 mil, alíquotas e compensação de prejuízo) ficam visíveis
- **AND** a primeira página mostra 10 linhas com pager
- **AND** a UI deixa claro que o número é simulação, não parecer fiscal

### Requirement: Número Mágico a partir do histórico real de proventos
O card `Magic Number` MUST incluir ativos listados com histórico de proventos ou DY disponível. A ajuda MUST explicar o termo como a quantidade de cotas para comprar mais uma por mês. O corte rígido `DY > 2` MUST NOT excluir um pagador que já tenha histórico. Se não houver DY nem histórico, o ativo MUST ficar de fora e a UI MUST mostrar empty state honesto, sem inventar rendimento.

#### Scenario: Pagador com histórico e DY ausente
- **GIVEN** um FII da carteira já recebeu proventos e `dy12m` está nulo
- **WHEN** o Simulador FIRE renderiza o card
- **THEN** o ativo aparece no grid com o cálculo baseado no histórico disponível

#### Scenario: Sem pagadores elegíveis
- **GIVEN** a carteira não tem ativo listado com DY nem histórico de proventos
- **WHEN** o card renderiza
- **THEN** o empty state explica que faltam ativos com proventos, sem cards zerados

### Requirement: Explorar distingue carga de filtro vazio
Enquanto o catálogo de Explorar ainda carrega e a lista está vazia, a tela MUST mostrar skeleton ou o estado de carregamento do design system. A mensagem de filtro sem resultado MUST aparecer só depois da resposta.

#### Scenario: Carga inicial do Buscador
- **GIVEN** o usuário abre Explorar e o catálogo ainda não respondeu
- **WHEN** a lista ainda está vazia
- **THEN** a UI mostra carregamento
- **AND** não mostra `Nenhum ativo atende a esses critérios.`

### Requirement: Filtros do screener e colunas de FII da spec
O Buscador MUST oferecer P/L máximo, P/VP máximo, DY mínimo, ROE mínimo e busca, com o slider editorial do design system. A aba FIIs MUST mostrar tipo, P/VP, vacância, cap rate, último rendimento e liquidez diária quando o catálogo trouxer o campo. Campo ausente MUST aparecer como `—`.

#### Scenario: Filtro de ROE no Buscador
- **GIVEN** o catálogo com ações de ROE diferentes
- **WHEN** o usuário define ROE mínimo
- **THEN** só permanecem os ativos que atendem o corte
- **AND** o controle não é um `Slider` Material genérico

### Requirement: FIRE e IR mascaram valores pessoais e usam a identidade
Com privacidade ativa, sliders e valores em reais do Simulador FIRE MUST mascarar aporte, renda-alvo e patrimônio. A página de Imposto de Renda MUST usar a tipografia da identidade e MUST mascarar custo de Bens e Direitos e DARF. As duas telas MUST oferecer volta para Visão Geral, Ativos ou Proventos.

#### Scenario: FIRE com privacidade
- **GIVEN** privacidade ativa no Simulador FIRE
- **WHEN** os sliders de aporte e renda-alvo renderizam
- **THEN** os valores em reais não aparecem em claro

#### Scenario: IR com custo mascarado
- **GIVEN** privacidade ativa e Bens e Direitos com custo
- **WHEN** a lista renderiza
- **THEN** o custo não aparece em claro
- **AND** a página usa a escala tipográfica da identidade

### Requirement: Revisão explícita da venda real
O IR SHALL identificar efeitos persistentes antes de gravar.

#### Scenario: Cancelamento
- **WHEN** a pessoa abre Registrar venda pelo relatório e cancela
- **THEN** a quantidade começa vazia salvo atalho explícito e nenhuma gravação ocorre

### Requirement: Consistência dos indicadores de mercado
O Buscador SHALL distinguir espera, nulo, zero e negativo desde o contrato.

#### Scenario: Paridade V10
- **WHEN** a mesma amostra congelada alterna entre tabela e cartões
- **THEN** ordem e contagem coincidem, nulo não recebe sinal positivo, zero conhecido permanece numérico e espera não anuncia zero resultados

### Requirement: Escopo dos cenários financeiros
A interface SHALL identificar horizonte, limites e efeitos das ações de FIRE e IR.

#### Scenario: Revisão de cenário
- **WHEN** a pessoa compara projeções ou examina a faixa fiscal
- **THEN** premissas, base e arredondamento são verificáveis sem alterar o cálculo ou registrar uma operação

### Requirement: Projeção FIRE rastreável
A tela SHALL separar o saldo carregado das alterações locais, explicitar as premissas e permitir comparar prazos e saldos em valores reais.

#### Scenario: Dados pendentes
- **WHEN** a primeira leitura demora ou falha sem carteira disponível
- **THEN** a tela mostra o skeleton oficial ou nova tentativa, sem patrimônio fictício

#### Scenario: Simulação local
- **WHEN** a pessoa altera o saldo, aporte, renda, retorno, retirada ou horizonte
- **THEN** os indicadores, pontos anuais, tabela e composição refletem a mesma projeção, sem gravar operações
- **AND** a restauração usa a carteira atual e a meta compartilhada

#### Scenario: Base do Número Mágico
- **WHEN** o único dado disponível é o total histórico sem período
- **THEN** a tela sinaliza a lacuna e omite meta e progresso numéricos

#### Scenario: Comparação responsiva
- **WHEN** o horizonte varia entre 10, 20, 30 e 40 anos
- **THEN** os cenários usam a data corrente e indicam meta já atingida, mês do primeiro alcance ou ausência de alcance no intervalo
- **AND** progresso e composição permanecem legíveis nos dois temas em mobile e desktop

### Requirement: Imposto de Renda verificável
O módulo SHALL distinguir ano-calendário e exercício, simulação e obrigação fiscal, origem do custo e limites de cobertura.

#### Scenario: Alteração do período
- **WHEN** o usuário escolhe outro ano
- **THEN** as duas abas e o CSV refletem o ano selecionado, a paginação reinicia e o limite volta ao último mês disponível
- **AND** selecionar um mês altera apenas a referência do limite de vendas

#### Scenario: Apuração incompleta
- **WHEN** falta custo utilizável, há potencial day trade ou a classe não está coberta
- **THEN** a competência da classe recebe Revisar, fica fora da soma e tem campos fiscais sem valor no CSV
- **AND** a interface identifica o total parcial e a memória permite examinar o motivo

#### Scenario: Memória mensal
- **WHEN** a pessoa expande uma competência elegível
- **THEN** são exibidos lançamentos, despesas, origem do custo, base, alíquota e resultado
- **AND** resultado zero sem perda utilizada não é descrito como compensação

#### Scenario: Posição e exportação
- **WHEN** a aba anual lista bens
- **THEN** distingue compras reconstruídas de posição atual e identifica câmbio inferido
- **AND** cada CSV inclui todas as páginas da aba ativa e o ano no arquivo

#### Scenario: Proteção e disponibilidade
- **WHEN** a privacidade está ativa
- **THEN** a interface oculta valores, desabilita copiar e exportar e omite os detalhes monetários
- **WHEN** a primeira leitura demora ou falha sem dados
- **THEN** a tela exibe skeleton oficial ou nova tentativa e preserva o relatório disponível durante atualizações

#### Scenario: Renda fixa e CDB na revisão da carteira
- **WHEN** o relatório processa renda fixa e Tesouro
- **THEN** essas classes ficam fora da apuração mensal de DARF e do CSV mensal
- **AND** o texto anual de renda fixa não exibe quantidade ou preço unitário e a coluna de quantidade fica vazia no CSV

#### Scenario: Limite mensal de vendas
- **WHEN** o resumo apresenta vendas iguais a zero, um centavo, limite exato ou excesso
- **THEN** preservar a proporção entre zero e um sem preenchimento mínimo, identificar o limite exato e impedir margem negativa
- **AND** solicitar conferência se o arredondamento ocultar diferença em relação a zero ou ao limite, preservando a base de cálculo

### Requirement: Relatório fiscal sem conclusão indevida
A tela, a cópia e a exportação do relatório fiscal SHALL distinguir produto sem regra, dado incompleto e zero confirmado, preservando as salvaguardas de renda fixa.

#### Scenario: CSV de uma carteira só com renda fixa e Tesouro
- **WHEN** uma carteira contém apenas produtos de renda fixa e Tesouro dos casos de homologação
- **THEN** o CSV mantém a separação do fluxo de renda variável

#### Scenario: Um CDB com unidades internas aparece em Bens e Direitos
- **WHEN** um CDB com unidades internas aparece em Bens e Direitos
- **THEN** a descrição e a cópia não apresentam unidades ou preço médio e a quantidade anual exportada fica vazia, preservando o lançamento

#### Scenario: Ausência de regra aprovada
- **WHEN** a API informa que não há regra homologada para a combinação
- **THEN** o relatório sinaliza revisão necessária sem concluir saldo devido, quitação ou isenção

### Requirement: Fundamentos, Comparador e indicadores por classe
O comparador SHALL expor valores comparáveis por período, classe e unidade, impedindo que referências e substitutos recebam pontuação de dados observados.

#### Scenario: Há cinco exercícios ou um ano intermediário ausente
- **WHEN** há cinco exercícios ou um ano intermediário ausente
- **THEN** CAGR de cinco anos permanece indisponível e a justificativa acompanha o campo

#### Scenario: ROIC não foi apurado mas existe ROE ou um múltiplo está ausente
- **WHEN** ROIC não foi apurado mas existe ROE ou um múltiplo está ausente
- **THEN** o indicador não é fabricado, não recebe pontos e a interface mantém zero observado distinto de ausência

#### Scenario: Unidade e classe
- **WHEN** o contrato fornece volume em unidades e não fornece liquidez financeira média
- **THEN** a interface não rotula o volume como média em reais nem utiliza esse campo para pontuação incompatível

### Requirement: FIRE, renda histórica e hipóteses de projeção
A projeção SHALL separar hipóteses locais, metas persistidas, renda observada e extrapolada sem gravar parâmetros por mera simulação.

#### Scenario: Uma compra ocorreu no fim da janela de doze meses
- **WHEN** uma compra ocorreu no fim da janela de doze meses
- **THEN** renda recebida reflete o direito histórico e qualquer extrapolação com posição atual é identificada

#### Scenario: A pessoa muda premissas locais ou não há taxa verificável
- **WHEN** a pessoa muda premissas locais ou não há taxa verificável
- **THEN** a meta da carteira não é alterada e o resultado mostra a hipótese ou indisponibilidade correspondente

#### Scenario: Cenário sem alcance
- **WHEN** a renda desejada não é alcançada no horizonte da simulação
- **THEN** o resumo e a tabela informam a limitação do período e não projetam uma data artificial

### Requirement: Independência financeira começa pela resposta
Independência financeira MUST abrir com a frase da chegada à meta e, em seguida, o patrimônio alvo e a renda passiva estimada, antes do gráfico e das premissas. O patrimônio alvo MUST NOT ser apresentado como o patrimônio atual da pessoa. As premissas MUST permanecer visíveis junto da projeção.

#### Scenario: Meta alcançável no horizonte
- **WHEN** a projeção alcança a meta dentro do horizonte
- **THEN** a frase informa o ano da chegada
- **AND** os indicadores iniciais mostram o patrimônio alvo com o percentual alcançado

#### Scenario: Meta fora do horizonte
- **WHEN** a projeção não alcança a meta no prazo escolhido
- **THEN** a frase informa que a chegada fica depois do último ano projetado

### Requirement: Ações nomeadas em Explorar
Cada ativo em Explorar MUST ter uma ação com texto e reunir as demais em um menu com nomes. Os indicadores do cabeçalho MUST abrir a ajuda.

#### Scenario: Ações no celular
- **WHEN** a pessoa abre o menu de um ativo no celular
- **THEN** encontra `Ver gráfico`, `Criar alerta` e `Registrar compra`

### Requirement: Imposto organizado por ano e etapa
O Imposto de Renda MUST destacar o ano dos fatos e informar o ano da declaração como apoio. O aviso de cálculo auxiliar MUST ficar junto do valor estimado. Cada etapa MUST ter uma ação principal.

#### Scenario: Ano de 2026
- **WHEN** a pessoa consulta 2026
- **THEN** o título mostra `Imposto de 2026` e o apoio informa a declaração em 2027
- **AND** o valor estimado traz o aviso de que não substitui a apuração oficial

### Requirement: Comparador com formato e ajuda do sistema
O Comparador de Explorar MUST formatar todo número por `CntFormat` e MUST oferecer a ajuda de termo na primeira ocorrência de cada sigla de mercado. Métrica ausente MUST aparecer como travessão.

#### Scenario: Métrica ausente
- **WHEN** um dos ativos comparados não tem uma métrica
- **THEN** a célula mostra o travessão, e não "N/D" nem zero

#### Scenario: Sigla com ajuda
- **WHEN** o Comparador mostra "P/L" pela primeira vez na tela
- **THEN** o rótulo abre a ajuda do termo

### Requirement: Comparador com os indicadores das listas
P/L, P/VP, DY, valor de mercado, último provento e liquidez do Comparador MUST ter a mesma origem das listas de Explorar, o buscador da API, nas classes que ele atende. O perfil do ativo MUST completar só o que o buscador não informou. A linha que uma lista já trouxe MUST NOT ser pedida de novo, salvo em "Atualizar indicadores".

#### Scenario: Fundo escolhido na lista
- **GIVEN** um fundo imobiliário com P/VP e DY em Fundos imobiliários
- **WHEN** ele entra no Comparador
- **THEN** o P/VP e o DY são os da lista
- **AND** não há novo pedido ao buscador

#### Scenario: Buscador fora do ar
- **WHEN** o buscador não responde
- **THEN** o Comparador mostra o que o perfil informa, e o restante como travessão

### Requirement: Explorar, Independência e Imposto na largura toda
As três telas MUST usar as margens do andaime de página e refluir pela largura da área, com a largura mínima declarada por item. Filtros, cartões de resultado e modalidades MUST ganhar colunas em áreas largas, em vez de esticar.

#### Scenario: Independência em 2560
- **WHEN** a Independência financeira é exibida numa janela de 2560 px
- **THEN** a margem lateral é de 32 px
- **AND** a resposta continua sendo o primeiro elemento da tela

#### Scenario: Filtros de Explorar em 2560
- **WHEN** Explorar é exibido numa janela de 2560 px
- **THEN** os filtros ocupam mais colunas que em 1440 px, sem que um campo passe da largura máxima do item

### Requirement: Independência com a renda junto do resultado
Na Independência financeira, "Renda da carteira" MUST vir depois de "Resultado" e antes de "Composição do saldo", em toda largura. Quando cabem duas colunas de 720 px, "Resultado" e "Renda da carteira" MUST ficar empilhados à esquerda, com a composição à direita. Os cartões do Magic Number MUST usar o menor número de colunas que mantém a mesma quantidade de linhas, com no máximo quatro.

#### Scenario: Ordem em 1440
- **WHEN** a Independência financeira é exibida numa janela de 1440 px
- **THEN** a ordem é "Resultado", "Renda da carteira" e "Composição do saldo", um embaixo do outro

#### Scenario: Composição ao lado em 2560
- **WHEN** a Independência financeira é exibida numa janela de 2560 px
- **THEN** a composição começa na mesma altura de "Resultado"
- **AND** "Renda da carteira" fica embaixo de "Resultado", na mesma coluna

#### Scenario: Cinco cartões do Magic Number
- **GIVEN** cinco ativos com proventos
- **WHEN** a Independência financeira é exibida numa janela de 2560 px
- **THEN** os cartões ficam em 3 + 2, e não em 4 + 1

### Requirement: Falha da Independência no meio da tela
Quando a leitura da carteira falha e não há nada para mostrar, a Independência financeira MUST mostrar só a falha, no meio da área da página, com título grande e "Tentar de novo".

#### Scenario: Falha sem carteira
- **WHEN** a leitura da carteira falha antes da primeira carga
- **THEN** a mensagem fica no meio da área da página, como na Visão geral

#### Scenario: Falha com a carteira de antes
- **WHEN** a leitura falha e há uma carteira já lida
- **THEN** a tela continua com os dados, e o aviso fica no topo

### Requirement: Conta do Imposto ao lado do gráfico
No cálculo do mês, quando o gráfico de uma só modalidade divide a linha com os itens da composição, os itens MUST ficar em uma coluna, e o da modalidade do gráfico MUST vir aberto. O que a pessoa abriu ou fechou MUST valer mais que esse padrão e MUST continuar ao mudar a largura da janela. Sem espaço para duas colunas de 720 px, os itens MUST continuar fechados.

#### Scenario: Uma modalidade em 2560
- **GIVEN** um mês em que só as operações comuns têm gráfico
- **WHEN** o Imposto de Renda é exibido numa janela de 2560 px
- **THEN** "Operações comuns" aparece aberto ao lado do gráfico, com a conta linha a linha

#### Scenario: Item fechado pela pessoa
- **GIVEN** a pessoa fechou "Operações comuns" em 2560 px
- **WHEN** a janela diminui para 1440 px e volta a 2560 px
- **THEN** o item continua fechado

#### Scenario: Conta com valores ocultos
- **WHEN** os valores estão ocultos e a conta está aberta
- **THEN** cada valor em dinheiro aparece como máscara

### Requirement: Registros do Imposto em duas colunas
Os registros do Imposto de Renda MUST ficar em duas colunas quando cabem duas de 720 px, na ordem da esquerda para a direita. A página MUST continuar com dez registros. Um registro sozinho na linha MUST ficar na largura de uma coluna.

#### Scenario: Registros em 2560
- **WHEN** os registros são exibidos numa janela de 2560 px
- **THEN** há dois por linha, e a distância entre o nome e o valor é de menos de 1.000 px

#### Scenario: Registros em 1440
- **WHEN** os registros são exibidos numa janela de 1440 px
- **THEN** há um por linha

### Requirement: Nome perto do valor na lista do Explorar
Nas abas de busca e de fundos imobiliários do Explorar, quando a lista é uma tabela, todas as colunas de dados MUST crescer com a área, na mesma proporção. A sobra de largura MUST NOT ficar só na coluna do nome.

#### Scenario: Lista em 2560
- **WHEN** a lista de ativos é exibida numa janela de 2560 px
- **THEN** a coluna do nome e as de número são mais largas que em 1440 px, com a mesma proporção entre elas

### Requirement: Falha do Imposto preserva a escolha do ano
Na tela de Imposto de Renda, a falha de uma consulta MUST manter visível o seletor do ano, e a mensagem MUST ficar no alto, logo abaixo dele. O relatório anterior MUST continuar na tela enquanto uma consulta do mesmo ano está em andamento.

#### Scenario: Falha ao trocar de ano
- **WHEN** a pessoa troca o ano e a consulta falha
- **THEN** a falha aparece com "Tentar de novo"
- **AND** o seletor do ano continua visível e utilizável

#### Scenario: Atualização do mesmo ano
- **WHEN** uma nova consulta do ano aberto começa
- **THEN** o relatório anterior continua visível, com o sinal de atualização

### Requirement: Painéis do Imposto com rodapé e erro no campo
Os painéis de edição do Imposto de Renda MUST ter as ações no rodapé do painel, com a principal à direita. O erro de um campo MUST aparecer abaixo do próprio campo, e o envio com erro MUST levar o foco ao primeiro campo inválido.

#### Scenario: Envio com campo inválido
- **WHEN** a pessoa confirma o painel com um campo inválido
- **THEN** o erro aparece abaixo desse campo, dizendo como corrigir
- **AND** o foco vai para o campo

#### Scenario: Ações do painel
- **WHEN** um painel de edição é aberto
- **THEN** cancelar e confirmar ficam no rodapé, visíveis sem rolar

### Requirement: Frase de abertura de Explorar
Buscar ativos MUST abrir com a contagem de ativos encontrados e a ordenação em uso. Fundos imobiliários MUST abrir com a contagem de fundos e a ordenação e, com filtro e o total conhecido, MUST dizer de quantos. Alertas de preço MUST abrir com a contagem de todos os alertas e a dos disparados. Com a lista vazia, vale o estado vazio que a aba já tem.

#### Scenario: Busca com resultado
- **GIVEN** 9 ativos encontrados, ordenados por DY
- **WHEN** Buscar ativos é exibida
- **THEN** a frase informa 9 ativos e a ordenação por DY

#### Scenario: Filtro sem resultado
- **WHEN** nenhum ativo passa no filtro
- **THEN** a frase informa que não há ativo neste filtro

#### Scenario: Fundos com filtro
- **GIVEN** 40 fundos, 3 deles no filtro, ordenados por DY
- **WHEN** Fundos imobiliários é exibida
- **THEN** a frase informa 3 de 40 fundos e a ordenação por DY

#### Scenario: Alertas
- **GIVEN** 5 alertas, 1 deles disparado
- **WHEN** Alertas de preço é exibida
- **THEN** a frase informa 5 alertas e 1 disparado

### Requirement: Frase de abertura do Comparador
O Comparador MUST abrir com o ativo de maior Dividend Yield entre os que têm o dado, e MUST dizer quantos são quando falta o de algum. Com menos de dois, MUST NOT haver frase.

#### Scenario: Todos com DY
- **GIVEN** quatro ativos comparados, todos com DY
- **WHEN** o Comparador é exibido
- **THEN** a frase informa o maior DY entre os 4 comparados

#### Scenario: Comparador com ativo sem DY
- **GIVEN** quatro ativos comparados, três deles com DY
- **WHEN** o Comparador é exibido
- **THEN** a frase informa o maior DY entre os 3 com DY

#### Scenario: Comparador vazio
- **WHEN** não há ativo na comparação
- **THEN** aparece o estado vazio atual, sem frase

### Requirement: Frase de abertura da Independência
Independência financeira MUST abrir com a frase que informa o ano de chegada à meta, no lugar de "Prazo estimado", que MUST NOT aparecer na página. Com valores ocultos, a frase MUST NOT aparecer. A página MUST oferecer um caminho para a aba Renda da Travessia quando houver próximo degrau.

#### Scenario: Meta dentro do prazo
- **GIVEN** uma simulação que chega à meta em 2040
- **WHEN** a página é exibida
- **THEN** a frase informa a chegada em 2040

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** a página é exibida
- **THEN** não há frase de abertura
- **AND** nenhum texto informa o ano

### Requirement: Frase de abertura do Imposto de Renda
Imposto de Renda MUST abrir com uma frase que conta, no ano escolhido, os meses com DARF a pagar e os meses a conferir, sem valor em reais. Havendo mês com DARF a pagar, a página MUST oferecer um caminho até ele, a menos que o mês já esteja à vista.

#### Scenario: Ano com pendência
- **GIVEN** 2025 com 1 mês com DARF a pagar e 1 a conferir
- **WHEN** a página é exibida
- **THEN** a frase informa os dois números e o ano

#### Scenario: Ano sem DARF
- **WHEN** nenhum mês do ano tem DARF a pagar
- **THEN** a frase informa que nenhum mês tem DARF a pagar
- **AND** o caminho não aparece

#### Scenario: Mês com DARF já à vista
- **GIVEN** dezembro com DARF a pagar e selecionado
- **WHEN** a página é exibida
- **THEN** o caminho até dezembro não aparece

### Requirement: Imposto de Renda alinhado
No cálculo do mês, os valores de cada modalidade MUST terminar na mesma borda do resumo no cabeçalho dela. No resumo para a declaração, quando cabem duas colunas, o texto, os avisos e as ações MUST ficar em sequência numa coluna, e os números do ano na outra. A marca de conferido de um registro MUST ficar na altura do meio do cabeçalho dele. O aviso e os links da Receita, quando vêm logo depois dos passos, MUST começar na mesma borda dos cards deles. Em outro lugar da página, MUST ocupar o bloco inteiro.

#### Scenario: Conta aberta em tela larga
- **WHEN** a conta de uma modalidade está aberta numa janela de 2560 px
- **THEN** os valores e o resumo do cabeçalho terminam na mesma borda

#### Scenario: Resumo em duas colunas
- **WHEN** o resumo para a declaração é exibido numa janela de 2560 px
- **THEN** o aviso vem logo depois do texto, sem espaço vazio entre os dois

#### Scenario: Aviso do fim da página
- **WHEN** o aviso do fim da página é exibido numa janela de 2560 px
- **THEN** ele começa e termina nas bordas do card acima e o texto ocupa uma linha

#### Scenario: Resumo no celular
- **WHEN** o resumo para a declaração é exibido numa janela de 390 px
- **THEN** os números do ano vêm logo depois do texto e antes do aviso
