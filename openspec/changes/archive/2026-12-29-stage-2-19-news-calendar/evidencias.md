# 19 · Evidências de implementação local

[Checklist](tasks.md) · [Janela, exemplos e continuidade](janela.md) · [Identidade da 09](../2026-12-29-stage-2-09-market-identity/evidencias.md) · [Séries da 10](../2026-12-29-stage-2-10-official-series/evidencias.md)

Revisões locais API 5407c46, Flutter f13e7c0 e Web 99404cd. Alterações anteriores preservadas. A prioridade é P1. As pendências das changes 14 a 18 continuam na homologação final da 23.

## Diagnóstico

A inspeção encontrou o limite de 35 símbolos no Flutter e na API de notícias, oito na tela React, limites de 40 e dez páginas no Flutter, descarte de manchetes sem link e substituição da publicação pela coleta. O agrupamento usava os primeiros 64 caracteres e alguns IDs dependiam da posição. A agenda descartava eventos sem data, podia guardar falha como série vazia e usava dados estáticos na tela Web. O Flutter já tinha ações de recuperação, separação visual de data desconhecida e cancelamento lógico no BLoC. Essas proteções foram mantidas e exercitadas.

## Evidências por cenário

| Caso | Oráculo e resultado local | Teste |
| --- | --- | --- |
| 0, 34, 35 e 36 símbolos | Quatro consultas gerais mais uma por código da massa. 36 aceitos no último cenário. Três identidades após mesclar respostas repetidas. Página extrema vazia sem estouro | FeedWindowTests.PublicQueriesAreDeduplicatedBeforePaging |
| Manchete incompleta | RSS sem data nem link conserva idioma e coleta. URLs com fragmento ou rastreador representam uma matéria. O link com esquema inválido fica indisponível | Mesmo teste da API e feed_window_test.dart |
| Cache entre seleções | A mesma matéria é da carteira quando PETR4 é selecionado e deixa de ser da carteira na consulta vazia que reutiliza a fonte pública | PublicQueriesAreDeduplicatedBeforePaging |
| Falha total | HTTP 503 simulado para feed e agenda produz unavailable. Restaurar o provedor permite consultar novamente. O cliente separa falha de lista vazia | TotalFailureIsNotAnEmptySuccessAndRetryWorks, feed_window_test.dart e market-feed.test.mjs |
| Direitos por parcela | Evento sem datas preserva public:2 na versão nova. A revisão com data de direito mantém ex e pagamento ausentes. Testado também filtro por categoria e janela incompleta | MissingDateAndRevisionPreserveIdentity |
| Duplicata entre páginas | A e B na primeira página, A na segunda. Três linhas lidas e duas exibidas. Nenhuma terceira consulta | feed_window_test.dart e market-feed.test.mjs |
| Continuidade | Pesquisa Alpha, detalhe com ação de leitura, fechamento, filtro preservado e limpeza trazendo Beta. Resposta PETR4 tardia após remoção da seleção não volta à tela | market_news_focus_treasury_calendar_test.dart |
| Layout e recuperação | Widgets de detalhes sem data em 390 e 1440 e recuperação em 390 e 1200 nos dois temas. O botão Ler na fonte fica ausente sem URL | market_news_focus_treasury_calendar_test.dart |
| Reversão e proprietário | Teste do consumidor Web com e sem feedVersion, conferindo a mesma sequência de páginas. Troca de proprietário durante a leitura rejeita a resposta. Testada também a exclusão de eventos sem data no modo anterior da API | tools/market-feed.test.mjs e FeedWindowTests |

## Contratos e execução

A primeira execução da API passou nos 228 testes funcionais e detectou o delta de contrato. Foram revisados os parâmetros opcionais from e to de notícias e feedVersion das duas rotas. A captura foi atualizada e o verificador da 01 compara a publicação anterior retirando somente os parâmetros novos opcionais de formato conhecido. A segunda captura coincidiu com a referência. Os dois OpenAPI, o inventário Web e os artefatos da 01 foram atualizados. Firestore, políticas de autorização e persistência não mudaram. A Web usa o mesmo backend .NET da 18 nas duas consultas, com ativação coordenada antes da publicação dos clientes.

| Execução | Resultado |
| --- | --- |
| dotnet build CompreiNoTopo.sln -c Release --no-restore | 0 erros. Três avisos já registrados na 18, NU1510 e NU1903 sobre Microsoft.OpenApi 2.0.0 |
| dotnet test CompreiNoTopo.sln -c Release --no-build | 229 aprovados, 0 falhas e 0 ignorados |
| flutter analyze --no-pub | Sem erros ou warnings. Duas informações preexistentes em portfolio_api_datasource.dart e investor_history_replay_test.dart |
| flutter test --no-pub --dart-define=PHASE2_LIMITS=true | 1.505 aprovados. Os 29 casos focados também passaram isoladamente e estão incluídos no total |
| Web npm run lint e node --test tools/*.test.* | TypeScript sem erros e 11 testes aprovados |
| App node tool/contracts/check.cjs --check build/stage01-public.json | 75 rotas .NET, 41 operações públicas e 24 rotas Node |
| App node --test tool/contracts/check.test.cjs | 5 aprovados |
| openspec validate stage-2-19-news-calendar --strict | Válida. Revisão de espaços nos diffs selecionados sem erros |

## Custos e aceite

Nenhum novo serviço, assinatura ou agendador. Para 36 símbolos sintéticos distintos há 40 consultas lógicas no feed frio. Até seis tarefas simultâneas por solicitação. Tentativas em hosts alternativos podem ampliar o tráfego. A agenda chama duas fontes macro e consulta eventos corporativos e balanços por ativo, além do dump. Sem benchmark externo. O leitor corporativo preexistente não distingue todas as causas de retorno vazio. Por isso essa situação sinaliza cobertura não comprovada, com possível excesso de avisos parciais.

Item 3.4 permanece aberto. Na change 23 validar Web autenticada e Flutter com os builds publicados em 390 × 844 e 1200 × 900, Papel quente e Grafite sóbrio, e 360 e 1440 para busca e retorno. Verificar URLs externas de veículos reais, navegação de volta, teclado, troca de conta, cache frio e quente, latência p95, bytes, limites e respostas parciais. Os testes locais não utilizaram sessão pessoal, não executaram deploy e não comprovam completude histórica das fontes.
