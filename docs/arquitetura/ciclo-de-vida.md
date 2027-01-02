# E10 · Estado local e ciclo de vida

Revisão estática de `lib/features`, da base `1c6a58f` à cópia de trabalho da E10, incluindo os novos arquivos `part`. O inventário cobre os 231 usos originais de `setState` em 40 arquivos. Cada linha agrupa a finalidade dos callbacks e os respectivos donos. Valores representam ocorrências no código. A frequência de execução, o custo por quadro e a retenção de memória exigem medição em execução.

## Estado local

| Módulo | `setState` base | `setState` E10 | Chamadas a `_updateView` | `context.watch` base → E10 | Usos revisados |
|---|---:|---:|---:|---:|---|
| ai_import_export | 3 | 3 | 0 | 4 → 0 | Nova tentativa de inicialização do importador e confirmação da prévia |
| assets | 48 | 26 | 28 | 4 → 1 | Ativos 8, produto personalizado 11, CVM 1, lançamento 27 e aba do Raio-X 1 na base. O editor de curva ganhou estado próprio |
| auth | 2 | 2 | 0 | 6 → 2 | Aba da conta e expansão dos detalhes de sincronização |
| dividends | 22 | 11 | 12 | 6 → 0 | Proventos 16, histórico 2, conciliação 3 e filtros do extrato 1 na base |
| explore_fire_tax | 83 | 74 | 10 | 9 → 0 | Explorar 15, comparação e ordenação 2, FIRE 4 e formulários, consulta, cópia e simulação fiscal 62 na base |
| market_news | 31 | 19 | 14 | 2 → 0 | Mercado ao vivo 16, notícias 7 e componentes 8 na base, incluindo uma prévia de testes. O gráfico mobile ganhou tratamento de falha |
| portfolio | 31 | 31 | 0 | 2 → 0 | Metas e diálogo 15, retornos e auditoria 8, pendências e preços 5, visão geral 3 |
| risk_cerrado | 11 | 7 | 3 | 1 → 0 | Abas, filtros, exposição e nota em edição. Cenário e duração passaram ao `ValueNotifier` local |
| **Total** | **231** | **173** | **67** | **34 → 3** | |

**Como interpretar a diferença.** Seis dos 173 usos são a implementação de `_updateView` com guarda `mounted`. Somando as 67 chamadas a esses métodos, há 167 + 67 = 234 pontos de atualização. A mudança inclui quatro antigos `setModalState` do editor de curva, dois controles de estresse que saíram de `setState` e um tratamento novo da WebView. Contando também os setters de `StatefulBuilder` (8 → 4, incluindo `update` no seletor de ativos), o total comparável passa de 239 a 238. Extrair métodos ou arquivos, por si só, não reduz reconstruções.

Manter no widget o rascunho, a seleção, o foco, os filtros locais e a expansão. Encaminhar comandos e operações assíncronas ao BLoC do escopo. Usar `mounted` antes de atualizar a interface após uma espera. Os nove callbacks de pós-quadro em Ativos, Proventos, Explorar, chips de carteira e Pendências verificam montagem. Os retornos assíncronos de `tax_copy_drawer`, `tax_forms`, `tax_settings`, `tax_scenario` e da geração do relatório também protegem as atualizações. O cartão `AllocationGoalsCard` ainda reconstrói o próprio conteúdo ao editar metas ou passar o ponteiro pelas classes. É candidato a medição com o DevTools.

## Dependências reativas

O seletor deve observar os campos usados na renderização. Para ações pontuais, ler no momento da ação. Preservar os limites de titular e sessão. Os três `watch` restantes estão em componentes de conta ou de detalhe.

- `auth_account_button.dart` usa `AuthBloc` na folha de conta para identidade, autorização, erro, preferências e ações habilitadas.
- `account_portfolio.dart` usa `PortfolioFeed` em `_SyncReadings` quando o detalhe está aberto. Uma cotação sem alteração de revisão ainda pode reconstruir esse trecho.
- `security_raiox_pane_valuation.dart` observa a função `AssetAnalysisBuilder` fornecida pela composição. A dependência muda se a função for substituída.

## Donos e descarte

- **Quatro chamadas a `listen`.** `AuthRepositoryImpl.watchAuthSession` devolve `subscription.cancel()` ao cancelar o `Stream.multi`, invalida a revisão e desliga o callback de revogação correspondente. `LedgerBloc.close` e `TaxReportBloc.close` iniciam o cancelamento de privacidade e sessão com `unawaited` e interrompem a consulta. O gráfico Web cancela a escuta de `window.onMessage` em `dispose`. Três tipos `StreamSubscription` são explícitos, o quarto é inferido. Os fluxos de autenticação, carteira, CVM e alertas com `await emit.forEach` acompanham o ciclo do evento.
- **Dois canais locais.** `PortfolioLocalDataSourceImpl` e `LiveMarketRepositoryImpl` encerram os respectivos `StreamController.broadcast` em `onDispose` do GetIt. São singletons da composição. Fechar uma tela ou sair da conta não deve encerrar esses canais. [Teste de reset isolado](../../test/core/singleton_lifecycle_test.dart).
- **Tempo e visibilidade.** O único `Timer` criado diretamente nas funcionalidades pertence a `QuoteStatusText`. É local, sem rede, e cancelado ao reagendar, ocultar e descartar. [VisibleRefreshState e VisibleFilterState](../../lib/core/widgets/visible_refresh.dart) cancelam timers no descarte e removem o observador herdado. A faixa de referência e a contagem regressiva seguem o intervalo configurado. Os filtros de Explorar e Extrato adiam o envio oculto. Em `core`, `MarketSearchBloc.close` chama `_stop` para cancelar a espera de 350 ms e a leitura.
- **Campos, rolagem e foco.** Foram cotejados 37 pontos de criação de `TextEditingController`, seis de `ScrollController` e oito de `FocusNode` com o descarte pelos donos, inclusive modais, datas do extrato, busca de pendências, chips e notícias. Mapas e listas criam várias instâncias por ponto. O lançamento percorre os focos, FIRE percorre três nós e o diálogo de metas percorre os controladores por classe. O [editor de curva](../../lib/features/assets/presentation/widgets/security_raiox_pane_valuation_editor.dart) descarta dois campos e dois focos quando seu próprio estado é desmontado, preservando-os durante a animação de saída.
- **Notificadores e blocos.** FIRE, barra sob o ponteiro, contagem regressiva e estresse descartam seus quatro `ValueNotifier`. O painel de importação fecha os blocos que criou e preserva o recebido. O histórico fecha seu bloco no retorno ou no descarte e verifica a identidade para evitar fechamento duplo. CVM, Raio-X e a linha de índices também fecham os blocos locais.
- **Mercado ao vivo.** `live_market_macro_strip.dart` captura o callback de visibilidade antes de abrir o seletor. Só aplica a seleção com o widget montado e o bloco aberto. A Web usa `HtmlElementView.fromTagName` para evitar que uma fábrica global por montagem retenha o iframe. A carga confere a identidade do elemento. No mobile o canal `CntChartBridge` é removido mesmo se o registro concluir depois do descarte. Mensagens tardias são ignoradas. Os testes de [Web com registro simulado](../../test/tradingview_web_lifecycle_test.dart) e [mobile com plataforma simulada](../../test/features/market_news/tradingview_mobile_lifecycle_test.dart) não medem o heap de um navegador ou aparelho real.

## Reprodução

Na raiz do app, os dois primeiros comandos contam chamadas diretas. O terceiro exclui as declarações dos seis métodos. Para repetir os demais inventários, trocar a expressão por `\bcontext\.watch\b`, `\.listen\(`, `\bTimer\(` ou pelo construtor de interesse.

```powershell
git grep -o -E '\bsetState\s*\(' 1c6a58f -- lib/features | Measure-Object
rg -o '\bsetState\s*\(' lib/features | Measure-Object
rg '\b_updateView\s*\(' lib/features | Where-Object { $_ -notmatch 'void _updateView' } | Measure-Object
flutter test test/core/singleton_lifecycle_test.dart test/features/market_news/tradingview_mobile_lifecycle_test.dart
```

### Validação no Chrome

O teste Web usa `@TestOn('chrome')`. O executor da VM exclui essa biblioteca ao selecionar a plataforma. Na CI Linux, executar separadamente após a resolução das dependências.

```sh
flutter test --platform chrome --no-pub -r expanded test/tradingview_web_lifecycle_test.dart
```

No Windows com Flutter 3.50.3, usar [o script local](../../test/support/run_tradingview_chrome.ps1) pela raiz do app.

```powershell
./test/support/run_tradingview_chrome.ps1
```

O servidor de testes do Flutter no Windows devolveu 404 para o JavaScript e o WebAssembly do CanvasKit. O script copia quatro arquivos do cache do próprio SDK para `test/canvaskit` durante a execução e remove as cópias ao terminar. Manter o teste na raiz de `test` evita barras invertidas sem escape no seletor JavaScript do executor. Com esses ajustes, o teste passou no Chrome. Ele observa a identidade do iframe ao alternar tema e sobreposição, a mudança de `pointerEvents`, o descarte e a remontagem. Os dados e o carregamento dos ativos do gráfico são simulados.
