# Tarefas

Ler `proposal.md`, `api.md` e `design.md` antes de começar. Cada onda é um PR. Exemplos e testes só com dados sintéticos: nenhum saldo, CPF, e-mail ou extrato real.

Aceite comum: `flutter analyze` sem avisos, `flutter test` verde, `node tool/architecture/check.cjs`, `node tool/contracts/check.cjs`, `node --test tool/contracts/check.test.cjs`, `node tool/design/literals_check.cjs` e `openspec validate previdencia-renda-fixa-e-sinais-twr --strict`.

## 0. Tolerância aos valores novos (esta entrega)

- [x] 0.1 `Amortização` como tipo próprio em `portfolio_enums.dart`, com efeito em `portfolio_valuation_service.dart` e sem efeito em `dividends_analytics_service.dart`.
- [x] 0.2 `Amortização` na importação (D2): decisão da pessoa em renda fixa, fora do lote nas demais, em `import_deduplication_service.dart`, `investidor10_preset_detector.dart` e `smart_import_bloc.dart`.
- [x] 0.3 Testes de tolerância: sinais do TWR, `planQuotes` e `planMigrations` em `deletedCounts`, contrato de renda fixa no JSON do produto.
- [x] 0.4 Captura, inventário e SHA-256 iguais aos da API `f4007ee`.
- [x] 0.5 Testes de tolerância: `liquidityNotices`, nomes neutros e `503` de identidade e de disputa. Texto próprio para a recusa de amortização.

## 1. Contrato

- [ ] 1.1 Levar as dúvidas 1, 2, 6 e 14 de `design.md` à API e ajustar `api.md` se a captura mudar.
- [ ] 1.2 `openapi.yaml`: seções 1 a 8 de `api.md`. Feitas a 1, a 2 e as respostas da 8 para as rotas de extrato, com o esquema `AddTransactionRequest`. Faltam as seções 3, 5, 6 e 7 e o `requestBody` de `POST /transactions`.
- [ ] 1.3 `firestore-contract.json`: seção 4 de `api.md`.
- [x] 1.4 (rotas de extrato; repetir a cada seção nova da 1.2) Regenerar o inventário com `--candidate`, revisar `campos.csv` e `contratos.csv` e trocar, em `check.test.cjs`, a exigência de "lacuna YAML app". Atualizar `tool/contracts/README.md`.

## 2. Domínio e dados (sem tela nova)

- [ ] 2.1 Produto: D3 em entidade, modelo, `_parseCustomProduct`, `saveCustomProduct`, cache local e backup JSON. Testar ida e volta e o pedido idêntico ao atual sem os campos.
- [ ] 2.2 Textos dos cinco sinais (D5) em `return_reasons.dart`.
- [x] 2.3 `pricingLabel`, `pricedByQuote` e `canSuggestQuote` (D5), com teste de `plan_quote`, `bank_statement` e `missing_quote`.
- [ ] 2.4 `portfolio_issues.dart`: `missing_quote` e a cota antiga pedem o extrato do plano (feito); `curve_excess_redemption` pede a conferência do resgate, como `rdb_excess_redemption`; `curve_conflict` pede a conferência dos contratos.
- [x] 2.5 Extrato: entidades em `portfolio/domain`, repositório e datasource com prévia, gravação e reversão. Testar 200, só `receipt`, as duas formas de 409, 400, 404, 410, 428, 503 e troca de titular durante a resposta.
- [ ] 2.6 Avaliar um tipo `desconhecido` em `TransactionType`, para o próximo valor novo não virar `Compra`.
- [ ] 2.7 Importação: com `payments` lido na 2.1, marcar a amortização de contrato `amortizacao` como nova e pronta, e as demais como conflito. Considerar a compra do mesmo arquivo.
- [ ] 2.8 Nomes neutros (D6) em `management_report_model.dart` e `portfolio_risk_metrics.dart`, com teste de cada par: só o antigo, só o neutro e os dois.
- [ ] 2.9 `liquidityNotices` e `fixedIncome.payments` em entidade e leitura, tolerando ausência e motivo desconhecido.

## 3. Telas de renda fixa

- [ ] 3.1 Cadastro de produto (`custom_products_overlay.dart`): vencimento, liquidez, pagamentos e IOF, com validação antes do envio. Depende das dúvidas 5 e 7.
- [ ] 3.2 Lançamento (`quick_composer_sheet.dart`): `Amortização` só em renda fixa com contrato `amortizacao`.
- [ ] 3.3 Raio-X: contrato do título, com vencimento, estado vencido, aviso de liquidez (D7) e pagamentos com IR e IOF estimados.
- [ ] 3.4 Extrato de movimentações: `Amortização` com nome próprio, fora de proventos e de compras.
- [ ] 3.5 Relatório fiscal: principal, rendimento e imposto estimado de `payment`, com a marca de estimativa.

## 4. Telas de previdência por cotas

- [x] 4.1 Entrada do PDF em Importar (`smart_import_tab.dart`) e no Raio-X do plano, em folha própria (`plan_statement_sheet.dart`), separada da planilha: até 5 MB, com estados de leitura, erro e arquivo não reconhecido.
- [x] 4.2 Prévia: meses, lançamentos novos, já gravados e em conflito, cotas e avisos por mês.
- [x] 4.3 Gravação com revisão, repetição segura e recarga da carteira.
- [x] 4.4 Migração com a confirmação de D4 e a oferta de exportar a carteira antes.
- [x] 4.5 Reversão, só no aparelho que migrou. Reverter de outro aparelho depende da dúvida 3.
- [x] 4.6 Raio-X do plano: cotas, valor e data da cota, aviso de cota antiga (`estimatedAfter`) e sem lançamento comum.
- [ ] 4.7 Zerar carteira: cotas e cópias de migração na lista do que foi apagado.
- [ ] 4.8 Imagens de referência, teclado, valores ocultos, dois temas e três larguras. Feitos por teste os valores ocultos, os dois temas e seis larguras. Faltam teclado e leitor de tela, e a conferência em aparelho.
