# Console e painel

Duas partes feitas no navegador, pelo titular ou por uma sessão com o navegador aberto na conta dele: a preparação (onda 0) e o painel (onda 10). Os nomes dos menus são os do console em português em janeiro de 2027; se algum tiver mudado, vale a função descrita.

## Parte A. Preparação (onda 0)

1. **Ligar o Analytics no Firebase.** Console do Firebase → projeto `manifest-camera-vlhpf` → Configurações do projeto → Integrações → Google Analytics → Ativar. Criar conta nova "Comprei no Topo" e propriedade "Comprei no Topo", fuso de Brasília, moeda BRL. O Firebase cria um fluxo para cada app (Web, Android, iOS).
2. **Regenerar a configuração.** `flutterfire configure` no repositório: `lib/firebase_options.dart` passa a ter `measurementId` no Web; `google-services.json` e `GoogleService-Info.plist` são atualizados. Conferir que nada mais mudou no diff.
3. **Retenção.** GA4 → Administrador → Coleta e modificação de dados → Retenção de dados → 14 meses, para eventos e para dados do usuário.
4. **Sem publicidade.** Administrador → Coleta de dados → Google Signals: desligado. Personalização de anúncios: desligada em todas as regiões.
5. **Fluxo Web sem medição aprimorada.** Administrador → Fluxos de dados → Web → Medição aprimorada: desligar tudo (visualizações por mudança de histórico, rolagem, cliques de saída, busca no site, formulários, vídeo, downloads). O app envia as telas por conta própria.
6. **Identidade.** Administrador → Identidade dos relatórios → "Combinada" se disponível sem Signals; senão "Observada". O `user_id` vem do app.
7. **BigQuery.** O projeto está no plano Blaze, então não há sandbox (D10). Ativar a API do BigQuery no projeto. Administrador → Vinculações de produtos → BigQuery → vincular ao próprio projeto, local Estados Unidos, exportação diária de eventos e de dados do usuário. Identificadores de publicidade e exportação contínua (streaming): desligados.
8. **Acesso.** Conferir que só a conta do titular tem papel na propriedade.
9. **Fluxo do servidor.** Administrador → Fluxos de dados → Adicionar fluxo → Web, nome "Servidor", URL da API, medição aprimorada toda desligada. Nesse fluxo: Chaves secretas da API do Measurement Protocol → Criar. Guardar o `measurement_id` (não é segredo) e a chave (é segredo: vai para o Secret Manager, tarefa 2.1 da API, e não entra em nenhum arquivo).
10. **Crashlytics.** Console do Firebase → Crashlytics → ativar para os apps Android e iOS. O painel só mostra dados depois do primeiro erro recebido de um build com o SDK (onda 7).

Saída da onda 0: o ID da propriedade e os `measurementId` (app Web e fluxo Servidor) anotados em `docs/medicao.md` (não são segredo).

## Parte B. Depois do primeiro deploy com medição (onda 10)

11. **Conferir no DebugView** um passeio completo em cada plataforma: entrada, cada tela, um registro, uma importação, uma exportação, uma análise de IA. Conferir que o `page_view` inicial da Web não traz query e que nenhum evento traz valor, quantidade ou texto digitado.
12. **Registrar as definições personalizadas.** Administrador → Definições personalizadas. `node tool/analytics/check.cjs --console` imprime a lista: as 36 dimensões de evento, as 2 métricas (`duration_ms` em milissegundos, `query_length` padrão) e as 16 dimensões de usuário. Depois de registrar, atualizar `tool/analytics/registered.json`. Dimensão só passa a ter dado a partir do registro; por isso este passo vem logo após o primeiro deploy.
13. **Marcar os eventos-chave:** `login`, `transaction_saved`, `import_completed`, `export_completed`, `ai_completed`, `month_closed`.

## Parte C. O painel

### C1. Coleção de relatórios "Produto"

Relatórios → Biblioteca → Criar coleção "Produto", publicada no menu lateral, com cinco tópicos. Cada relatório é um "relatório detalhado" criado na Biblioteca.

| Tópico | Relatório | Dimensão | Métricas | Filtro |
|---|---|---|---|---|
| Uso | Telas | Nome da tela | Usuários ativos, visualizações, tempo médio de engajamento | – |
| Uso | Camadas | `surface` | Usuários, contagem de eventos | `surface_open` |
| Uso | Controles | Nome do evento, `value` | Usuários, contagem | Eventos terminados em `_change` |
| Uso | Plataforma e versão | Plataforma, versão do app, `layout` | Usuários ativos, sessões por usuário | – |
| Ativação | Eventos-chave | Nome do evento | Usuários, eventos-chave | Eventos-chave |
| Ativação | Carteira vazia | `area`, `action` | Usuários | `empty_state_view`, `empty_state_action` |
| Recursos | Adoção | Nome do evento | Usuários, eventos por usuário | Lista de C3 |
| Recursos | Ativos | `ticker`, `asset_class` | Usuários, contagem | `screen_view` de `raio-x`, `market_symbol_viewed`, `ai_completed` |
| Recursos | Preferências | Propriedades do usuário (`lens`, `bench`, `masked`, `voice`, `readings`, `theme`) | Usuários ativos | – |
| Qualidade | Erros mostrados | `area`, `kind`, `failure` | Usuários, contagem | `error_shown` |
| Qualidade | Falhas de ação | Nome do evento, `failure` | Usuários, contagem | Eventos terminados em `_failed` |
| Qualidade | Rede | `endpoint`, `status_code` | Contagem, usuários | `api_failed` |
| Qualidade | Exceções | `type`, versão do app | Contagem, usuários | `app_exception` |
| Qualidade | Tempos | `timing` | Média de `duration_ms`, contagem | `load_timing` |
| Servidor | Avisos | `kind`, `result` | Contagem, usuários | `notice_sent` |
| Servidor | Rotinas | `job`, `result`, `failure` | Contagem, média de `duration_ms` | `server_job_completed`, `server_job_failed` |

Visão geral da coleção (cartões): usuários ativos em 1, 7 e 28 dias; razão DAU/MAU; sessões por usuário; eventos-chave por nome; telas mais vistas; erros mostrados por dia.

### C2. Explorações

| Exploração | Técnica | Montagem |
|---|---|---|
| Funil de ativação | Funil, aberto | `login` → `screen_view` (qualquer tela da carteira) → `surface_open` com `surface` = `composer` ou `import_export` → `transaction_saved` (`op` = `create`) ou `import_completed` → `session_start` em dia posterior. Detalhar por plataforma e por `layout` |
| Retenção semanal | Coorte | Inclusão: primeira sessão. Retorno: qualquer evento. Semanal, 12 semanas. Segunda aba com retorno = qualquer evento-chave. Detalhar por `has_portfolio` |
| Adoção de recursos | Forma livre | Linhas: nome do evento (lista de C3). Colunas: mês. Valores: usuários ativos e eventos por usuário |
| Aviso até a abertura | Funil, aberto | `notice_sent` com `result` = `sent` → `push_opened` → `screen_view` de qualquer tela, no mesmo dia. Por conta, não por aviso (design.md, seção 9.1) |
| Caminhos | Caminho | A partir de `session_start`, por nome de tela. Segunda aba de trás para frente, a partir de `transaction_saved` |
| Qualidade por versão | Forma livre | Linhas: versão do app e plataforma. Valores: usuários, `error_shown`, `app_exception`, `api_failed`, eventos `_failed`. Filtro opcional por `area` |

### C3. Lista de recursos acompanhados

Um recurso conta como usado no período quando a conta tem pelo menos um destes eventos:

| Recurso | Evento |
|---|---|
| Registro manual | `transaction_saved` |
| Importação | `import_completed` |
| Exportação | `export_completed` |
| IA, análise do ativo | `ai_completed` com `feature` = `asset_analysis` |
| IA, resumo do dia | `ai_completed` com `feature` = `market_briefing` |
| IA na importação | `import_completed` com `used_ai` = `true` |
| Mercado ao vivo | `market_symbol_viewed` |
| Comparador | `comparison_changed` |
| Alerta de preço | `price_alert_saved` |
| FIRE | `screen_view` de `fire` |
| IR | `tax_report_loaded` |
| Risco e metas | `class_targets_saved` ou `cerrado_notes_saved` |
| Travessia | `screen_view` de `travessia/*` |
| Fechamento do mês | `month_closed` |
| Busca | `search_select` |
| Avisos no aparelho | `push_enabled` |
| Widget | `widget_added` |
| Bússola | `screen_view` de `bussola/*` (e os eventos que `jornada-de-ia` acrescentar) |

### C4. Consultas no BigQuery

Guardadas em `tool/analytics/sql/`, sempre com filtro de `_TABLE_SUFFIX`, para a consulta ler só os dias pedidos. O conjunto de dados é `analytics_<ID da propriedade>`.

| Arquivo | Responde |
|---|---|
| `retencao_por_conta.sql` | Retorno em D1, D7 e D30 por `user_id`, juntando aparelhos |
| `ativacao.sql` | Dias entre o primeiro `login` e a ativação, por conta; quem entrou e não ativou |
| `matriz_de_recursos.sql` | Conta × recurso de C3, por semana |
| `tempos.sql` | p50, p90 e p95 de `duration_ms` por `timing`, por `feature` de IA e por `format` de importação, por plataforma e versão |
| `taxa_de_falha.sql` | `_failed` ÷ (`_failed` + concluído) por recurso e por versão |
| `telas_sem_uso.sql` | Telas e abas do catálogo sem `screen_view` no período (junta com a lista de `analytics-events.json`) |

Percentis de tempo só existem aqui: os relatórios do GA4 dão média.

### C5. Crashlytics

O detalhe dos erros de Android e iOS fica no console do Firebase, em Crashlytics, não no GA4. O caminho de leitura: o relatório "Qualidade por versão" do GA4 mostra que uma versão tem mais `app_exception`; o Crashlytics mostra qual erro, em qual linha e em quais aparelhos. Ligar o alerta de velocidade de erros do Crashlytics para o e-mail do titular.

### C6. Ritmo de leitura

- Semanal: visão geral da coleção, Qualidade por versão.
- A cada entrega: o relatório de Adoção, filtrado pelos eventos novos, duas e quatro semanas depois do deploy. A seção "Medição" da proposta diz qual número se espera ver mudar.
- Mensal: funil de ativação, retenção, `telas_sem_uso.sql`.

Com poucas contas, ler contagens absolutas antes de percentuais.
