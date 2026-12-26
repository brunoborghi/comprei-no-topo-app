# Contrato do Flutter · E03

O arquivo `contracts.runtime.json` é a captura revisada da API candidata. `published.json` guarda versão, caminhos e schemas publicados em 26/12/2026, sem os endereços variáveis dos servidores. O aplicativo de referência é o Flutter `d22897c`, publicado no Render como `ab4f184`. O inventário cobre a API .NET e os clientes Flutter Web, Android e iOS. Os agendamentos usam OIDC próprio e estão fora da sessão do investidor. Ver `openspec/changes/stage-2-01-contracts/contratos.csv` e `campos.csv`.

## Retirada de operações manuais

A referência publicada original permanece congelada. O comparador exige `410 Gone` sem corpo nas quatro operações v1 retiradas, política `AdminInvestor` também no alias de ingestão e nenhum consumidor Flutter das cinco operações. O diagnóstico autorizado e os dados históricos permanecem. A coleção de confirmações é histórica e saiu da lista de referências ativas do servidor. A E03 preserva os recibos. A referência OpenSpec do app contém os dois caminhos de leitura do status de arquivos.

## Verificação local

Executar da raiz com Node 22, js-yaml 5.6.1 resolvível no NODE_PATH e Flutter 3.50.3. O modo padrão roda em checkout isolado. O modo `--api` também compara os dois projetos irmãos ou recebe o caminho da captura do CI como argumento seguinte.

```powershell
node tool/architecture/check.cjs
node tool/contracts/check.cjs
node tool/contracts/check.cjs --api
node --test tool/contracts/check.test.cjs
flutter analyze
flutter test --exclude-tags integration --file-reporter json:build/unit.json
flutter test --tags integration --file-reporter json:build/integration.json test/features/e01_contract_test.dart test/features/stage23_acceptance_test.dart
node tool/contracts/check-reports.cjs build/unit.json build/integration.json
```

O teste de integração usa os exemplos sintéticos revisados em `test/fixtures/e01`. Para testar uma nova captura, copiar `23-http.json`, `23-restore-2.json` e `23-restore-4.json` gerados pela suíte Recovery para `build` e acrescentar `--dart-define=ACCEPTANCE_23=true --dart-define=ACCEPTANCE_BACKUP=true`. O arquivo `financial.json` é produzido por FinancialContractTests da API. Usar somente exemplos sintéticos.

## Revisão conjunta

Para uma mudança intencional, comparar a resposta real com a anterior antes de alterar o OpenSpec. Conferir as mesmas políticas nos aliases e não gerar cliente de investidor para o agendador. Manter a captura idêntica à da API e revisar o SHA-256 com finais LF em `tool/architecture/runtime.sha256`. O verificador de fronteiras rejeita novas dependências e exige que itens removidos saiam do inventário.

O comando `node tool/contracts/check.cjs --candidate tool/contracts/published.json` requer somente a API irmã. Grava a proposta em `build`. Comparar o JSON e os CSVs com as versões aceitas antes de promover qualquer arquivo. Referências capturadas em publicação posterior devem incluir a revisão e passar por nova análise de compatibilidade. O CI não regrava hashes nem inventários.
