## ADDED Requirements

### Requirement: Extrato do plano de previdência
O app MUST enviar o PDF original a `POST /api/v1/portfolio/statements/preview` antes de gravar e MUST gravar com `POST /api/v1/portfolio/statements/import`, `Idempotency-Key` e a revisão da prévia em `X-Expected-Revision`. O app MUST NOT gravar quando `writable` for falso, e MUST NOT guardar o PDF nem o seu conteúdo no aparelho.

#### Scenario: Prévia conciliada e gravada
- **GIVEN** um extrato sintético com todos os meses `ok`, `writable` verdadeiro e o livro na revisão 7
- **WHEN** a pessoa confirma a gravação
- **THEN** o app envia o mesmo PDF com uma chave nova e `X-Expected-Revision: 7`
- **AND** recarrega a carteira depois do recibo

#### Scenario: Prévia com aviso
- **GIVEN** uma prévia com `writable` falso e o aviso `quote_mismatch` em `2026-03`
- **WHEN** a prévia é exibida
- **THEN** a gravação fica indisponível
- **AND** o aviso aparece no mês de março de 2026

#### Scenario: Código de aviso desconhecido
- **GIVEN** uma prévia com um código que o app não conhece
- **WHEN** a prévia é lida
- **THEN** o app mostra o `detail` recebido
- **AND** a leitura não falha

#### Scenario: Nada foi conciliado
- **GIVEN** uma prévia com `unrecognized_layout`, sem meses, com `units` e `balanceBrl` iguais a 0
- **WHEN** a prévia é exibida
- **THEN** saldo e cotas aparecem como indisponíveis, não como zero

#### Scenario: Extrato sem novidade
- **GIVEN** um extrato cujos meses já estão no livro
- **WHEN** a gravação devolve `ok` verdadeiro, `imported` 0, `quotes` 0 e nenhum recibo
- **THEN** o app informa que não há mês novo e não trata a falta do recibo como erro

#### Scenario: Resposta perdida
- **GIVEN** uma gravação enviada cuja resposta não chegou
- **WHEN** o app repete com a mesma chave e o mesmo arquivo e recebe só `receipt`
- **THEN** a gravação é tratada como confirmada e a carteira é recarregada

#### Scenario: Livro mudou depois da prévia
- **GIVEN** uma prévia feita na revisão 7 e o livro já na revisão 8
- **WHEN** a gravação devolve `409` com `code: portfolio_conflict`
- **THEN** o app pede uma nova prévia e não repete a gravação sozinho

#### Scenario: Importações pausadas
- **GIVEN** a API com importações pausadas
- **WHEN** a gravação devolve `503`
- **THEN** o app informa que a gravação está pausada e mantém a prévia aberta

### Requirement: Migração e reversão do plano
O app MUST oferecer `mode=migrate` só quando a prévia trouxer `legacy_rows`, e MUST pedir confirmação com a quantidade de lançamentos que saem, `removedBrl` e `contributedBrl`. O app MUST oferecer a reversão só quando conhecer o identificador da migração do titular atual.

#### Scenario: Plano lançado em reais
- **GIVEN** uma prévia com `legacy_rows`
- **WHEN** a pessoa escolhe migrar
- **THEN** o app faz nova prévia com `mode=migrate` e mostra o que sai e o que entra antes de gravar

#### Scenario: Somas divergentes no ano
- **GIVEN** uma prévia de migração com `migration_mismatch` e `month` igual a `2025`
- **WHEN** ela é exibida
- **THEN** a migração fica indisponível e o aviso aparece no ano de 2025

#### Scenario: Reversão
- **GIVEN** uma migração confirmada cujo identificador o app conhece
- **WHEN** a pessoa confirma a reversão
- **THEN** o app avisa antes que os meses gravados depois da migração também saem
- **AND** envia a reversão com chave nova e a revisão atual

#### Scenario: Migração inexistente
- **GIVEN** um identificador que a API não encontra para o titular
- **WHEN** a reversão devolve `404`
- **THEN** o app informa que não há migração a desfazer e nada muda no livro

#### Scenario: Cópia antes de migrar
- **GIVEN** uma prévia de migração sem avisos
- **WHEN** ela é exibida
- **THEN** o app oferece exportar a carteira
- **AND** a confirmação avisa quando a cópia não foi feita, sem impedir a migração

#### Scenario: Reversão sem resposta
- **GIVEN** uma reversão enviada cuja resposta não chegou
- **WHEN** a pessoa repete
- **THEN** o app usa a mesma chave
- **AND** o identificador da migração só é esquecido depois da confirmação

#### Scenario: Troca de conta com o extrato aberto
- **GIVEN** uma prévia aberta na conta A
- **WHEN** a conta B entra
- **THEN** o arquivo, a prévia e as migrações de A somem da tela e da memória

### Requirement: Contagens do reset toleram coleções novas
O app MUST ler `deletedCounts`, `counts` e `progress` como mapas abertos e MUST aceitar a presença ou a ausência de `planQuotes` e `planMigrations`.

#### Scenario: Carteira com cotas zerada
- **GIVEN** um reset que devolve `planQuotes` 24 e `planMigrations` 1 em `deletedCounts`
- **WHEN** a resposta é lida
- **THEN** as duas contagens são preservadas e o reset é confirmado

#### Scenario: Cópia anterior às cotas
- **GIVEN** um `ResetStatus` sem `planQuotes` nem `planMigrations`
- **WHEN** a resposta é lida
- **THEN** a leitura não falha

### Requirement: Acesso revogado e serviço indisponível na gravação
O app MUST encerrar a sessão com `403` e `code: ACCESS_REVOKED`. Com `503`, o app MUST manter a sessão, MUST NOT repetir a gravação sozinho e MUST NOT mostrar o texto ou o código do servidor. A nova tentativa do mesmo pedido MUST usar a mesma `Idempotency-Key`.

#### Scenario: Conta revogada na gravação do extrato
- **GIVEN** uma prévia aberta e a conta revogada depois dela
- **WHEN** a gravação devolve `403` com `ACCESS_REVOKED`
- **THEN** a sessão termina e a tela informa que o acesso foi encerrado

#### Scenario: Consulta da conta indisponível
- **GIVEN** uma gravação ou reversão de extrato
- **WHEN** a API devolve `503` com `IDENTITY_UNAVAILABLE`
- **THEN** a sessão continua e o app informa que o serviço está indisponível
- **AND** a nova tentativa usa a mesma chave

#### Scenario: Livro em disputa
- **GIVEN** uma gravação em que as tentativas da API se esgotam
- **WHEN** a API devolve `503` só com `error`
- **THEN** o app não dá a gravação como recusada nem como confirmada
- **AND** o pedido foi enviado uma única vez
