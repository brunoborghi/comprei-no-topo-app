# Spec Delta: portfolio-api-and-persistence

## ADDED Requirements

### Requirement: Diagnóstico administrativo de proventos por fonte
A API `.NET 10` MUST expor, só para `admin`, a consulta de um ticker listado brasileiro com o resultado ao vivo de B3, Yahoo, Brapi e CVM quando aplicável, o overlay de dump e o documento atual do cache compartilhado. A consulta MUST NOT gravar o cache. Cada fonte MUST informar status, tempo, quantidade de eventos, cobertura de `paymentDate` e último `exDate`.

#### Scenario: Admin consulta PETR4 com B3 indisponível
- **GIVEN** um administrador autenticado e a B3 sem resposta útil para `PETR4`
- **WHEN** ele consulta o diagnóstico de `PETR4` em `/admin`
- **THEN** a tela mostra a falha da B3 com o tempo decorrido, a série Yahoo sem `paymentDate` quando for o caso, e o cache gravado, sem alterar o documento compartilhado

#### Scenario: Investidor comum não acessa o diagnóstico
- **GIVEN** um investidor autenticado com `isAdmin: false`
- **WHEN** ele chama a rota administrativa de diagnóstico de proventos
- **THEN** a API responde `403 Forbidden` e nenhum fetch de fonte nem leitura privilegiada do cache é executado

### Requirement: Prévia e confirmação da fonte vencedora no cache
O admin MUST escolher a fonte vencedora somente entre fontes com eventos. A API MUST devolver a prévia do cache proposto sem gravar. A gravação MUST ocorrer só após confirmação explícita e MUST substituir apenas o caixa da janela que começa no primeiro `exDate` da fonte menos 3 dias e segue até a data atual. Histórico anterior, splits e bonificações MUST permanecer.

#### Scenario: Prévia de fonte curta até o presente
- **GIVEN** o cache de `TRXF11` com proventos até dezembro e a CVM cobrindo só até setembro
- **WHEN** o admin seleciona CVM e pede a prévia
- **THEN** a prévia marca outubro a dezembro como saída sem reposição e o cache gravado permanece inalterado

#### Scenario: Confirmação grava a janela e preserva o passado
- **GIVEN** uma prévia válida de `PETR4` com a fonte escolhida começando em abril de 2026
- **WHEN** o admin confirma a gravação
- **THEN** o cache compartilhado troca o caixa a partir dessa janela até hoje, mantém os proventos anteriores a ela e registra o administrador que confirmou

### Requirement: Sync oficial só substitui conciliação quando a B3 traz paymentDate
Depois de uma gravação administrativa, `POST /api/v1/admin/market/sync-official` MUST substituir a janela daquele ticker somente se a B3 devolver proventos com `paymentDate`. Se a B3 falhar, voltar vazia ou sem `paymentDate`, o cache conciliado MUST permanecer e o fallback Yahoo/Brapi MUST NOT regravar essa janela.

#### Scenario: Sync preserva a escolha do admin quando a B3 falha
- **GIVEN** o cache de `PETR4` gravado pelo admin a partir de uma fonte com `paymentDate`
- **WHEN** o sync oficial executa e a B3 não devolve proventos com `paymentDate`
- **THEN** o documento compartilhado de `PETR4` permanece o da conciliação administrativa

#### Scenario: Sync substitui a janela quando a B3 oficial responde
- **GIVEN** o cache de `PETR4` gravado pelo admin
- **WHEN** o sync oficial obtém da B3 proventos com `paymentDate`
- **THEN** a janela até o presente é atualizada com a série oficial, preservando o histórico anterior

### Requirement: Recalcular do admin após confirmar o cache
Depois de gravar o cache, a área administrativa MUST disparar `POST /api/v1/portfolio/reconcile` somente da carteira do administrador autenticado. O reconcile MUST ler a série recém-gravada, sem reutilizar cache em memória anterior daquele ticker.

#### Scenario: Confirmação recalcula só a carteira do admin
- **GIVEN** o admin confirmou a fonte vencedora de um ticker da própria carteira
- **WHEN** a gravação do cache conclui
- **THEN** a API reconcilia apenas a carteira desse admin e as carteiras dos demais investidores permanecem como estavam

## MODIFIED Requirements

### Requirement: Área Administrativa segregada em item próprio de menu (`/admin`)
O aplicativo Flutter MUST segregar a `Central de Dumps (.jsonl.zip)`, o controle de snapshots globais e a conciliação de proventos por fonte em uma rota e item de menu dedicado **`Administração`** (`/admin`), visível exclusivamente para usuários com `isAdmin == true`, removendo esses controles da tela pública de Notícias e Macro.

#### Scenario: Navegação para usuário administrador vs investidor padrão
- **GIVEN** um usuário autenticado no aplicativo
- **WHEN** `authState.isAdmin == true`
- **THEN** o menu lateral (desktop) e o menu "Mais" (mobile) exibem o item `Administração` apontando para `/admin` com a `Central de Dumps` e a conciliação de proventos por fonte, enquanto a tela `Notícias e Focus BCB` não exibe abas administrativas; quando `authState.isAdmin == false`, o item `Administração` não aparece no menu e `/admin` exibe aviso de acesso restrito
