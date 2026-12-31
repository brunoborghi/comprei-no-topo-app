# Tarefas: Recargas e configuração pela plataforma (app)

Ler `levantamento.md`, `proposal.md` e `design.md` desta pasta e `recargas-e-configuracao/design.md` em `comprei-no-topo-api`. As tarefas da API estão lá. Cada onda é um PR. Antes de começar: `git fetch origin` e ramo novo a partir de `origin/main`.

Aceite comum: o bloco "Validação" de `design.md`.

## 0. Onda 0 · Fundação (sozinha, depois da Onda 0 da API publicada)

Não muda comportamento: `RemoteSettings.defaults` tem os valores de hoje.

- [x] 0.1 D0.1: `openapi.yaml` e `firestore-contract.json`; captura e SHA-256.
- [x] 0.2 Testes e código de D0.2: `RemoteSettings` (padrão por chave, valor inválido, chave desconhecida), `MarketKind.of`, `MarketSessions` e a regra de reserva.
- [x] 0.3 Testes e código de `settings_api.dart` e `SettingsCubit`: leitura após a entrada, a cada 300 s, na volta do segundo plano, no `nextChangeAt`, `304`, falha e troca de conta.
- [x] 0.4 Registro na DI e provimento em `lib/app/app.dart`.
- [x] 0.5 D0.3: faixa padrão de fonte única.
- [x] 0.6 D0.4: entidades, repositório, datasource e casos de uso da administração, com testes de `409` e `422`.
- [x] 0.7 Aceite comum.

## 1. Onda 1 · Quatro PRs em paralelo (depois da Onda 0)

### 1A · Recarga por mercado

- [x] 1A.1 Testes de D1A.1 e D1A.2 com `fakeAsync`: aberto, fechado, abertura, carteira mista.
- [x] 1A.2 Testes de D1A.3 a D1A.5: um pedido, faixa reaproveitando a carteira, índice sem resposta.
- [x] 1A.3 Testes de D1A.6 a D1A.9: seletor por classe, cartões, rótulo de `^BVSP`, puxar na Web.
- [x] 1A.4 Código. Trocar os padrões de `b3Refresh`, `usRefresh`, `continuousRefresh`, `cardsRefresh` e `closedRefresh`, passando a ler as chaves `refresh.*`.
- [x] 1A.5 Widgetbook: cartão de índice sem dado, que a história de `CntQuoteTile` já mostra. Aceite comum.

### 1B · Guarda de leitura e cargas por aba

- [ ] 1B.1 Testes de D1B.1 a D1B.4: guarda, prazo por leitura, pedido em voo com dois leitores, `fresh`, troca de conta.
- [ ] 1B.2 Testes de D1B.5: Panorama por aba.
- [ ] 1B.3 D1B.6: medir as páginas de notícias e agenda e registrar em `validacao.md`; aplicar a carga sob demanda se passar de 2.
- [ ] 1B.4 Testes de D1B.7: Explorar pelo buscador, com `profile` só para o que faltar.
- [ ] 1B.5 Código. Trocar os padrões dos seis `keep*`, passando a ler `clientCache.*`.
- [ ] 1B.6 Aceite comum.

### 1C · Administração

Consumo depende da 1B da API. Acesso depende da 1E da API. As abas entram mesmo antes disso e mostram o que a API devolver.

- [ ] 1C.1 Testes de bloc: `AdminSettingsBloc`, `AdminAccessCubit`, `AdminUsageCubit`, `AdminHistoryCubit`.
- [ ] 1C.2 Testes de widget de D1C.1 a D1C.4, incluindo acesso negado a investidor comum.
- [ ] 1C.3 Abas, painel de edição, barra de pendentes e revisão.
- [ ] 1C.4 Acesso, Consumo e Histórico.
- [ ] 1C.5 `admin_setting_labels.dart` com nome e ajuda de todas as chaves do catálogo, em termos de uso e sem jargão de código.
- [ ] 1C.6 Widgetbook de cada aba e estado. Aceite comum em 375, 1024 e 1440 px, nos dois temas.

### 1D · Chaves, listas e padrões financeiros

Depende da 1C e da 1D da API. A tarefa 1D.4 depende da 1E.3 da API.

- [x] 1D.1 Testes e código de D1D.1.
- [ ] 1D.2 Testes e código de D1D.2. Valores e leitura prontos; falta a ligação nos arquivos da 1A e da 1B (ver "Como ficou" na seção 1D do design).
- [x] 1D.3 Testes e código de D1D.3.
- [x] 1D.4 Testes e código de D1D.4, depois de ler a medição da API.
- [x] 1D.5 Widgetbook dos estados novos. Aceite comum em 375, 1024 e 1440 px, nos dois temas.

## 2. Onda 2 · Fecho (sozinha, depois de todas as 1)

- [ ] 2.1 Apagar constantes sem uso e a regra local duplicada.
- [ ] 2.2 `docs/arquitetura-e-design.md`.
- [ ] 2.3 `validacao.md`: contagem de pedidos em 10 minutos, antes e depois, pregão aberto e fechado.
- [ ] 2.4 `openspec validate recargas-e-configuracao --strict` e arquivar.
