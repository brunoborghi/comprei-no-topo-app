# Tasks: Pendências da carteira (app)

Ler `proposal.md` e `design.md` desta pasta antes de começar. As tarefas 1.1 a 2.6 e a 2.12 são da API e estão na mudança de mesmo nome em `comprei-no-topo-api`. A numeração foi mantida. Nenhum ticker, saldo ou valor do titular entra em arquivo versionado.

Aceite comum do app: `flutter analyze` com 0 problemas, `flutter test` 100% verde, `node tool/architecture/check.cjs` e `node tool/contracts/check.cjs`.

## 2. Onda 2 · Pendências honestas

Depende da Onda 2 da API publicada.

- [x] 2.7 App: `ReturnReport` e os modelos leem `incomeBook.unresolved`, `rightsTotal` e `evidence`, tolerando a ausência dos três. `evidence` é lido nos meses das duas séries; o `openapi.yaml` ainda não o descreve (tarefa 2.5 da API).
- [x] 2.8 App: `PortfolioIssues` conforme D2.5, com testes de unidade para os 90 dias, para a resposta sem `unresolved` e para o atraso de um dia útil.
- [x] 2.9 App: textos dos códigos novos em `return_reasons.dart` e do item "Confira o pagamento de proventos"; conferir no Widgetbook os dois grupos da tela.
- [x] 2.10 Aceite comum do app. As imagens de referência valem no CI Linux: no Windows, falham as mesmas 92 da `main`.
- [ ] 2.11 Depois de publicado e com o pedido do titular: conferir a tela Pendências em produção, junto com a 2.12 da API.
