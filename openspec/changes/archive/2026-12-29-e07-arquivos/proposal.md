# E07 · IA, Importação e Exportação

Separar seleção, leitura, preparação e entrega de arquivos. Manter na apresentação o progresso e a revisão por eventos. Cancelar operações obsoletas na troca de arquivo, encerramento e troca de sessão, preservando a interrupção entre lotes e a consulta do progresso para retomada.

Provar cancelamento no transporte da IA, isolamento dos titulares, exportação nos cinco formatos e gravação do backup de exclusão. Preservar os contratos da API, as colunas, os exemplos e as regras de confirmação. Validação local com dados sintéticos.

## Critérios e evidências locais

- [Transporte](../../../../test/features/ai_import_export/ai_cancellation_test.dart) cancela a leitura de progresso, a prévia de IA e a solicitação anterior do mesmo tipo. Ativo e boletim não se interrompem entre si. Os testes interceptam o Dio sem chamar o provedor.
- [Leitura e entrega](../../../../test/features/ai_import_export/transfer_files_test.dart) cobrem fluxo interrompido, vazio, erro, cinco formatos, entrega única, falha e falta de recibo. O arquivo é preparado antes do compartilhamento. A gravação do backup conserva os bytes UTF-8.
- [Jornadas](../../../../test/features/ai_import_export/transfer_journey_test.dart) cobrem seleção tardia, revisão local sem gravação, encerramento, troca de conta, descarte de respostas e dispensa do salvamento. Os diálogos do dispositivo são simulados.
- [Confirmação](../../../../test/features/ai_import_export/universal_batch_import_test.dart) mantém o progresso e a retomada em lotes. O pedido de parada impede o envio seguinte. Um lote já enviado pode ser confirmado pelo servidor.

A preparação da carteira usa `compute` em plataformas nativas. No Web, o cálculo síncrono ocupa a mesma fila de eventos. Cancelar bloqueia os próximos passos assim que o evento é processado. A aplicação não encerra diálogos externos nem desfaz gravações que já entregou ao sistema. No download Web sem recibo, a tela orienta a conferir o destino.

## Reprodução

Na raiz do Flutter, com dependências instaladas, execute as verificações da [arquitetura](../../../../docs/arquitetura-e-design.md#ia-importação-e-exportação).

```powershell
node tool/architecture/check.cjs
flutter analyze --no-pub
flutter test --no-pub test/features/ai_import_export test/features/ux_phase_1_surfaces_test.dart test/features/ux_phase_1_command_transfer_test.dart test/features/auth/presentation/widgets/account_a11y_menu_test.dart test/features/layout/news_selic_raiox_drawer_test.dart test/features/layout/kpi_list_alignment_test.dart test/features/portfolio_assets_dividends_depth_test.dart test/features/market_news_focus_treasury_calendar_test.dart test/features/assets/security_raiox_bff_profiles_test.dart test/features/onda2_portfolio_api_reset_and_admin_test.dart test/features/market_news/market_concurrency_test.dart test/features/explore_fire_tax/explore_transport_test.dart test/core/network/auth_and_market_reconciliation_test.dart
flutter test --no-pub --exclude-tags integration
flutter build web --release --no-pub
```

A [validação dos contratos](../../../../tool/contracts/README.md) usa dados sintéticos. Esta entrega local não altera rotas, banco, permissões ou produção.
