# 18 · Evidências de implementação local

[Checklist](tasks.md) · [Matriz e limites](matriz.md) · [Identidade 09](../2026-12-29-stage-2-09-market-identity/evidencias.md) · [Séries 10](../2026-12-29-stage-2-10-official-series/evidencias.md)

Base local com alterações anteriores preservadas. API 5407c46, Flutter f13e7c0 e Web 99404cd. A entrega P1 usa as identidades da 09 e a separação de fontes da 10. As pendências das changes 14, 15, 16 e 17 permanecem reservadas para a homologação final. Nenhum aceite anterior foi alterado.

## Diagnóstico e oráculos independentes

As situações anteriores foram identificadas por inspeção do código. Os testes abaixo exercitam a implementação nova com dados sintéticos, sem replay de uma conta pessoal.

| Caso | Entradas e resultado esperado | Evidência executável |
| --- | --- | --- |
| Índice sem base diária | O caminho anterior aceitava a abertura da primeira vela ou uma vela anterior. Com preço 10 e base ausente ou zero o percentual é nulo. Com 10 e 10 é 0,00%. Arredondamento em duas casas | MarketFreshnessTests.DailyBasisAndSession |
| Sessão e relógio | Às 13h UTC, negócio no mesmo instante com sessão regular é elegível. Referência, sessão desconhecida sem limites, pregão fechado ou negócio sem horário ficam bloqueados. Com término às 13h01, o limite final já é fechado | DailyBasisAndSession |
| Uma série nova | Selic passa de 8 a 10. CDI conserva a coleta de 11/11. USD continua ausente. Vértice de 12 meses preservado e de 24 meses atualizado. Ao retirar a leitura nova o dado preservado mantém sua identidade | MergeAndRollbackPreserveIndependentClocks |
| Focus 2032 | As datas 01, 02, 09 e 22 de dezembro de 2026 geram medianas 2, 9 e 22. Os dias 01 e 02 estão na mesma semana. A semana ausente não gera ponto. Verificação do JSON com focusYears, weekly, y2026 nulo no objeto e Selic nula | FocusDoesNotFillMissingWeeks |
| Tesouro | CSV simulado com mesmo tipo em duas datas-base, dois vencimentos válidos e um vencido. Permanecem dois títulos de compra com base 21/12/2026. Após expiração simulada e resposta 503, a coleta se mantém e a origem é identificada como retida | TreasurySeparatesMaturitiesAndRetainsOriginalClock |
| Fluxo | 44 observações de 1 milhão geram 22 milhões em cada janela. Com 43 falta a anterior. Frequências diferentes resultam em comparação nula. Janelas iguais medem 0% | FlowRejectsPartialOrDifferentFrequencies |
| Lote de cotações | 36 símbolos em 35 + 1 e 71 em 35 + 35 + 1. Interceptador Dio verifica a sequência integral enviada e o total solicitado. Não presume que todos os ativos tenham preço | test/features/market_freshness_test.dart |
| Troca rápida | Resposta de 1 dia liberada depois da de 6 meses. O estado final continua em 6 meses. O cursor tem leitura de OHLCV separada do preço atual | live_market_bloc_test.dart e live_market_start_and_mobile_chart_test.dart |
| Saldo protegido | A mesma posição de 100 unidades permanece em R$ 3.000 quando a cotação de R$ 40 é informativa e vai a R$ 4.000 quando operacional. Tolerância de R$ 0,01 | portfolio_bloc_test.dart |

## Contratos e consumidores

- MarketTime.cs e MarketAndAiDtos.cs separam clock, previousClose, changePct e seriesChangePct. O preço mais recente não é substituído pela vela selecionada. PortfolioUseCases, PortfolioBloc e App.tsx filtram o preço e o câmbio utilizados na carteira.
- MarketAndIntelligenceEndpoints preserva autorização AllowlistedInvestor e aliases. Até 105 símbolos válidos distintos por pedido, processados em grupos de 35. Acima disso o pedido retorna 400. O Flutter divide antes de enviar. Os limites próprios de notícias e eventos permanecem separados.
- MarketFreshness.cs e DadosDeMercadoService.cs separam origens por taxa e prazo. Saíram as taxas macro de exemplo, a perna real presumida de 7,25% e o fluxo sintético. O Tesouro ainda admite uma lista ilustrativa identificada em último recurso.
- A interface usa anos e observações por indicador. Leitores mantêm os campos legados de 2026 a 2029. Sem histórico não há semanas inventadas. A coleção global history8w permanece vazia na rota nova. Consumidores externos que exigem números não nulos precisam ser conferidos antes da promoção.
- OpenAPI do app e da Web, surface.json da Web, referência do verificador e CSVs da 01 foram regenerados ou revisados. A captura runtime .NET foi comparada sem diferença, pois os endpoints e políticas permaneceram iguais. O contrato de campos mudou, inclusive a nulabilidade das taxas. Não houve migração de banco.
- As regras atuais de snapshots pessoais aceitam somente quatro origens antigas. Flutter e Web ignoram para sincronização as novas origens incompatíveis, preservando a consulta pela API. Isso evita gravar uma observação mista como referência. Homologar a necessidade de persistência dessas origens antes de ampliar a lista permitida.
- As chamadas Web desta frente usam a API .NET configurada diretamente no código, como o consumidor de demonstrativos. A integração depende da publicação coordenada dessa versão. Nenhum deploy realizado.

## Reversão e custo

DISABLED_MARKET_ADAPTERS aceita rates, focus, curve, treasury e flow separados por vírgula. Validar primeiro uma leitura com a fonte ativa. Desativar o adaptador afetado, observar a expiração do cache de resposta e conferir fonte, referência e coleta preservadas. Restaurar a configuração e repetir com nova observação. O ensaio local cobriu a fusão sem leitura nova e o erro HTTP do Tesouro após invalidar os caches curtos. Não houve troca de configuração em produção. Cache perdido no reinício implica partida a frio. Para quotes e candles, o bloqueio operacional é independente da reversão de versão.

Sem nova infraestrutura, serviço Python, agendador ou credencial paga. O limite de 71 símbolos exige três requisições Flutter e pode gerar até 71 consultas iniciais de preço em cache frio, além de eventuais tentativas de outra origem. Macro em cache frio consulta quatro séries SGS, uma consulta Focus e, se habilitadas, duas pernas da curva. Custos reais, taxa de acerto, volume de saída e latência p95 não foram medidos em produção.

## Homologação final

Manter 3.4 aberto. Sem sessão autenticada conectada ao build alterado nesta execução. Validar 390 × 844 e 1200 × 900 em Papel quente e Grafite sóbrio, com extremos de 360 e 1440 para valores e retorno. Cobrir espera, falha, ausência, retenção, recuperação, teclado, máscara e retorno. Conferir troca de proprietário, autenticação das duas famílias de rotas, cache frio e quente, pregão aberto e fechado, Focus ao vivo, PU por vencimento e calendário de fluxo. Os testes de widgets não certificam navegador autenticado ou aparelho físico.

## Resultado reproduzível

| Comando e diretório | Resultado local |
| --- | --- |
| API · dotnet build CompreiNoTopo.sln -c Release --no-restore | 0 erros, 3 avisos. NU1510 em extensão de configuração e NU1903 para Microsoft.OpenApi 2.0.0 nos projetos API e testes. Avaliar o aviso de segurança antes da promoção |
| API · dotnet test CompreiNoTopo.sln -c Release --no-build | 223 aprovados, 0 falhas e 0 ignorados. Inclui os cinco casos de MarketFreshnessTests |
| App · flutter analyze --no-pub | Sem erros ou warnings. Duas informações de estilo em portfolio_api_datasource.dart linha 108 e investor_history_replay_test.dart linha 147. O analisador sinaliza as informações |
| App · flutter test --no-pub --dart-define=PHASE2_LIMITS=true -r expanded | 1.501 aprovados. A execução isolada de market_freshness_test.dart e live_market_bloc_test.dart passou nos 6 casos, já incluídos na suíte |
| Web · npm run lint e node --test tools/*.test.* | TypeScript sem erros. 7 testes aprovados. Escopo de ferramentas, sem simulação de uma sessão no React |
| App · node tool/contracts/check.cjs --check build/stage01-public.json | 75 rotas .NET, 41 operações públicas e 24 rotas Node. A base pública é o artefato local da 01 |
| App · node --test tool/contracts/check.test.cjs | 5 aprovados |
| App · openspec validate stage-2-18-market-freshness --strict | Válida |

A primeira passagem detectou uma fixture de cotação sem relógio e uma asserção antiga de Selic zero para resposta vazia. A fixture positiva agora declara o relógio operacional e há cobertura negativa. O teste de macro exige ausência. Revisão de diff e espaços nas áreas da entrega sem erros. Logs de execução mantidos no build local do app, sem anexar conteúdo da conta.
