# Insumos da revisão geral: app

Medido em 02/01/2027, no commit `df652d16` da `main`. Onda 0 da mudança [revisao-geral](../../../openspec/changes/revisao-geral/tasks.md). Os números da API estão no mesmo caminho em `comprei-no-topo-api`.

Estes números são medidas, não achados. A auditoria da onda 1 confere cada um no código.

## Listas e ferramentas

Versão mais recente publicada em 02/01/2027, que é também a usada.

| Lista ou ferramenta | Versão | Link |
|---|---|---|
| OWASP MASVS | 2.1.0 | <https://github.com/OWASP/masvs/releases/tag/v2.1.0> |
| OWASP MASTG | 2.0.0 | <https://github.com/OWASP/mastg/releases/tag/v2.0.0> |
| OWASP ASVS | 5.0.0 | <https://github.com/OWASP/ASVS/releases/tag/v5.0.0_release> |
| OWASP API Security Top 10 | 2023 | <https://owasp.org/API-Security/editions/2023/en/0x00-header/> |
| OpenSSF Scorecard | 5.7.0 (action 2.6.0) | <https://github.com/ossf/scorecard/releases/tag/v5.7.0> |
| gitleaks | 8.30.1 | <https://github.com/gitleaks/gitleaks/releases/tag/v8.30.1> |
| osv-scanner | 2.8.1 | <https://github.com/google/osv-scanner/releases/tag/v2.8.1> |
| CodeQL action | 4.39.7 | <https://github.com/github/codeql-action/releases/tag/v4.39.7> |
| `bloc_lint` | 0.4.5, com `bloc_tools` 0.1.0-dev.28 | <https://pub.dev/packages/bloc_lint> |
| Flutter | 3.50.3, a mesma da CI | <https://docs.flutter.dev/release/archive> |

**Para a frente A4:** o MASVS 2.1.0 tem oito grupos, não sete. O oitavo é `MASVS-PRIVACY`, com quatro controles.

## Resumo

| Medida | Número |
|---|---:|
| gitleaks, histórico inteiro | 36 ocorrências |
| osv-scanner em `pubspec.lock` | 0 falhas conhecidas |
| Scorecard | 3 de 10 |
| Pacotes atrás de uma versão maior | 9, dos quais 2 diretos |
| `bloc_lint`, regras recomendadas | 74 ocorrências |
| Lints mais rígidos | 2213 ocorrências |
| Funções com mais de 60 linhas | 478 |

## Segredos no histórico (gitleaks)

Histórico inteiro dos ramos publicados em `origin`, com as regras padrão da ferramenta. Aqui ficam só contagens. A saída bruta está em `.revisao/`, pasta local fora do git (seção 5 de `design.md`).

| Regra | Ocorrências |
|---|---:|
| `generic-api-key` | 28 |
| `gcp-api-key` | 7 |
| `sentry-access-token` | 1 |
| **Total** | **36** |

O gitleaks marca por formato. Ocorrência não quer dizer segredo.

## Dependências com falha conhecida (osv-scanner)

Nenhuma em `pubspec.lock`. As dependências do Gradle não têm arquivo de trava e ficaram fora da medida.

## OpenSSF Scorecard

Nota geral: **3** de 10, no commit `df652d16`.

| Item | Nota |
|---|---:|
| Binary-Artifacts | 10 |
| Branch-Protection | 3 |
| CI-Tests | 10 |
| CII-Best-Practices | 0 |
| Code-Review | 0 |
| Contributors | 3 |
| Dangerous-Workflow | 10 |
| Dependency-Update-Tool | 0 |
| Fuzzing | 0 |
| License | 0 |
| Maintained | 0 |
| Packaging | não se aplica |
| Pinned-Dependencies | 0 |
| SAST | 0 |
| Security-Policy | 0 |
| Signed-Releases | 0 |
| Token-Permissions | 0 |
| Vulnerabilities | 10 |

O Scorecard conta a favor de prática de projeto com várias pessoas. `Code-Review`, `Contributors`, `Maintained` e `CII-Best-Practices` refletem um projeto novo e de uma pessoa só.

## Pacotes atrás da versão mais recente (`flutter pub outdated`)

26 pacotes atrás, 9 deles de uma versão maior:

| Pacote | Tipo | Em uso | Mais recente |
|---|---|---|---|
| `_fe_analyzer_shared` | indireto | 111.0.0 | 112.0.0 |
| `accessibility_tools` | indireto | 2.8.0 | 3.0.0 |
| `bidi` | indireto | 2.0.13 | 3.0.1 |
| `build` | indireto | 4.0.11 | 5.0.0 |
| `built_collection` | indireto | 5.1.2 | 6.0.0 |
| `equatable` | direto | 2.1.0 | 3.0.0 |
| `permission_handler` | direto | 12.0.3 | 13.1.1 |
| `permission_handler_android` | indireto | 13.0.1 | 14.2.1 |
| `qr` | indireto | 3.0.3 | 4.0.1 |

`permission_handler` fica na 12 de propósito: a 13 exige compilar contra o Android 37 (`AGENTS.md`, seção 2). O Dependabot foi configurado para não a propor.

## `bloc_lint`

Regras de `package:bloc_lint/recommended.yaml`, em `lib/`.

| Regra | Ocorrências |
|---|---:|
| `prefer_file_naming_conventions` | 27 |
| `prefer_void_public_cubit_methods` | 25 |
| `avoid_flutter_imports` | 9 |
| `avoid_public_fields` | 7 |
| `avoid_public_bloc_methods` | 6 |
| **Total** | **74** |

## Lints mais rígidos

Opções em [strict_analysis_options.yaml](../../../tool/review/strict_analysis_options.yaml), que traz também o comando. O `flutter analyze` do projeto não muda.

| Regra | `lib/` | `test/` | Total |
|---|---:|---:|---:|
| `directives_ordering` | 461 | 367 | 828 |
| `always_use_package_imports` | 272 | 0 | 272 |
| `avoid_redundant_argument_values` | 112 | 109 | 221 |
| `avoid_dynamic_calls` | 87 | 88 | 175 |
| `discarded_futures` | 138 | 18 | 156 |
| `unnecessary_lambdas` | 18 | 88 | 106 |
| `avoid_catches_without_on_clauses` | 101 | 1 | 102 |
| `prefer_const_constructors` | 60 | 22 | 82 |
| `cast_nullable_to_non_nullable` | 23 | 32 | 55 |
| `prefer_const_literals_to_create_immutables` | 21 | 23 | 44 |
| `strict_raw_type` | 36 | 7 | 43 |
| `no_adjacent_strings_in_list` | 18 | 5 | 23 |
| `prefer_single_quotes` | 14 | 8 | 22 |
| `type_annotate_public_apis` | 1 | 16 | 17 |
| `only_throw_errors` | 7 | 7 | 14 |
| `noop_primitive_operations` | 10 | 0 | 10 |
| `close_sinks` | 1 | 7 | 8 |
| `parameter_assignments` | 4 | 2 | 6 |
| `unnecessary_null_checks` | 3 | 3 | 6 |
| `avoid_equals_and_hash_code_on_mutable_classes` | 4 | 0 | 4 |
| `prefer_const_declarations` | 1 | 3 | 4 |
| `avoid_catching_errors` | 3 | 0 | 3 |
| `prefer_final_locals` | 3 | 0 | 3 |
| `unnecessary_parenthesis` | 2 | 1 | 3 |
| `use_named_constants` | 1 | 2 | 3 |
| `avoid_positional_boolean_parameters` | 0 | 2 | 2 |
| `unnecessary_statements` | 1 | 0 | 1 |
| **Total** | **1402** | **811** | **2213** |

Ligadas e sem nenhuma ocorrência, portanto candidatas a entrar sem inventário na onda 4: `unawaited_futures`, `cancel_subscriptions`, `avoid_slow_async_io`, `avoid_void_async`, `throw_in_finally`, `use_rethrow_when_possible`, `always_declare_return_types`, `null_check_on_nullable_type_parameter`, `tighten_type_of_initializing_formals`, `avoid_type_to_string`, `literal_only_boolean_expressions`, `no_self_assignments`, `test_types_in_equals`, `avoid_unnecessary_containers`, `prefer_const_constructors_in_immutables`, `prefer_final_in_for_each`, `use_colored_box`, `use_decorated_box`, `combinators_ordering`, `unreachable_from_main`, `use_super_parameters`.

## Inventários que já existem

| Inventário | Tamanho |
|---|---:|
| `tool/architecture/baseline.json` | 0 exceções |
| `tool/design/literals-baseline.json` | 0 ocorrências |
| `tool/design/material-baseline.json` | 42 ocorrências em 13 arquivos, todos em `lib/widgetbook/` |
| `tool/contracts/exceptions.json` | 3 exceções, com prazo em 31/03/2027 |

A tarefa 1.2 da onda 1 (conferir cada exceção de arquitetura) encontra a lista já vazia.

## Tamanho do código (`tool/review/metrics.cjs`)

Saída de `node tool/review/metrics.cjs`. O comprimento de uma função vai da linha do nome à do fechamento. Função declarada dentro de outra conta nas duas.

| Medida em `lib/`, sem arquivos gerados | Total |
|---|---:|
| Arquivos | 1035 |
| Linhas | 216537 |
| Arquivos com mais de 500 linhas | 95 |
| Funções com nome | 9043 |
| Funções com mais de 60 linhas | 478 |
| `// ignore:` | 4 |
| `// ignore_for_file:` | 1 |
| `dynamic` no código | 297 |
| `TODO`, `FIXME` ou `HACK` | 0 |

### Os 40 maiores arquivos

| Linhas | Arquivo |
|---:|---|
| 1489 | `lib/core/widgets/cnt_chart_plot.dart` |
| 1415 | `lib/core/theme/cnt_theme.dart` |
| 1414 | `lib/widgetbook/stories/data_stories.dart` |
| 1290 | `lib/features/portfolio/data/datasources/portfolio_api_datasource.dart` |
| 1226 | `lib/features/assets/presentation/pages/assets_page.dart` |
| 1127 | `lib/features/assets/presentation/widgets/assets_bench.dart` |
| 1110 | `lib/core/widgets/cnt_data_grid.dart` |
| 1081 | `lib/core/widgets/cnt_primitives.dart` |
| 1042 | `lib/features/explore_fire_tax/presentation/pages/tax_document.dart` |
| 1031 | `lib/features/explore_fire_tax/presentation/pages/tax_report_page.dart` |
| 1013 | `lib/core/widgets/cnt_chart_frame.dart` |
| 999 | `lib/widgetbook/catalog_fixtures.dart` |
| 991 | `lib/widgetbook/stories/input_stories.dart` |
| 965 | `lib/core/widgets/cnt_analytical_charts.dart` |
| 960 | `lib/features/market_news/domain/entities/market_intelligence_entities.dart` |
| 905 | `lib/features/ai_import_export/presentation/bloc/smart_import_bloc.dart` |
| 899 | `lib/features/portfolio/presentation/bloc/portfolio_commands.dart` |
| 872 | `lib/widgetbook/stories/screens/raio_x.dart` |
| 836 | `lib/features/assets/presentation/widgets/asset_perspectives.dart` |
| 835 | `lib/core/widgets/cnt_text_fields.dart` |
| 831 | `lib/app/cnt_command_bar.dart` |
| 820 | `lib/widgetbook/chart_gallery.dart` |
| 785 | `lib/core/widgets/cnt_arrange_board.dart` |
| 784 | `lib/widgetbook/foundations.dart` |
| 780 | `lib/features/street_mode/presentation/widgets/street_settings.dart` |
| 775 | `lib/core/widgets/cnt_chart_cells.dart` |
| 769 | `lib/features/assets/presentation/widgets/cvm_financials_section.dart` |
| 764 | `lib/core/widgets/cnt_numbers.dart` |
| 755 | `lib/core/widgets/cnt_tabs.dart` |
| 745 | `lib/core/widgets/cnt_calendar.dart` |
| 730 | `lib/core/widgets/cnt_layers.dart` |
| 729 | `lib/core/widgets/charts/cnt_year_rings.dart` |
| 724 | `lib/core/widgets/charts/cnt_income_stairs.dart` |
| 714 | `lib/features/dividends/presentation/widgets/statement_widgets.dart` |
| 712 | `lib/widgetbook/stories/screens/explorar.dart` |
| 699 | `lib/core/widgets/charts/cnt_journey_chart.dart` |
| 693 | `lib/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart` |
| 684 | `lib/core/widgets/cnt_pagination.dart` |
| 677 | `lib/core/widgets/cnt_small_multiples.dart` |
| 674 | `lib/features/ai_import_export/presentation/widgets/smart_import_tab.dart` |

### As 40 funções mais longas

| Linhas | Função | Onde |
|---:|---|---|
| 451 | `_buildPositions` | `lib/features/assets/presentation/pages/assets_page.dart:359` |
| 404 | `build` | `lib/app/cnt_command_bar.dart:251` |
| 346 | `content` | `lib/widgetbook/component_library.dart:120` |
| 338 | `_ComparisonMetrics.from` | `lib/features/explore_fire_tax/presentation/pages/explore_page_comparison_metrics.dart:54` |
| 335 | `_buildInitialGuestDemoSnapshot` | `lib/features/portfolio/data/datasources/portfolio_local_datasource.dart:115` |
| 335 | `build` | `lib/widgetbook/chart_gallery.dart:393` |
| 331 | `build` | `lib/features/portfolio/presentation/widgets/management_returns_table.dart:47` |
| 320 | `_parseSnapshot` | `lib/features/portfolio/data/datasources/portfolio_api_datasource.dart:769` |
| 315 | `_board` | `lib/core/widgets/cnt_heat_grid.dart:149` |
| 314 | `build` | `lib/features/portfolio/presentation/pages/portfolio_overview_page.dart:157` |
| 313 | `createRouter` | `lib/app/router/app_router.dart:52` |
| 295 | `_quoteHeader` | `lib/features/market_news/presentation/pages/live_market_page_quote.dart:68` |
| 289 | `_content` | `lib/features/dividends/presentation/pages/dividends_ledger_page_layout.dart:8` |
| 287 | `build` | `lib/app/app.dart:131` |
| 285 | `_board` | `lib/core/widgets/cnt_waterfall.dart:91` |
| 283 | `_board` | `lib/core/widgets/cnt_returns_table.dart:131` |
| 283 | `_content` | `lib/features/risk_cerrado/presentation/pages/risk_cerrado_page_layout.dart:4` |
| 282 | `_plot` | `lib/core/widgets/cnt_risk_return_scatter.dart:342` |
| 278 | `reconcileIncome` | `lib/features/dividends/domain/services/payment_reconciliation.dart:49` |
| 278 | `_buildHistory` | `lib/features/dividends/presentation/pages/ledger_panel.dart:225` |
| 272 | `build` | `lib/features/market_news/presentation/widgets/treasury_flow_tab.dart:61` |
| 269 | `chartSample` | `lib/widgetbook/chart_gallery.dart:80` |
| 264 | `build` | `lib/features/portfolio/presentation/widgets/allocation_goals_card.dart:134` |
| 261 | `build` | `lib/features/explore_fire_tax/presentation/pages/tax_balance.dart:234` |
| 258 | `computeSummary` | `lib/features/dividends/domain/services/dividends_analytics_service.dart:288` |
| 253 | `_payload` | `lib/widgetbook/stories/screens/imposto.dart:285` |
| 245 | `_column` | `lib/features/assets/presentation/widgets/assets_bench.dart:336` |
| 229 | `_plot` | `lib/core/widgets/cnt_chart_plot.dart:409` |
| 229 | `_apply` | `lib/features/ai_import_export/presentation/bloc/smart_import_bloc.dart:627` |
| 226 | `_interactivePlot` | `lib/core/widgets/cnt_chart_frame.dart:668` |
| 225 | `_build` | `lib/core/theme/cnt_theme.dart:1190` |
| 211 | `_onTransactionRecorded` | `lib/features/portfolio/presentation/bloc/portfolio_commands.dart:111` |
| 206 | `build` | `lib/features/market_news/presentation/widgets/live_market_portfolio_chips.dart:81` |
| 202 | `_board` | `lib/core/widgets/cnt_treemap.dart:214` |
| 201 | `_board` | `lib/core/widgets/cnt_distribution.dart:116` |
| 201 | `build` | `lib/features/risk_cerrado/presentation/pages/risk_cerrado_page_notes.dart:24` |
| 190 | `parse` | `lib/features/ai_import_export/domain/services/investidor10_preset_detector.dart:37` |
| 188 | `_buildCalendarTab` | `lib/features/market_news/presentation/pages/news_focus_page_calendar.dart:20` |
| 187 | `build` | `lib/core/widgets/cnt_tabs.dart:305` |
| 186 | `build` | `lib/core/widgets/cnt_card.dart:387` |
