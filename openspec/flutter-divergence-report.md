# Flutter Divergence & Manual Changes Snapshot

- **Gerado em**: `2026-12-19T12:13:28Z`
- **Branch atual**: `feat/integracao-api-dotnet10`
- **Último commit**: `4d8ec48` — feat: implement multiplatform Flutter app, adaptive mobile UX, and data consistency

## 1. Registro de Overrides Locais (`openspec/flutter-overrides.md`)

# Flutter Local Overrides (Protegido contra sobrescrita)

Registre aqui ajustes manuais feitos diretamente no projeto Flutter (Repo B) que devem ser preservados durante /sync-openspec e /reconcile-flutter-changes.

## Alteracoes Manuais Ativas
- **Categoria A — UI/UX & Layout Multiplataforma (`lib/features/**/presentation/pages/`, `lib/features/**/presentation/widgets/`, `lib/core/widgets/app_shell.dart`, `lib/core/theme/`)**: Preservar 100% das melhorias manuais de UI/UX, responsividade mobile/tablet/desktop, gestos e animações ao reconciliar contratos de rede/auth/API.


## 2. Arquivos de Código Flutter (`lib/`)

```text
./lib/app/app.dart
./lib/app/pages/foundation_overview_page.dart
./lib/app/pages/section_placeholder_page.dart
./lib/app/router/app_router.dart
./lib/core/config/env_config.dart
./lib/core/di/injection.config.dart
./lib/core/di/injection.dart
./lib/core/di/register_module.dart
./lib/core/error/failure.dart
./lib/core/error/result.dart
./lib/core/navigation/app_destination.dart
./lib/core/network/api_health_service.dart
./lib/core/network/cnt_auth_client.dart
./lib/core/network/dio_client.dart
./lib/core/presentation/cubit/api_health_cubit.dart
./lib/core/presentation/cubit/privacy_cubit.dart
./lib/core/presentation/cubit/theme_cubit.dart
./lib/core/theme/app_semantic_colors.dart
./lib/core/theme/app_theme.dart
./lib/core/theme/app_typography.dart
./lib/core/theme/cnt_theme.dart
./lib/core/utils/cnt_format.dart
./lib/core/utils/external_url_helper.dart
./lib/core/utils/formatters.dart
./lib/core/widgets/app_shell.dart
./lib/core/widgets/cnt_analytical_charts.dart
./lib/core/widgets/cnt_asset_logo.dart
./lib/core/widgets/cnt_command_bar.dart
./lib/core/widgets/cnt_primitives.dart
./lib/core/widgets/privacy_mask_text.dart
./lib/features/ai_import_export/data/models/ai_import_models.dart
./lib/features/ai_import_export/data/repositories/ai_import_export_repository_impl.dart
./lib/features/ai_import_export/data/services/local_file_parser_and_exporter.dart
./lib/features/ai_import_export/domain/entities/ai_import_entities.dart
./lib/features/ai_import_export/domain/repositories/ai_import_export_repository.dart
./lib/features/ai_import_export/domain/services/import_deduplication_service.dart
./lib/features/ai_import_export/domain/services/portfolio_export_service.dart
./lib/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart
./lib/features/ai_import_export/presentation/bloc/smart_import_bloc.dart
./lib/features/ai_import_export/presentation/widgets/ai_asset_analysis_card.dart
./lib/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart
./lib/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart
./lib/features/assets/domain/services/custom_curve_engine.dart
./lib/features/assets/domain/services/security_valuation_service.dart
./lib/features/assets/domain/usecases/accrue_yield_curve_usecase.dart
./lib/features/assets/domain/usecases/compute_valuation_usecase.dart
./lib/features/assets/presentation/pages/assets_page.dart
./lib/features/assets/presentation/widgets/custom_products_overlay.dart
./lib/features/assets/presentation/widgets/quick_composer_sheet.dart
./lib/features/assets/presentation/widgets/security_raiox_pane.dart
./lib/features/auth/data/datasources/auth_local_datasource.dart
./lib/features/auth/data/datasources/auth_remote_datasource.dart
./lib/features/auth/data/models/user_profile_model.dart
./lib/features/auth/data/repositories/auth_repository_impl.dart
./lib/features/auth/domain/entities/auth_session_entity.dart
./lib/features/auth/domain/entities/user_profile_entity.dart
./lib/features/auth/domain/repositories/auth_repository.dart
./lib/features/auth/domain/usecases/continue_as_guest_usecase.dart
./lib/features/auth/domain/usecases/sign_in_with_google_usecase.dart
./lib/features/auth/domain/usecases/sign_out_usecase.dart
./lib/features/auth/domain/usecases/update_user_preferences_usecase.dart
./lib/features/auth/presentation/bloc/auth_bloc.dart
./lib/features/auth/presentation/bloc/auth_event.dart
./lib/features/auth/presentation/bloc/auth_state.dart
./lib/features/auth/presentation/widgets/auth_account_button.dart
./lib/features/dividends/domain/services/dividends_analytics_service.dart
./lib/features/dividends/presentation/cubit/dividends_ledger_cubit.dart
./lib/features/dividends/presentation/pages/dividends_ledger_page.dart
./lib/features/explore_fire_tax/domain/services/explore_catalog_service.dart
./lib/features/explore_fire_tax/domain/services/fire_projection_service.dart
./lib/features/explore_fire_tax/domain/services/tax_calculator_service.dart
./lib/features/explore_fire_tax/presentation/cubit/explore_cubit.dart
./lib/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart
./lib/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart
./lib/features/explore_fire_tax/presentation/pages/explore_page.dart
./lib/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart
./lib/features/explore_fire_tax/presentation/pages/tax_report_page.dart
./lib/features/market_news/data/datasources/market_remote_datasource.dart
./lib/features/market_news/data/models/live_quote_model.dart
./lib/features/market_news/data/models/market_intelligence_models.dart
./lib/features/market_news/data/repositories/live_market_repository_impl.dart
./lib/features/market_news/data/repositories/market_quotes_repository_impl.dart
./lib/features/market_news/domain/entities/live_quote_entity.dart
./lib/features/market_news/domain/entities/market_intelligence_entities.dart
./lib/features/market_news/domain/repositories/live_market_repository.dart
./lib/features/market_news/domain/repositories/market_quotes_repository.dart
./lib/features/market_news/domain/services/technical_indicators_service.dart
./lib/features/market_news/presentation/bloc/live_market_bloc.dart
./lib/features/market_news/presentation/bloc/market_search_bloc.dart
./lib/features/market_news/presentation/bloc/news_focus_bloc.dart
./lib/features/market_news/presentation/bloc/price_alerts_bloc.dart
./lib/features/market_news/presentation/pages/live_market_page.dart
./lib/features/market_news/presentation/pages/news_focus_page.dart
./lib/features/market_news/presentation/widgets/candlestick_chart_widget.dart
./lib/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart
./lib/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_mobile.dart
./lib/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_web.dart
./lib/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart
./lib/features/portfolio/data/datasources/portfolio_local_datasource.dart
./lib/features/portfolio/data/datasources/portfolio_remote_datasource.dart
./lib/features/portfolio/data/models/custom_product_model.dart
./lib/features/portfolio/data/models/portfolio_asset_model.dart
./lib/features/portfolio/data/models/portfolio_transaction_model.dart
./lib/features/portfolio/data/repositories/portfolio_repository_impl.dart
./lib/features/portfolio/domain/entities/custom_product_entity.dart
./lib/features/portfolio/domain/entities/portfolio_asset_entity.dart
./lib/features/portfolio/domain/entities/portfolio_enums.dart
./lib/features/portfolio/domain/entities/portfolio_snapshot.dart
./lib/features/portfolio/domain/entities/portfolio_transaction_entity.dart
./lib/features/portfolio/domain/entities/yield_curve_config.dart
./lib/features/portfolio/domain/repositories/portfolio_repository.dart
./lib/features/portfolio/domain/services/portfolio_valuation_service.dart
./lib/features/portfolio/domain/usecases/record_transaction_usecase.dart
./lib/features/portfolio/domain/usecases/save_class_targets_usecase.dart
./lib/features/portfolio/presentation/bloc/portfolio_bloc.dart
./lib/features/portfolio/presentation/bloc/portfolio_event.dart
./lib/features/portfolio/presentation/bloc/portfolio_state.dart
./lib/features/portfolio/presentation/pages/portfolio_overview_page.dart
./lib/features/portfolio/presentation/widgets/allocation_targets_dialog.dart
./lib/features/portfolio/presentation/widgets/overview_sections.dart
./lib/features/risk_cerrado/data/repositories/cerrado_notes_repository_impl.dart
./lib/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart
./lib/features/risk_cerrado/domain/services/risk_cerrado_service.dart
./lib/features/risk_cerrado/presentation/cubit/risk_cerrado_cubit.dart
./lib/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart
./lib/firebase_options.dart
./lib/main.dart
```

## 3. Commits Recentes em `lib/` e `pubspec.yaml`

```text
4d8ec48 feat: implement multiplatform Flutter app, adaptive mobile UX, and data consistency
23dbc74 chore: bootstrap flutter + openspec + antigravity
```

## 4. Estatística de Diferenças Recentes (working tree)

```text
 lib/app/app.dart                                   |  11 +-
 lib/core/config/env_config.dart                    |  24 +-
 lib/core/di/injection.config.dart                  |  15 +-
 lib/core/di/register_module.dart                   |   3 +-
 lib/core/error/failure.dart                        |   6 +-
 lib/core/network/api_health_service.dart           |  16 ++
 lib/core/network/dio_client.dart                   | 153 +++++++++++-
 lib/core/widgets/cnt_asset_logo.dart               |  46 +++-
 .../data/repositories/auth_repository_impl.dart    |  63 +++++
 .../auth/domain/entities/auth_session_entity.dart  |  33 ++-
 lib/features/auth/presentation/bloc/auth_bloc.dart |  51 +++-
 .../auth/presentation/bloc/auth_state.dart         |   3 +
 .../presentation/cubit/explore_cubit.dart          | 240 ++++++++++++++++--
 .../data/datasources/market_remote_datasource.dart | 108 ++++++++-
 .../market_news/data/models/live_quote_model.dart  | 268 +++++++++++++++++++++
 .../repositories/live_market_repository_impl.dart  | 155 ++----------
 .../market_quotes_repository_impl.dart             |  74 +++++-
 .../domain/entities/live_quote_entity.dart         | 247 ++++++++++++++++++-
 .../repositories/market_quotes_repository.dart     |  25 +-
 19 files changed, 1340 insertions(+), 201 deletions(-)
```

## 5. Alterações Não Commitadas no Working Tree

```text
 M lib/app/app.dart
 M lib/core/config/env_config.dart
 M lib/core/di/injection.config.dart
 M lib/core/di/register_module.dart
 M lib/core/error/failure.dart
 M lib/core/network/api_health_service.dart
 M lib/core/network/dio_client.dart
 M lib/core/widgets/cnt_asset_logo.dart
 M lib/features/auth/data/repositories/auth_repository_impl.dart
 M lib/features/auth/domain/entities/auth_session_entity.dart
 M lib/features/auth/presentation/bloc/auth_bloc.dart
 M lib/features/auth/presentation/bloc/auth_state.dart
 M lib/features/explore_fire_tax/presentation/cubit/explore_cubit.dart
 M lib/features/market_news/data/datasources/market_remote_datasource.dart
 M lib/features/market_news/data/models/live_quote_model.dart
 M lib/features/market_news/data/repositories/live_market_repository_impl.dart
 M lib/features/market_news/data/repositories/market_quotes_repository_impl.dart
 M lib/features/market_news/domain/entities/live_quote_entity.dart
 M lib/features/market_news/domain/repositories/market_quotes_repository.dart
?? lib/core/network/cnt_auth_client.dart
```

## 6. Dependências Atuais (`pubspec.yaml`)

```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.1.0

  # The following adds the Cupertino Icons font to your application.
  # Use with the CupertinoIcons class for iOS style icons.
  cupertino_icons: ^1.0.8
  flutter_bloc: ^9.1.4
  bloc_concurrency: ^0.3.2
  equatable: ^2.1.0
  go_router: ^18.2.1
  get_it: ^9.3.0
  injectable: ^3.0.0
  dio: ^5.11.1
  firebase_core: ^5.3.0
  firebase_auth: ^7.2.0
  google_sign_in: ^7.2.0
  cloud_firestore: ^7.3.0
  shared_preferences: ^2.5.6
  fl_chart: ^1.3.2
  google_fonts: ^9.0.0
  intl: ^0.20.3
  file_picker: ^13.6.3
  excel: ^4.0.6
  csv: ^8.1.0
  share_plus: ^13.3.1
  lucide_icons_flutter: ^4.0.5
  syncfusion_flutter_charts: ^36.1.28
  webview_flutter: ^4.14.1
  web: ^1.1.2
  flutter_svg: ^2.6.0
  url_launcher: ^6.3.3

```

