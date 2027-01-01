## ADDED Requirements

### Requirement: Aceite de Flutter independente de autoria
Cada PR para main e cada execução completa chamada pelo deploy MUST exigir OpenSpec estrito, verificadores de arquitetura, contratos, design, análise estática, testes, Chrome e builds Web e do módulo Android. O check obrigatório continua sendo `CI (Flutter Analyze & Test)`.

#### Scenario: Entrega humana ou gerada
- **GIVEN** uma alteração feita por qualquer pessoa ou assistente
- **WHEN** uma regra obrigatória falha ou um grupo exigido é ignorado
- **THEN** o resultado final não autoriza o merge nem a publicação

#### Scenario: Revisão de risco
- **GIVEN** uma alteração em dados privados, desenho ou ciclo de sessão
- **WHEN** a revisão é preparada
- **THEN** o PR identifica o requisito, a ameaça, o teste negativo, o custo e a reversão
- **AND** registra o que não foi executado e o motivo, sem dados pessoais

### Requirement: Paralelismo com evidência completa
A CI MUST distribuir os arquivos de unidade e widgets uma vez por arquivo, iniciar primeiro os mais demorados e manter testes de imagem, integração e navegador em grupos próprios.

#### Scenario: Novo caso ou relatório ausente
- **GIVEN** um novo arquivo de teste sem peso conhecido
- **WHEN** a fila é montada
- **THEN** o caso entra em um grupo por padrão
- **AND** a ausência do relatório desse grupo bloqueia o aceite

#### Scenario: Cache do Android
- **GIVEN** um PR sem cache ou uma mudança do build Gradle integrada à main
- **WHEN** o workflow Android é executado
- **THEN** a verificação do módulo funciona mesmo com cache frio
- **AND** o preparo do cache da main não assina nem publica APK

#### Scenario: Comparação antes e depois
- **GIVEN** execuções de PR com o mesmo conjunto de controles
- **WHEN** há amostras suficientes após a mudança
- **THEN** são registrados n, mediana, p90, fila e minutos de execução, separando cancelamentos e falhas de sucessos
- **AND** o ganho de tempo não autoriza excluir provas ou relaxar limites

### Requirement: Fechamento rastreável das pendências
O responsável de cada área MUST associar cada pendência do inventário ao requisito e à evidência de aceite, mantendo decisões de produto e ensaios externos em aberto até resolução explícita.

#### Scenario: Uma pendência depende de outra entrega
- **GIVEN** uma tarefa com dependência de contrato da API ou ensaio em aparelho
- **WHEN** passam todos os testes sintéticos
- **THEN** a tarefa continua aberta até obter a evidência externa ou decisão registrada
- **AND** o encerramento registra revisão, ambiente, resultado e como reverter
