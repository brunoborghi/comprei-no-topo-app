# Desenho

Leia antes: `AGENTS.md`, `docs/arquitetura-e-design.md` (seções "Consumidores da Carteira", "Apresentações independentes" e "Design e acessibilidade") e `tool/contracts/README.md`.

## 1. Onde fica

```text
lib/features/journey/
├── domain/
│   ├── entities/      journey_pin.dart, journey_year.dart, journey_input.dart
│   ├── services/      journey_engine.dart, journey_year_summary.dart
│   └── usecases/      build_journey.dart
└── presentation/
    ├── bloc/          journey_bloc.dart (+ event, state)
    ├── pages/         journey_page.dart
    └── widgets/       journey_year_cards.dart, journey_pin_tile.dart, journey_share_card.dart
```

Não há camada `data` nesta mudança: nada é lido da rede nem gravado.

Dependências permitidas: `journey` pode importar o **domínio** de `portfolio` e de `dividends`, `lib/shared/portfolio` e `lib/core`. Nenhuma funcionalidade importa `journey`; só `lib/app` e a DI. Rode `node tool/architecture/check.cjs` e mantenha `tool/architecture/baseline.json` vazio.

A página observa a carteira por `PortfolioFeed` (`lib/shared/portfolio/portfolio_feed.dart`), selecionando só os campos de `PortfolioView` que alimentam `JourneyInput`. Não cria outro BLoC de carteira, consulta, timer ou cache. O `JourneyBloc` recebe a leitura por evento, como o `DividendsLedgerBloc` (`lib/features/dividends/presentation/bloc/dividends_ledger_bloc.dart`), e é criado e encerrado pela página. Troca de titular reinicia o estado.

## 2. Entidades

```dart
enum JourneyGroup { tops, marks, habits }

enum JourneyKind {
  start(JourneyGroup.marks),
  firstIncome(JourneyGroup.marks),
  wealthSummit(JourneyGroup.tops),
  incomeRecord(JourneyGroup.marks),
  anniversary(JourneyGroup.marks);
  // As próximas mudanças acrescentam valores. Não renomear os existentes.
}

final class JourneyPin extends Equatable {
  final String id;        // estável entre leituras, sem valor nem dado pessoal
  final JourneyKind kind;
  final DateTime date;    // dia em UTC
  final String? ticker;
  final double? pct;      // percentual, sempre visível
  final double? amountBrl; // dinheiro, sempre mascarável
  final int? count;       // meses, anos ou vezes
}

final class JourneyInput extends Equatable {
  final List<PortfolioTransactionEntity> transactions;
  final List<MonthBalance> balances;      // WealthHistory.ofSnapshot
  final List<({String month, double total})> incomeMonths; // dividendsSummary.monthlySeries
  final List<IncomeEntry> incomeEntries;  // dividendsSummary.entries, só recebidos
  final bool complete;                    // coverage.complete da leitura
  final DateTime now;                     // injetado, nunca DateTime.now() no motor
}
```

`JourneyInput` é montado na apresentação a partir de `PortfolioView`. O motor não conhece `PortfolioSnapshot`.

O texto do marco **não** fica na entidade. A apresentação escolhe a frase por `kind` e pela voz (seção 6).

## 3. Regras do motor (`JourneyEngine.pins(JourneyInput)`)

Função pura, determinística, saída ordenada por `date` e, no empate, pela ordem do enum.

| `kind` | Quando existe | `date` | `id` | Dados |
|---|---|---|---|---|
| `start` | há ao menos uma transação `TransactionType.compra` com data válida | data da primeira compra | `start` | |
| `firstIncome` | há ao menos um provento recebido | data do primeiro pagamento | `first-income` | `ticker` |
| `wealthSummit` | mês com `wealth` não nulo maior que o de todos os meses anteriores, a partir do 4º mês com saldo | fim do mês (`MonthBalance.date`) | `summit/<aaaa-mm>` | `count` = meses seguidos no topo |
| `incomeRecord` | mês com total de proventos > 0 maior que o de todos os meses anteriores, a partir do 7º mês desde o primeiro provento | último dia do mês | `income-record/<aaaa-mm>` | `amountBrl` |
| `anniversary` | cada ano completo desde `start`, com data ≤ `now` | `start` + n anos | `anniversary/<n>` | `count` = n |

Detalhes:

- **Topos seguidos viram um.** Uma sequência de meses consecutivos em que cada um é novo topo gera um só marco, no último mês da sequência, com `count` igual ao tamanho dela.
- **Nulo é lacuna, não zero.** Mês com `wealth` nulo é ignorado e não quebra nem cria sequência. O mês corrente só entra se `WealthHistory` o entregou.
- **Provento recebido** segue o mesmo critério de situação de `MagicNumberService.receivedLast12m` (`lib/features/explore_fire_tax/domain/services/magic_number_service.dart`). Extraia esse conjunto de situações para um ponto único em `dividends/domain` em vez de copiá-lo.
- **Leitura incompleta** (`complete == false`): o motor devolve lista vazia e o estado da página é "histórico parcial". Não há "primeiro" nem "recorde" sem a história inteira.
- **29 de fevereiro** no aniversário: usar 28 de fevereiro nos anos não bissextos.

## 4. Retrospectiva (`summarizeYear(input, pins, year)` → `JourneyYear`)

| Campo | Conta | Na tela |
|---|---|---|
| `contributionMonths` / `monthsElapsed` | meses do ano com `contribution > 0`; meses do ano até `now` | "9 de 12 meses com aporte" |
| `contributionsBrl` | soma de `contribution` do ano | dinheiro, mascarável |
| `purchases` | número de compras no ano | contagem |
| `mostBought` | ticker com mais compras no ano; empate, ordem alfabética | ticker e contagem |
| `incomeBrl` | soma dos proventos recebidos no ano | dinheiro, mascarável |
| `incomeGrowthPct` | `incomeBrl` contra o ano anterior; nulo se o anterior for zero ou não existir | percentual |
| `bestIncomeMonth` | mês do ano com maior total | nome do mês |
| `topPayer` e `topPayerSharePct` | ticker com maior soma no ano e a parte dele no total | ticker e percentual |
| `summitMonths` | meses do ano que foram novo topo, antes de juntar sequências | contagem |
| `fromSummitPct` | no último mês do ano com saldo, distância para o maior saldo até ele; zero quando é o topo | percentual |
| `pins` | marcos com `date` no ano | lista |

Anos disponíveis: do ano de `start` ao ano de `now`. Ano inicial: o corrente; em janeiro, o anterior. Ano sem nenhuma transação nem saldo não aparece no seletor.

Rentabilidade do ano: **não recalcular.** Se a leitura da carteira já entrega o retorno do ano civil escolhido (mesma fonte que a Visão geral usa), mostrar; caso contrário, o cartão não existe. Não derivar de saldo e aporte.

## 5. Página

Destino novo em `lib/core/navigation/app_destination.dart`:

- `id: 'travessia'`, `path: '/travessia'`, `label: 'Travessia'`, `mobileLabel: 'Travessia'`, `subtitle: 'Marcos e retrospectiva'`, `searchTerms: ['Retrospectiva', 'Marcos', 'Conquistas', 'Jornada']`.
- Grupo: o mesmo de Independência. Ícone Lucide: `LucideIcons.milestone`; se não existir no pacote, `LucideIcons.flag`.
- `isMobilePrimary: false` e entrada em `mobileOverflow`.
- `StatefulShellBranch` no **mesmo índice** do enum em `lib/app/router/app_router.dart`.
- Atualizar as contagens em `test/widget_test.dart` e as asserções de `mobileOverflow` em `test/features/admin/admin_panel_and_personal_actions_test.dart` e `test/features/dividends/robust_dividends_and_admin_menu_test.dart`.

Composição, de cima para baixo:

1. Título de página "Travessia" (display) e o seletor de ano, com `CntSegmentedTabs`; acima de 5 anos, o seletor rola na horizontal.
2. **Retrospectiva**: grade de cartões `CntSectionCard`, um número por cartão, nesta ordem: aportes (meses), proventos do ano, crescimento dos proventos, maior pagador, mais comprado, topos do ano, distância do topo. 1 coluna abaixo de 768 px, 2 até 1199 px, 3 a partir de 1200 px. Cartão sem dado não aparece.
3. **Marcos** do ano: `ListView.builder` ou equivalente em sliver, mais recente primeiro. Cada linha: data, título, complemento. Ícone do tipo por `CntIcon`.
4. Ação "Compartilhar" no cabeçalho da Retrospectiva.

Estados: carregando (esqueleto dos cartões), carteira vazia (`CntEmptyPortfolioState`, com a ação de registrar), histórico parcial (aviso e a ação "Tentar de novo" por `PortfolioRefresh`), erro da carteira (o estado de leitura compartilhado, `lib/shared/portfolio/portfolio_read_status.dart`), ano sem marcos (os cartões e uma linha "Nenhum marco neste ano").

Regras visuais: só componentes Cnt, tokens do tema, `context.cntText`, números tabulares, zero literal novo (`node tool/design/literals_check.cjs`). Nada de animação comemorativa, confete ou modal. Nenhum componente novo em `lib/core/widgets`; se um for inevitável, ele ganha história e imagens de referência (`node tool/design/catalog_check.cjs`).

Valores ocultos: dinheiro por `CntAmount` ou `CntMaskedValue`. Percentuais, contagens, meses e tickers ficam visíveis.

Acessibilidade: cada cartão tem `Semantics` com a frase inteira ("Em 2026 você aportou em 9 de 12 meses"). Com valores ocultos, a frase não traz reais. Foco por teclado na ordem visual.

## 6. Textos (`lib/core/copy/cnt_voice.dart`)

Acrescentar a `CntVoiceCopy` um método por tipo. Seco é o padrão; descontraído só com `playful`.

| Marco | Seco | Descontraído |
|---|---|---|
| `start` | Primeira compra | Onde tudo começou. Provavelmente no topo |
| `firstIncome` | Primeiro provento recebido | O primeiro pingou. Guarde o comprovante |
| `wealthSummit` (1 mês) | Novo topo do patrimônio | Novo topo. Desta vez ele é seu |
| `wealthSummit` (n meses) | n meses seguidos de novo topo | n meses seguidos no topo. Não se acostume |
| `incomeRecord` | Mês recorde de proventos | Recorde de proventos. O boleto agradece |
| `anniversary` | n anos investindo | n anos. E ainda aqui |
| Cartão de aportes, 12 de 12 | Aportes em todos os meses | Doze de doze. Nem a academia viu isso |
| Ano sem marcos | Nenhum marco neste ano | Ano calmo. Acontece |

`wealthSummit` de 1 mês reaproveita `newSummit`, que já existe. Os textos descontraídos desta tabela são ponto de partida: o executor pode ajustar a redação, desde que cada texto continue verdadeiro com os valores ocultos e não cite valor em reais.

## 7. Compartilhar

Cartão fixo de 1080 × 1350 px, tema grafite nos dois temas (como o painel da marca), desenhado fora da tela em um `RepaintBoundary` e exportado em PNG. Conteúdo: "Travessia <ano>", meses com aporte, crescimento dos proventos em percentual, topos do ano, anos investindo e a marca. **Sem reais, sem quantidades e sem tickers**, independentemente do modo de privacidade.

A entrega do arquivo usa o contrato de arquivos que já existe (`lib/features/ai_import_export/domain/repositories/transfer_files.dart`), fornecido pela composição em `lib/app`. A página não chama plugin. Cancelar o compartilhamento não é erro.

Se o contrato de arquivos não puder ser reutilizado sem importar apresentação de outra funcionalidade, a ação de compartilhar sai desta mudança e fica registrada em Desvios; o restante segue.

## 8. Fora desta mudança

Topos por ativo e velas (`travessia-2`), trilha da renda (`travessia-3`), hábitos e qualquer gravação (`travessia-4`), IA (`travessia-5`), mudança na Visão geral, no Raio-X ou em `showCntMoment`.
