## ADDED Requirements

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
