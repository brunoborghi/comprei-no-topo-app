# E07 · Proventos e extrato

Separar a apuração, a interpretação de cobertura e a coordenação assíncrona. Manter as regras de elegibilidade, consolidação, conciliação, direitos e estornos. Distinguir recebido, previsão e ausência de cobertura. Comparar linhas, datas e totais da mesma revisão.

Validar também a troca de titular, respostas tardias, lotes parciais, nova tentativa e fechamento. Preservar o histórico paginado, os limites das consultas e a recusa de exportação parcial. Nenhuma alteração de contrato, coleta, cálculo fiscal, permissão ou publicação.

## Entrega local em 27/12/2026

Ver [regras de Proventos](../../../../docs/arquitetura-e-design.md#proventos-e-extrato). A apuração saiu do Cubit. O BLoC substitui a carga anterior, mantém os filtros da mesma sessão e expõe o relatório e a cobertura no estado. A tela e o Widgetbook usam os mesmos estados de cobertura.

| Prova sintética | Comportamento verificado |
|---|---|
| [Apuração e revisão](../../../../test/features/dividends/domain/services/dividend_ledger_service_test.dart) | A venda na data de direito afeta a quantidade. A compra posterior não afeta o pagamento. Na revisão 7, o crédito de 10 e o estorno de 3 deixam 7 recebidos e 4 previstos. A evidência da revisão 8 é recusada. |
| [Concorrência dos lotes](../../../../test/features/dividends/presentation/bloc/dividends_ledger_bloc_test.dart) | Contas com os mesmos tickers não compartilham cargas. Trocar a posição e a data da mesma conta durante a espera usa a última leitura. Um evento de outro ticker não gera renda. Sucesso vazio limpa o lote. Falha parcial permite nova tentativa. |
| [Tela e sessão](../../../../test/features/portfolio_assets_dividends_depth_test.dart) | A cobertura muda com a leitura. O filtro permanece entre revisões e é limpo na troca de titular. O BLoC anterior é encerrado. |
| [Extrato](../../../../test/features/dividends/ledger_bloc_test.dart) e [CSV](../../../../test/features/stage23_acceptance_test.dart) | Impedir exportação parcial e conferir a equivalência de duas páginas com o arquivo integral da mesma consulta. |

## Reprodução local

```powershell
node tool/architecture/check.cjs
flutter analyze --no-pub
flutter test --no-pub test/features/dividends test/ledger_panel_test.dart test/features/portfolio_assets_dividends_depth_test.dart test/features/market_news/independent_market_loading_test.dart
flutter test --no-pub --exclude-tags integration
flutter test --no-pub --tags integration test/features/e01_contract_test.dart test/features/stage23_acceptance_test.dart
flutter build web --release --no-pub
```

Para repetir o CSV com a API local, gerar `ledger-pages.json` na suíte `Operations` com o emulador e copiá-lo para `build/`. Repetir o teste de integração com `--dart-define=ACCEPTANCE_LEDGER=true`. A [rotina de contratos](../../../../tool/contracts/README.md) descreve as demais entradas.

## Verificação

Passaram os 199 testes focados incluídos nos 1.478 testes regulares do Flutter. Os oito testes de integração passaram com as entradas versionadas e novamente com as entradas sintéticas da API, incluindo o novo extrato em duas páginas. A API permaneceu na mesma revisão e passou em 487 testes fora de Integration e 16 integrações de Operations no emulador. A nova captura manteve 86 rotas e 58 operações públicas. Os dois inventários de arquitetura permanecem zerados.

Análise Flutter limpa, injeção regenerada sem diferença e compilação Web em JavaScript aprovada. A DI ainda avisa sobre a interface de inteligência de mercado de Explorar. A verificação opcional de WebAssembly aponta os dois avisos anteriores de `image 4.3.0`. No Chrome, os 12 testes de apuração e concorrência passaram em JavaScript com a cópia temporária do executor descrita na [etapa de Ativos](../2026-12-29-e07-ativos/proposal.md#resultado). Não houve alteração do SDK, envio ao remoto nem publicação.
