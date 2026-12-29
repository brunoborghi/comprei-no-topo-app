## ADDED Requirements

### Requirement: Continuidade entre lista e ativo
A consulta SHALL preservar a origem e identificar cobertura parcial.

#### Scenario: Detalhe e retorno
- **WHEN** a pessoa filtra Meus Ativos ou Explorar, consulta um detalhe e volta
- **THEN** classe, filtros e posição são restaurados. Métricas disponíveis têm prioridade e ausências são explícitas

#### Scenario: Filtro sem correspondência
- **WHEN** existe custódia e nenhuma posição corresponde à pesquisa
- **THEN** permitir remover a consulta ou todos os critérios sem sugerir uma nova operação
- **AND** manter o modo de exibição selecionado e impedir que totais globais sejam apresentados como valores do subconjunto

#### Scenario: Operação contextual e privacidade
- **WHEN** a pessoa escolhe lançar pela linha de um ativo
- **THEN** abrir o formulário com ticker e classe da posição, sem confirmar ou salvar ao abrir
- **AND** ao ocultar valores na lista, mascarar saldo, peso, variação e rentabilidade

### Requirement: Consulta de mercado e detalhe por perfil
A experiência de Explorar SHALL manter o contexto de pesquisa, distinguir indisponibilidade de zero e usar o skeleton oficial durante a primeira carga de cada região.

#### Scenario: Catálogos independentes
- **WHEN** a pessoa alterna entre Buscador, FIIs, Comparador e Alertas durante uma consulta
- **THEN** cada área deve preservar seus critérios e mostrar o carregamento apenas enquanto aguarda os dados necessários
- **AND** oferecer nova tentativa em caso de falha e indicar a cobertura parcial do radar

#### Scenario: Comparação com lacunas
- **WHEN** os ativos selecionados têm indicadores incompletos
- **THEN** priorizar os indicadores disponíveis, identificar ausências e exigir ao menos dois valores válidos para destacar um vencedor
- **AND** impedir gráficos ou pontuações baseados em zeros substitutos

#### Scenario: Detalhamento e alerta contextual
- **WHEN** a pessoa abre o Raio-X de um ativo fora da carteira
- **THEN** apresentar dados apropriados à classe e à moeda e permitir o retorno à pesquisa
- **AND** ao iniciar um alerta, preencher o ticker, limpar o alvo anterior e só confirmar após sucesso do serviço

#### Scenario: Paginação anterior ao filtro de classe
- **WHEN** o fornecedor pagina fundos antes da classificação em FIIs
- **THEN** percorrer as páginas indicadas pelo total bruto, inclusive depois de uma página filtrada vazia, respeitando o limite da API
- **AND** contar tickers únicos e informar o limite se atingido

#### Scenario: Indicadores por fonte
- **WHEN** houver uma seleção de ações brasileiras
- **THEN** complementar os perfis com demonstrações identificadas, descartar séries de referência e excluir o ROIC estimado do dump
- **AND** permitir consultar indicadores ausentes e tentar novamente sem dar vitórias a campos informativos
