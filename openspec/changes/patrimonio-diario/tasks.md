# Tarefas: Patrimônio diário

Aceite comum da API: `dotnet format CompreiNoTopo.sln --verify-no-changes --no-restore`, `node tools/architecture/check.cjs`, build Release `--no-incremental` e testes unitários.
Aceite comum do app: `flutter analyze` com 0 problemas, `flutter test` verde, `node tool/contracts/check.cjs`, `node tool/architecture/check.cjs` e `node tool/design/literals_check.cjs` sem aumento.

## 1. Onda 1 · API

- [ ] 1.1 Testes de D1.1 e `Days` em `DailyTwr`: saldo, fluxo, `estimated`, `adjusted`, dia sem pregão e o invariante com o fechamento do mês.
- [ ] 1.2 Testes de D1.2 e indicadores: maior patrimônio, queda máxima pelo índice de retorno, trecho interrompido por mês bloqueado, distância do pico.
- [ ] 1.3 D1.3: documento `consolidated/wealthDaily` na transação de publicação, limite de 400 KB e `wealthDailyUnavailable`.
- [ ] 1.4 D1.4: rota `GET /api/v1/portfolio/wealth-daily`, com testes de período, revisão, ausência do documento e titular.
- [ ] 1.5 Contrato: captura da API, `openapi.yaml` e `firestore-contract.json` no app.
- [ ] 1.6 Aceite comum da API.

## 2. Onda 2 · App

- [ ] 2.1 Testes e D2.1: entidade, DTO, repositório e carga preguiçosa por período e revisão.
- [ ] 2.2 Testes de widget e D2.2: períodos, alfinete, trecho estimado, marcador de ajuste, `Semantics`; história no Widgetbook e imagens de referência.
- [ ] 2.3 Testes e D2.3: cartões de maior patrimônio, distância do pico e queda máxima; termo em `CntTerm`.
- [ ] 2.4 D2.4: estados de carga, erro e indisponível.
- [ ] 2.5 Conferir "Valores ocultos", os dois temas e as três larguras.
- [ ] 2.6 Aceite comum do app.
- [ ] 2.7 Depois de publicado e com o pedido do titular: validação de `design.md` em `validacao.md`.
