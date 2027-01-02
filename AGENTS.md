# AGENTS.md — Comprei no Topo (Flutter Multiplatform)

> **Constituição de Engenharia para o Google Antigravity.**
> Este arquivo define a arquitetura, os contratos imutáveis e o protocolo OpenSpec do aplicativo **Comprei no Topo** em Flutter (Android, iOS e Web Responsivo desde a Onda 1).

---

## 1. Missão & Origem da Verdade (Spec-Driven Development)

O produto ativo usa a API .NET e o app Flutter em Web, Android e iOS. O protótipo React/Node foi retirado do escopo. As cópias do antigo protótipo e os procedimentos de sincronização são históricos. Não use esses arquivos como fonte, não execute sincronização reversa e não importe alterações de UI a partir deles.

A documentação começa em [docs/index.md](docs/index.md). Leia [Limites e dependências](docs/arquitetura/limites-e-dependencias.md), [Entregar uma mudança](docs/guias/entregar.md) e o [contrato da API](tool/contracts/README.md) antes de implementar. A [E10](docs/historico/e10.md) encerrou o congelamento em 27/12/2026. Novas funcionalidades preservam a fronteira da API e os controles do design system.

**Regra de Ouro:** Nunca implemente ou altere regras de negócio, schemas Firestore, rotas HTTP ou tokens visuais por adivinhação. A fonte de verdade é, em ordem de precedência:
1. `openspec/contracts/firestore-contract.json` (coleções, campos, limites e `databaseId` nomeado)
2. `openspec/contracts/openapi.yaml` (contratos HTTP 1:1 do backend **.NET 10 Cloud Run**)
3. `openspec/contracts/design-tokens.json` (contrato visual 5.1.0, gerado do tema Flutter: paleta, cores por papel, tipografia, medidas e movimento)
4. `openspec/specs/<capability>/spec.md` (requisitos do app, com cenários Given/When/Then, incluindo `auth-and-security`). O que a API cumpre está em `openspec/specs/` de `comprei-no-topo-api`
5. `openspec/flutter-baseline.md` e `openspec/flutter-overrides.md` (baseline real do Flutter e customizações Categoria A protegidas)
6. `openspec/changes/<change-id>/` (mudanças ativas do app). As da API ficam no repositório dela. Uma entrega que mexe nos dois tem uma mudança em cada um, com o mesmo nome: ver [project.md](openspec/project.md), seção 2

---

## 2. Stack Oficial Obrigatória (Dart / Flutter)

| Camada / Necessidade | Pacote / Padrão Oficial |
| :--- | :--- |
| SDK | Flutter 3.24+ / Dart 3.5+ (Null Safety estrito) |
| Estado & Fluxo | `flutter_bloc` (`Bloc` para eventos assíncronos/complexos; `Cubit` para estado simples de UI) |
| Igualdade / Imutabilidade | `equatable` ou `freezed` + `json_serializable` |
| Navegação | `go_router` com `StatefulShellRoute.indexedStack` (6 abas + sub-rotas responsivas) |
| Injeção de Dependência | `get_it` + `injectable` |
| Rede (`.NET 10` Cloud Run API) | `dio` (`^5.11.1`) em `core/network/dio_client.dart` + `cnt_auth_client.dart` com Bearer JWT Firebase, retry 1x em `401` e timeout (25s IA / 12s mercado) |
| Persistência & Auth | `firebase_core`, `firebase_auth`, `google_sign_in`, `cloud_firestore` (Login Gate obrigatório via `GET /api/auth/me`, sem modo visitante) |
| Cache / Preferências Locais | `shared_preferences` (tema, modo privacidade, ordenação) + cache offline nativo do Firestore |
| Gráficos Analíticos & SVG | `fl_chart` + `flutter_svg` (logos via `/api/market/logo/{ticker}` com header `Authorization: Bearer`) |
| Gráfico TradingView (Mercado ao Vivo) | **TradingView `lightweight-charts` v5.4.0 local** em `assets/charts/` via `webview_flutter` (Android/iOS) + `HtmlElementView` `srcdoc` (`package:web` na Web) |
| Importação / Exportação & Links | `file_picker`, `excel_community`, CSV local, `share_plus`, `url_launcher`, `web` |
| Tipografia & Ícones | Fontes embarcadas em `assets/fonts`, com estilos em cache em `CntTextStyles`: **`Bricolage Grotesque`** (display, a partir de `16px`; arquivo recortado de 239 KB, eixos `wght` 400–800, `wdth` 96–100, `opsz` 12–96) e **`IBM Plex Sans` + `FontFeature.tabularFigures()`** em todo o restante. `IBM Plex Mono` APENAS no badge `⌘K` e no eixo interno do TradingView. Sem `google_fonts` e sem busca de fonte em execução + `lucide_icons_flutter` |
| Widget da tela inicial (Android) | Kotlin em `android/app/src/main/kotlin/.../widget/`: `WorkManager`, sessão nativa do Firebase e `Canvas`. Ponte em `lib/app/home_widget_sync.dart`. Cores e medidas geradas por `node tool/design/widget_tokens.cjs --update` |
| Modo rua (rede e biometria) | `network_info_plus` 8 e `permission_handler` **12** (a 13 exige compilar contra o Android 37) para ler o Wi-Fi no Android. Biometria forte pelo canal próprio `comprei_no_topo/street`, com `androidx.biometric` 1.1.0. Sem `local_auth`. Ver `openspec/changes/modo-rua/design.md` |
| Internacionalização / Moeda | `intl` (`pt_BR`, `R$ #,##0.00`, `fontFeatures: [FontFeature.tabularFigures()]`) |
| Testes | `flutter_test`, `bloc_test`, `mocktail`. Contrato visual, paleta e literais: `design_tokens_publication_test.dart`, `palette_check_test.dart` e `tool/design/literals_check.cjs` |

---

## 3. Arquitetura: Clean Architecture (Feature-First)

```text
lib/
├── app/                         # MaterialApp.router, GoRouter, AppShell responsivo, BlocProviders globais
├── core/
│   ├── config/                  # EnvConfig (--dart-define API_BASE_URL, FIRESTORE_DATABASE_ID)
│   ├── di/                      # GetIt + Injectable setup
│   ├── error/                   # Failure (sealed class) e AppException
│   ├── network/                 # Dio client, interceptors, ApiHealthService
│   ├── theme/                   # CntColors, CntTextStyles (ThemeExtension), CntTheme, CntPalette, CntChartTheme e medidas (CntSpace, CntRadius, CntMotion...)
│   ├── utils/                   # Formatters BRL/USD/%, Calculadoras financeiras puras, Debouncer
│   └── widgets/                 # CntBrandMark, CntMaskedValue, CntSectionCard, CntSegmentedTabs, showCntRightDrawer, CntShell
└── features/
    ├── auth/                    # Google Sign-In, verificação /api/auth/me, sessão privada por titular
    ├── portfolio/               # Visão Geral, KPIs, Heatmap, Alocação, Performance
    ├── assets/                  # Lista, Detalhes, Modais CRUD, Curvas Customizadas (CDI/IPCA/Selic)
    ├── dividends/               # Proventos, Agenda, Extrato (Ledger), Progresso Renda Passiva
    ├── risk_cerrado/            # Diagrama do Cerrado, Volatilidade, Sharpe, Correlação, Rebalanceamento
    ├── market_news/             # Cotações live, TradingView v5 local, Buscador, Notícias, Focus BCB
    ├── insights/                # Bússola: achados, carta, perguntas, Espelho, E se, tese e painel de compra
    ├── journey/                 # Travessia: marcos da carteira, abas e retrospectiva do ano
    ├── street_mode/             # Modo rua: rede segura, estado do portão, biometria e pedidos com espera
    ├── explore_fire_tax/        # Explorar Mercado, Simulador FIRE, Calculadora IR (DARF / Isenções)
    └── ai_import_export/        # Análise IA (Ativo + Briefing), Importador IA (JSON/CSV/XLSX), Exportador
```

Cada feature segue rigorosamente 3 camadas internas:
```text
features/<feature>/
├── domain/
│   ├── entities/                # Dart puro (ZERO Flutter, ZERO Firebase, ZERO Dio)
│   ├── repositories/            # Interfaces abstratas retornando Result<T, Failure> ou Stream<T>
│   ├── services/                # Regras de cálculo puro (PM, IR, Cerrado, Curva CDI, Deduplicação)
│   └── usecases/                # Caso de uso único por operação (ex.: UpsertAssetUseCase)
├── data/
│   ├── models/                  # DTOs com fromFirestore/toFirestore e fromJson/toJson
│   ├── datasources/             # RemoteDataSource (Firestore / Dio) e LocalDataSource
│   └── repositories/            # Implementação das interfaces de domain + mapeamento de erros
└── presentation/
    ├── bloc/                    # Bloc/Cubit + Event + State (sealed classes / Equatable)
    ├── pages/                   # Páginas completas conectadas ao GoRouter
    └── widgets/                 # Componentes de UI reutilizáveis da feature
```

---

## 4. Invariantes Inegociáveis (Zero Desvio)

1. **Banco Firestore Nomeado:** Nunca usar `FirebaseFirestore.instance` padrão. Sempre instanciar via:
   ```dart
   FirebaseFirestore.instanceFor(
     app: Firebase.app(),
     databaseId: 'ai-studio-compreinotopo-d38a7977-39d6-49f9-a2bb-429b57ab36c8',
   );
   ```
2. **Backend `.NET 10` Cloud Run + IA 100% Server-Side:** Nunca colocar `GEMINI_API_KEY` ou `BRAPI_TOKEN` no código Flutter. Toda chamada `/api/*` (mercado, catálogo, proventos, logos e IA) passa pelo backend `.NET 10` no Cloud Run (`https://comprei-no-topo-api-dotnet10-213953763714.us-west2.run.app`, configurável via `--dart-define=API_BASE_URL`) autenticada com `Authorization: Bearer <Firebase ID Token>`.
3. **Login Gate Obrigatório (Zero Modo Visitante):** Toda sessão deve autenticar via Google/Firebase Auth e validar `GET /api/auth/me` (`200 OK`) na allowlist do servidor antes de disparar chamadas `/api/*` ou leituras Firestore. Contas fora da allowlist (`403`) devem permanecer bloqueadas na tela de Acesso Restrito.
4. **Preservação de Overrides Manuais do Flutter (Categoria A):** Melhorias manuais de UI/UX, responsividade mobile/tablet/desktop, gestos e animações registradas em `openspec/flutter-overrides.md` (`lib/features/**/presentation/pages/`, `lib/features/**/presentation/widgets/`, `lib/core/widgets/app_shell.dart`, `lib/core/theme/`) **DEVEM** ser preservadas durante reconciliações de contrato/rede.
5. **Identidade visual Flutter e tipografia**
   - Consulte `openspec/contracts/design-tokens.json`, o tema, a especificação da área, [o Design System](docs/design-system/index.md) e o catálogo Widgetbook. Verifique no Flutter o comportamento existente e preserve os overrides aprovados. O contrato é gerado do tema (`flutter test tool/design/publish_tokens.dart`): nunca o edite à mão.
   - **A linha e o alfinete:** o grafismo da marca é o de `CntPinChart`: a linha do patrimônio, o alfinete da compra, o nível do topo tracejado e o ponto de chegada. O logotipo (`CntBrandMark`) segue o mesmo desenho, sem moldura e sem gradiente, com as cores do tema.
   - **Tipografia em duas vozes:** `Bricolage Grotesque` (display, a partir de `16px`) no valor principal da tela e nos títulos de página, painel, seção, vazio e entrada. `IBM Plex Sans` em todo o restante, com `FontFeature.tabularFigures()` em KPIs, tabelas, moedas, porcentagens e legendas. As duas vêm de `context.cntText`. **`IBM Plex Mono`** só no atalho `⌘K` e no eixo interno do TradingView.
   - Paleta **Grafite Sóbrio** (canvas `#0E0E12`, card `#19191E`, CTA `#7B3AEC`, acento `#AF97FF`) e **Claro** (canvas `#F5F5F8`, card `#FFFFFF`, CTA `#6725CC`), com moldura clara `#E7E7EC` no tema claro. O painel da marca na entrada é grafite nos dois temas.
   - **Cor da Travessia:** só a página Travessia e o cabeçalho sobre ela têm fundo violeta (`CntJourneyScope`), com um palco em gradiente por aba (`CntStage`). A barra lateral continua neutra. Em alto contraste valem as cores do tema.
   - Fora de `lib/core/theme`, zero cor, tamanho de fonte, raio, espaço fora da escala ou duração escritos à mão. `tool/design/literals_check.cjs` mantém um inventário que só diminui.
   - Card, seção, tabela e moldura são flat com borda `1px` (`elevation: 0`, `surfaceTintColor: Colors.transparent`). Só camadas flutuantes têm sombra, por `CntElevation`. Cantos de 10 a 24 são superelípticos (`CntRadius` e `CntElevation` já desenham); selo, barra e pílula são circulares. Ícones `lucide_icons_flutter` e zero widgets Material 3 genéricos (`SegmentedButton`, `FilterChip`, `AlertDialog`).
   - **Vocabulário:** o rótulo é o termo de mercado de `CntTerm` (DY, P/L, Volatilidade), se corresponder ao cálculo; o nome leigo fica na ajuda e na busca. Títulos são substantivos curtos. A frase de leitura do gráfico fica no `Semantics` e só aparece na tela com "Mostrar leitura dos gráficos" (`CntReadings`, padrão desligado). O tom descontraído também vem desligado. Cada página abre com uma frase calculada pelos dados dela (`CntLeadLine`, texto em `cnt_leads.dart`), que aparece sempre, e leva a outras telas por até três caminhos (`CntPathList`, texto em `cnt_paths.dart`).
   - **Visões:** a preferência Técnica ou Fundamentos (`LensCubit`, padrão Fundamentos; valores gravados `price` e `business`) muda a ordem dos blocos da Visão geral e do Raio-X e as colunas de Meus ativos. A visão não esconde dado; a pessoa pode, no modo Organizar. A **Tabela** (`BenchCubit`) é a lista densa de Meus ativos, com teclado, a partir de `1200px`.
   - **Organizar telas:** a pessoa muda a ordem, a largura e a presença dos blocos, e a ordem de abas, indicadores, colunas e menu. Toda tela do investidor declara os blocos em `<feature>_surfaces.dart` (`CntArrangeSurface`, `BlockSpec`), com a ordem de hoje como padrão: quem nunca organizou vê a mesma tela. O `id` de um bloco vai para a conta (`layout` no perfil), não muda nem é reaproveitado. O arranjo é um para o celular e outro a partir de `768px`, e um por visão. Nada se move por gesto fora do modo.
   - **Travessia:** os marcos (`JourneyEngine`) seguem três regras. Premiam comportamento, nunca resultado nem giro: nenhum marco nasce de rentabilidade nem de número de operações. Lembram, falam pouco e não comemoram dinheiro: sem confete nem modal, e os textos funcionam com os valores ocultos. O humor é tempero: cada texto tem a versão seca, padrão, e a descontraída. A aba fica na URL (`/travessia?tab=`), e o que cada aba mostra chega por `JourneySources`, ligada só em `lib/app/journey.dart`.
   - **Bússola:** o cálculo acha e a IA narra. Os achados saem do `InsightEngine`, puro e sem requisição, e a IA recebe só códigos de mercado, percentuais, datas e contagens: nunca reais, quantidade, saldo nem nome dado pela pessoa. A exceção é a tese, que ela escreve sabendo que será enviada. Todo texto da IA passa por `ai_text_check`, traz "Gerado por IA" e nunca recomenda compra ou venda. Meta sugerida pelo app não é meta da pessoa (`PortfolioSnapshot.hasOwnTargets`). A aba fica na URL (`/bussola?tab=`), e as fontes chegam por `InsightSources`, ligadas em `lib/app/insights/`.
   - **Valores ocultos:** a máscara cobre só dinheiro e quantidade. Percentuais continuam visíveis, inclusive peso e resultado. Há três exceções, em que a tela cobre mais: o percentual do Magic Number, que revelaria a quantidade; o prazo e a data de chegada da Independência financeira; e a intensidade das cores do mapa de Proventos.
   - Gráficos: **TradingView `lightweight-charts` v5 local** (`assets/charts/tv_chart.html`) em Mercado ao Vivo + **`fl_chart`** (sem animação adicional em gráficos reativos, com `RepaintBoundary`).
6. **Performance 60 FPS (Web + Mobile) & Responsividade 3 Plataformas:**
   - Cumprir rigorosamente as 6 Leis de Performance em `.agents/rules/07-performance-and-functional-parity.md` (zero `GoogleFonts.*()` em `build()`, `BlocSelector` / `ValueNotifier` isolando timers e hover, sliders locais com `onChangeEnd`, `pointer-events: none` no iframe Web quando houver overlay aberto, `ListView.builder` e lazy tabs).
   - `< 768px` (Mobile): `CntMobileBottomBar` `64px` (5 abas flat: `Início`, `Ativos`, `Proventos`, `Mercado`, `Mais` -> BottomSheet `24px`) + header `56px`.
   - `768px – 1199px` (Tablet): `CntDesktopSidebar` recolhida (`76px`) + header `64px` + grid 2 colunas.
   - `>= 1200px` (Desktop/Web): `CntDesktopSidebar` fixa (`252px`, recolhível para `76px`) + header `64px` + conteúdo fluido full-width alinhado à esquerda + painel lateral direito com metade da janela, de `560px` a `960px` (`showCntRightDrawer`).
7. **Segurança & Qualidade:**
   - Zero `dynamic` não justificado em `domain/` e `presentation/bloc/`.
   - Zero lógica de negócio ou cálculo financeiro dentro de `Widget.build()`.
   - Toda alteração deve passar por `flutter analyze` (0 erros/warnings) e `flutter test` (100% verde).
   - Antes do push, rode os verificadores Node e o `flutter analyze`, e envie um push por rodada de correção: cada push seguido cancela a CI em curso e recomeça do zero. Imagem de referência não é desenhada fora do Linux: use o workflow `Update Reference Images`. Ver [docs/guias/esteira.md](docs/guias/esteira.md).
8. **Medição de produto obrigatória (desde 01/01/2027):**
   - Toda entrega que cria ou muda tela, camada, ação da pessoa ou Bloc traz a medição dela. Toda `proposal.md` tem a seção `## Medição`, com os eventos ou com `Sem medição nova:` e o motivo.
   - A fonte é `openspec/contracts/analytics-events.json`; o Dart dos eventos é gerado dele. Zero nome de evento, parâmetro ou tela escrito à mão, e `package:firebase_analytics` só em `lib/core/analytics/data/`.
   - Nunca sai do aparelho: valor em dinheiro, quantidade, preço, peso da posição, rentabilidade, texto digitado, mensagem de erro, URL, e-mail ou nome. Ticker e classe do ativo podem sair.
   - Só builds de produção medem (`--dart-define=ANALYTICS=on`), e a pessoa desliga em Minha conta.
   - Regra completa em `.agents/rules/10-product-analytics.md`. O plano e o catálogo inicial estão em `openspec/changes/medicao-de-produto/`; o bloqueio no CI entra na onda 1 dela.

---

## 5. Regras Modulares & Workflows Disponíveis

Consulte as regras detalhadas em `.agents/rules/`:
- `01-clean-architecture.md` — Fronteiras de dependência, Result/Failure e organização feature-first.
- `02-bloc-state-management.md` — Convenções de `Bloc` vs `Cubit`, estados selados e reatividade Firestore.
- `03-responsive-design-tokens.md` — Identidade Flutter (Grafite Sóbrio / Claro), `design-tokens.json` publicado pelo Flutter, tipografia em duas vozes, contraste WCAG AA e anti-Material genérico.
- `04-firebase-and-cloudrun-api.md` — Contratos Firestore, `databaseId` nomeado, `Dio` e resiliência IA.
- `05-testing-and-quality.md` — Pirâmide de testes (`domain`, `bloc_test`, widget) e critérios de aceite.
- `06-charts-and-screen-parity.md` — TradingView Lightweight Charts v5 local, gráficos analíticos em `fl_chart` e catálogo de telas do Flutter.
- `07-performance-and-functional-parity.md` — 6 Leis de Performance 60 FPS (Web + Mobile), tabelas full-width alinhadas à esquerda e matriz funcional completa sem botões mortos.
- `08-ux-motion-logos-and-deeplinks.md` — `CntPressable` isolado (sem vazamento de clique), `CntHaptics`, formulários editoriais (`CntFieldWell`), logos via `/api/market/logo/:ticker`, favicon, gráficos magnéticos, tempo da vela no candlestick, Heatmap & Comparador full-width, links cruzados `GoRouter` e abertura de notícias (`url_launcher`).
- `09-universal-search-and-corporate-events.md` — Busca universal B3/EUA/Cripto (`/api/market/catalog`, `/api/market/search`, `/api/market/profile/:ticker`), motor determinístico de proventos + splits/bonificações (`/api/market/events`), ajustes manuais (`corporateEventOverrides`) e importação apenas por transações.
- `10-product-analytics.md` — Medição de produto com Google Analytics 4: seção "Medição" em toda proposta, catálogo de eventos como contrato, o que nunca é enviado e os verificadores.

Referências prontas em `openspec/antigravity/`:
- `VISUAL_BLUEPRINT.md` — Anatomia pixel-a-pixel do Shell, Header, Cards, Gráficos e Telas.
- `assets/branding/favicon.svg` — Favicon oficial do Comprei no Topo (copiar para `web/favicon.svg`).
- `reference/cnt_design_system.dart` — Histórico, com valores antigos; a fonte é `lib/core/theme` e `lib/core/widgets`. `CntColors`, `CntTextStyles`, `CntTheme` cacheado, `CntHaptics`, `CntPressable` isolado, `CntAssetLogo`, `CntFieldWell`, `CntBrandMark`, `CntSectionCard`, `CntSegmentedTabs` e `showCntRightDrawer`.
- `reference/cnt_tradingview_chart.dart` — Histórico; a ponte em uso está em `lib/features/market_news/presentation/widgets/tradingview/`. Bridge multiplataforma do TradingView v5 local (`webview_flutter` + Web `srcdoc`, Overlay Guard, contador de tempo da vela, `hover` com RSI/`click`, filtro de bolsa e `IBOV`/`IFIX`).
- `reference/cnt_analytical_charts.dart` — Histórico, não usar. Os gráficos analíticos são `fl_chart`, em `lib/core/widgets/cnt_analytical_charts.dart`.
- `reference/cnt_auth_client.dart` — Camada `Dio` + Bearer JWT Firebase Auth + Allowlist Gate (`GET /api/auth/me`) + headers de logo (`/api/market/logo/{ticker}`) compatível com o backend `.NET 10` Cloud Run.
- `reference/cnt_corporate_events_engine.dart` — Motor puro Dart (`CntCorporateEventsEngine.consolidate`) espelhando 1:1 `src/utils/corporateEventsEngine.ts` (replay cronológico de compras/vendas, splits/bonificações preservando custo, proventos/JCP e overrides manuais).

Workflows executáveis em `.agents/workflows/`:
- `/polish-ux-and-ds` — **Workflow em 3 ondas (`onda-1` a `onda-3`)** para `CntPressable` isolado, Haptic Touch, formulários editoriais, logos reais, favicon, gráficos magnéticos, tempo da vela, Heatmap & Comparador full-width, links cruzados e abertura de notícias.
- `/fix-parity-and-perf` — **Workflow cirúrgico em 5 ondas (`onda-1` a `onda-5`)** para corrigir tipografia, performance 60 FPS, `Mercado ao Vivo`, tabelas full-width, modais/drawers e paridade funcional 1:1.
- `/implement-wave` — Implementa uma onda completa da migração verticalmente (Domain -> Data -> UI -> Tests).
- `/apply-openspec-change` — Aplica uma proposta `openspec/changes/<id>/` no app Flutter e valida cenários.
- `/verify-architecture` — Audita fronteiras Clean Architecture, contratos, `flutter analyze` e `flutter test`.
