# Desenho

Este documento basta para executar a mudança sem a conversa que a originou. As decisões citadas (T, P) estão em [decisoes.md](decisoes.md). O lado do servidor está na mudança `jornada-de-ia` de `comprei-no-topo-api`.

## 1. Princípio

**O cálculo acha, a IA narra.**

- Todo número exibido vem de cálculo determinístico, do app ou da API.
- O Gemini recebe um resumo sem reais e sem quantidades, escolhe o que importa e escreve.
- Todo texto da IA passa por conferência antes de aparecer: sem valor monetário, sem recomendação de compra ou venda, dentro do tamanho, e sem percentual que não esteja entre os enviados. Texto reprovado é descartado, e a tela mostra o cálculo sem o texto.
- Todo texto da IA leva o rótulo `aiLeadLabel` ("Gerado por IA").
- Com a IA desligada (`settings.aiEnabled == false`) ou o teto do dia atingido, tudo o que é cálculo continua funcionando.

## 2. Estrutura do código

```text
lib/features/insights/
├── domain/
│   ├── entities/      insight.dart, insight_input.dart, letter.dart, thesis.dart,
│   │                  earnings_note.dart, question.dart, mirror_reading.dart,
│   │                  what_if.dart, purchase_preview.dart, ai_budget.dart
│   ├── repositories/  insights_repository.dart
│   ├── services/      insight_engine.dart, insight_digest_builder.dart,
│   │                  portfolio_questions.dart, behavior_mirror.dart,
│   │                  what_if_service.dart, purchase_preview_service.dart,
│   │                  ai_text_check.dart
│   └── usecases/      um por operação de rede
├── data/
│   ├── models/        insights_models.dart
│   ├── datasources/   insights_api.dart
│   └── repositories/  insights_repository_impl.dart
└── presentation/
    ├── bloc/          findings_cubit, letter_cubit, question_cubit, mirror_cubit,
    │                  what_if_cubit, thesis_cubit, earnings_note_cubit
    ├── models/        insight_tabs.dart (InsightTab, InsightSources), vistas por aba
    ├── copy/          findings_copy.dart, letter_copy.dart, questions_copy.dart,
    │                  mirror_copy.dart, what_if_copy.dart, purchase_copy.dart,
    │                  thesis_copy.dart
    ├── pages/         compass_page.dart
    └── widgets/       um arquivo por aba, mais purchase_preview_panel.dart,
                       thesis_block.dart, earnings_note_block.dart

lib/app/insights.dart            AppCompassPage: monta InsightSources
lib/app/insights/findings.dart   fonte da aba Achados e do achado das outras telas
lib/app/insights/letter.dart     fonte da aba Carta
lib/app/insights/questions.dart  fonte da aba Perguntas
lib/app/insights/mirror.dart     fonte da aba Espelho
lib/app/insights/what_if.dart    fonte da aba E se
lib/app/insights/asset.dart      construtores da tese, do balanço e do painel de compra
```

Regras, as mesmas da Travessia:

- `insights` importa `domain` de `portfolio`, `assets`, `dividends`, `market_news` e `risk_cerrado`, e `lib/shared/portfolio`. Não importa `journey` nem `presentation` de outra funcionalidade. Nenhuma funcionalidade importa `insights`.
- Cada aba recebe seus dados por `InsightSources`, ligada só em `lib/app/insights.dart`. O molde é `JourneySources`, em `lib/features/journey/presentation/models/journey_tabs.dart`.
- Outras telas recebem a peça da Bússola por construtor fornecido em `AppPortfolioScope`, como `AssetAnalysisBuilder`.
- A aba fica na URL: `/bussola?tab=achados|carta|perguntas|espelho|e-se`.

## 3. Achados

### 3.1 Entrada

`InsightInput`, montada por `insightReading(PortfolioView view, {...})` em `presentation/models`, como `journeyReading`:

| Campo | Origem |
|---|---|
| `complete` | `snapshot.revision != null` |
| `now` | dia de Brasília |
| `assets` | `snapshot.assets`: `ticker`, `assetClass`, `sector`, `weightPct` |
| `classes` | `summary.allocations`: `actualPct`, `targetPct`, `deviationPp`. Vazia sem meta própria (`PortfolioSnapshot.hasOwnTargets`): as metas sugeridas pelo app não são da pessoa |
| `topThreePct` | `summary.top3ConcentrationPct` |
| `incomeShare` | `dividendsSummary.byTicker`: `sharePct` |
| `incomeEntries`, `incomeEntriesSince` | `dividendsSummary.entries`, com a mesma regra de cobertura de `JourneyInput` |
| `pairs` | `returnReport.risk.pairs` com `scope == 'instrument'` |
| `fromPeakPct` | `snapshot.fromPeakPct` |
| `months` | os 12 últimos meses fechados com o CDI publicado: retorno de `managementReturns.primary`, o mesmo das Perguntas, e o CDI do relatório. `monthlyProfitability` traz o acumulado e não serve |
| `sectors` (opcional) | `PortfolioExposure.sectors`, quando a leitura de exposição já existe na sessão. Na prática, o achado de setor só aparece depois que Risco e metas foi aberta |
| `theses` (opcional) | teses guardadas, com situação e data da conferência |
| `vacancy` (opcional) | vacância mensal de cada fundo imobiliário da carteira, lida sob demanda (seção 3.7) |

Com `complete == false`, o motor devolve lista vazia e a aba informa que o histórico está parcial, como a Travessia.

### 3.2 Motor

`InsightEngine.findings(InsightInput input) → List<Insight>`, `abstract final`, função pura e determinística: a mesma carteira produz os mesmos achados, com os mesmos identificadores. Não faz requisição e não grava.

`Insight`: `id`, `kind`, `level` (`attention` ou `info`), `subject` (ticker, classe ou setor), `metrics` (mapa de nome para número), `target` (`CntPathTarget`).

Os limiares são constantes nomeadas em `insight_engine.dart`. Os que já existem em `cnt_paths.dart` (`topPositionMinPct`, `goalDriftMinPp`) são reutilizados, não copiados.

| `kind` | Condição | Nível | Leva a |
|---|---|---|---|
| `asset_weight` | ativo com `weightPct >= 25` | atenção | o ativo |
| `top_three` | três maiores somam `>= 60%`, com 6 posições ou mais | informação | Meus ativos |
| `sector_weight` | setor com `>= 40%` (só com `sectors`) | atenção | Risco e metas |
| `class_drift` | classe com meta da pessoa, maior que zero, e desvio absoluto `>= 5 p.p.` | informação; atenção a partir de 10 p.p. | metas (`CntPathTarget.goals`) |
| `income_cut` | proventos recebidos do ativo nos últimos 12 meses `<= -20%` contra os 12 anteriores | atenção | o ativo |
| `income_raise` | o mesmo, `>= +20%` | informação | o ativo |
| `income_dependency` | um ativo com `sharePct >= 40` dos proventos de 12 meses | informação | Proventos |
| `twin_assets` | par de ativos com correlação `>= 0,85`, amostra `>= 12`, os dois com peso `>= 5%` | informação | Risco e metas |
| `below_peak` | `fromPeakPct <= -10` | informação; atenção a partir de -20 | Travessia, aba Linha |
| `behind_cdi` | carteira 2 p.p. ou mais abaixo do CDI em 12 meses completos | informação | Visão geral |
| `ex_date_soon` | provento a receber com data-com nos próximos 7 dias | informação | a receber (`CntPathTarget.receivables`) |
| `thesis_changed` | tese conferida nos últimos 30 dias com situação "Em dúvida" ou "Quebrada" | informação; atenção se quebrada | o ativo |
| `vacancy_up` | fundo imobiliário da carteira com vacância 2 p.p. ou mais acima da de seis meses antes (só com `vacancy`) | informação; atenção a partir de 5 p.p. | o ativo |

Regras dos detectores de proventos: o ativo precisa estar na carteira, a janela anterior precisa de dois pagamentos ou mais, e `incomeEntriesSince` precisa cobrir os 24 meses. Sem isso o detector não dispara, e não trata a falta como zero.

A correlação é lida por `PortfolioRiskMetrics.read`, que já exige a amostra mínima.

**Identificador:** `kind:subject:período`. O período é o trimestre civil (`2027T1`) nos achados de peso, meta, correlação, topo e CDI; o mês da última vacância em `vacancy_up`; a data-com em `ex_date_soon`; a data da conferência em `thesis_changed`; o mês final da janela nos de proventos. Assim um achado que persiste volta a ser "novo" no máximo uma vez por trimestre.

**Ordem:** atenção antes de informação; depois a ordem da tabela acima; depois a maior medida.

### 3.3 Texto

O título e a frase de cada achado são montados no app, em `findings_copy.dart`, a partir de `kind` e `metrics`. Título é substantivo curto ("Peso de um ativo", "Meta de classe", "Provento menor"). A frase traz o número e o motivo, sem conselho: "PETR4 é 31% da carteira. O limite que o app acompanha é 25%."

Cada texto calculado da Bússola (achados, leituras do Espelho e cenários do E se) tem a versão seca, que é a padrão, e a descontraída, exibida só com a preferência "Tom descontraído", por `CntVoice` e `CntVoiceCopy`, como na Travessia (P12). As duas versões trazem os mesmos números e nenhuma cita valor em reais nem recomenda. O pedido da carta leva `playful`, e o modelo escreve no tom escolhido.

### 3.4 Aba Achados

`CntPageScaffold`, com as abas da página em `CntUnderlineTabs`. Primeira dobra: frase de abertura (`CntLeadLine`) calculada, "3 achados, 1 pede atenção", e um `CntStatStrip` com a contagem por nível. Depois os achados em `CntFlowGrid`, cada um num cartão flat com glifo do nível além da cor, título, frase, selo "Novo" (`CntStatus.fresh`) e o caminho. Sem achado: vazio desenhado, "Nada fora do lugar", com ação para a Visão geral.

### 3.5 Novidade

O que já foi visto vale para a conta, em qualquer aparelho (P4). O app lê os identificadores vistos uma vez por sessão (`GET /api/v1/ai/findings/seen`), junto com a fonte de achados. Quando a aba Achados exibe achados ainda não vistos, o app os marca com um só pedido (`PUT /api/v1/ai/findings/seen`) e atualiza o estado local sem esperar a resposta. Falha ao ler ou ao marcar não vira erro na tela: sem a leitura, nenhum achado leva o selo "Novo" e o ponto não aparece; sem a marcação, o achado continua novo na próxima sessão. Havendo achado não visto, o item Bússola da navegação mostra `CntCount.dot()`.

### 3.6 Achado nas outras telas

- **Visão geral:** um espaço novo, preenchido em `lib/app/portfolio_overview.dart`, com o achado de maior prioridade e o caminho "Ver na Bússola". Sem achado, o espaço não existe.
- **Proventos e Risco e metas:** um caminho a mais em `CntPathList`, pelas funções novas `incomeInsightPath` e `riskInsightPath` em `cnt_paths.dart`, respeitando `maxPaths`.
- **Raio-X:** os achados cujo `subject` é o ativo aparecem abaixo do cabeçalho, como avisos de uma linha.

Todas leem o mesmo `FindingsCubit`, fornecido por `AppFindingsScope` em `lib/app/app.dart`, acima do roteador. Assim a página, o ponto da navegação e as outras telas não divergem.

### 3.7 Vacância sob demanda

O achado `vacancy_up` é o único que faz requisição (P16). Ao abrir a aba Achados, `lib/app/insights/findings.dart` lê o histórico de cada fundo imobiliário da carteira por `getFiiInsight` (`/api/market/fii/{ticker}`): três por vez, até 40 fundos, uma vez por sessão e por revisão da carteira, com cancelamento ao sair da página e na troca de titular. Os outros achados aparecem de imediato, e o de vacância entra quando a leitura chega, sem mover os que já estão na tela. Fundo cuja leitura falha fica sem o achado, e o rodapé informa quantos não foram avaliados, com a ação de tentar de novo só esses. Fora da aba Achados (Visão geral, Raio-X), o achado só aparece se a leitura já foi feita na sessão. Os limiares de 2 e 5 p.p. são valores de partida escolhidos no plano.

### 3.8 Resumo enviado à IA

`buildInsightDigest(findings)`: até 8 achados, na ordem de prioridade, cada um com `id`, `kind`, `subject` quando é ticker, e `metrics`. Classe e setor vão como texto da lista fechada do app. Nenhum valor em reais, saldo ou quantidade entra em `metrics`: a regra é testada campo a campo.

O identificador do achado é `tipo:assunto:período`, sempre montado por `insightId()`. As três partes são obrigatórias: a API descarta, sem erro, o achado de assunto vazio. O da carteira inteira usa o assunto fixo `carteira`, e o de dois ativos junta os códigos com hífen (`ITUB4-BBDC4`).

## 4. Carta da semana

- Uma carta por titular por semana ISO, no fuso de Brasília. Identificador `AAAA-Sww`.
- Ao abrir a aba Carta, o app lê as cartas guardadas (`GET /api/v1/ai/letters`). Se não há carta da semana, a IA está ligada e há algo a dizer (achado ou resumo da Travessia), o app pede a carta (`POST /api/v1/ai/letters`) com `buildInsightDigest` e, se já calculado, o `JourneyDigest`. O pedido não espera pela Travessia. Espera pela primeira leitura das teses (`FindingsReady.thesesPending`), para não sair sem o achado de tese mudada; a falha dela não impede a carta.
- A resposta traz `opening`, de um a três `items` (`findingId` e `text`) e `closing`. O app confere de novo com `ai_text_check.dart` e exige que cada `findingId` esteja entre os enviados. Item reprovado some; carta sem item válido não é exibida.
- Cada item mostra o texto da IA e, abaixo, o cartão do achado correspondente, com o número calculado e o caminho.
- Carta guardada é exibida como foi escrita, mesmo que o achado tenha deixado de existir: nesse caso o cartão do achado é omitido.
- Arquivo: as cartas anteriores em lista, da mais nova à mais antiga, até 26.
- Estados: esqueleto; "A carta desta semana ainda não foi escrita" com "Escrever agora" quando a geração falhou; "Nada novo esta semana" quando não há o que dizer; aviso de IA desligada ou de teto do dia, mantendo o arquivo legível.
- Linha do texto limitada a `readingMax` (680), com `CntReadingWidth`.
- Troca de conta durante o pedido: o resultado é descartado, como em `JourneyNarration`.

## 5. Perguntas

Lista fechada em `portfolio_questions.dart`. Cada pergunta tem um cálculo (`answer(input)`), uma vista com um gráfico de `cnt_analytical_charts.dart` e até quatro números, e um conjunto fechado de fatos para a explicação.

| `id` | Pergunta | Cálculo |
|---|---|---|
| `income_sources` | De onde vem minha renda? | participação por classe e os cinco maiores pagadores em 12 meses |
| `concentration` | Onde estou concentrado? | maior ativo, três maiores, maior classe e, se houver, maior setor |
| `goal_gap` | Quanto falta para minhas metas por classe? | peso, meta e desvio por classe |
| `month_movers` | O que mais subiu e mais caiu no mês? | três maiores altas e baixas do último mês fechado em `returnReport.instruments`, entre posições com 1% ou mais |
| `versus_indexes` | Como fui contra CDI, IPCA e IBOV? | retorno acumulado em 12 meses da carteira e dos três índices |
| `market_drop` | O que acontece se a bolsa cair 20%? | `RiskCerradoService.simulate` com choque de -20% em renda variável |

- A resposta calculada aparece sempre, sem rede.
- O nome de um produto próprio, de um título ou de uma previdência é texto da pessoa e não vai à IA. A lista enviada acaba no primeiro nome assim: sem ele, o seguinte passaria por maior.
- "Explicar" pede `POST /api/v1/ai/explanations` com o `id`, a revisão da carteira e os fatos. A API devolve a explicação guardada quando a revisão é a mesma. O texto passa por `ai_text_check.dart`.
- Pergunta sem dado suficiente fica na lista, desabilitada, com o motivo.
- Valores em reais de uma resposta usam `CntMaskedValue`.

## 6. Espelho

`BehaviorMirror.read(transactions, candles, months) → List<MirrorReading>`, puro. Cada leitura é um percentual ou uma contagem, com a frase do que foi medido e o tamanho da amostra.

| `id` | Leitura | Regra |
|---|---|---|
| `near_high` | compras no terço superior da faixa de 52 semanas | `readPurchases`, de `assets/domain`, sobre as compras avaliadas |
| `after_rise` | meses com aporte logo depois de um mês de alta da carteira | sobre os meses com aporte que têm o retorno do mês anterior, em `managementReturns.primary` |
| `few_assets` | compras que foram para os três ativos mais comprados | por número de compras |
| `untouched` | posições sem compra há 12 meses ou mais, e o peso delas somado | pela última compra de cada ativo |

- Menos de 12 compras: a aba mostra "Histórico curto para ler padrões", sem número.
- As velas vêm de `lib/app/insights/mirror.dart`, que reaproveita `LoadJourneyCandles` e a memória por sessão dele: até 40 ativos, três por vez, cancelamento ao sair. Nenhuma requisição se a Travessia já as carregou nesta sessão e revisão.
- Sem julgamento: a frase descreve e não qualifica. Nenhuma cor de ganho ou perda.
- Compras não avaliadas são contadas no rodapé, como no museu dos topos.
- Quando só os preços de alguns ativos falham, o aviso diz quantos e qual leitura eles afetam. A carteira não é dada como desatualizada.

## 7. E se

`WhatIfService`, puro. Cada cenário refaz a história com os mesmos aportes e retiradas mensais aplicados a outro rendimento. O saldo vem de `WealthHistory.ofSnapshot`, e o fluxo do mês (compras menos vendas), de `returnReport.portfolio.points[].input.flow`.

| `id` | Cenário | Rendimento mensal |
|---|---|---|
| `cdi` | os mesmos aportes e retiradas no CDI | CDI do mês em `returnReport.portfolio.points[].input.cdiPct` |
| `ibov` | os mesmos aportes e retiradas no Ibovespa | `^BVSP` de `GET /api/v1/portfolio/benchmarks` |

- Saldo simulado: `S(m) = S(m-1) × (1 + r(m)) + fluxo(m)`. O titular decidiu descontar as retiradas em 01/01/2027. Proventos recebidos não contam como retirada.
- Retirada que zera a carteira ou o cenário interrompe a comparação, que recomeça no mês seguinte do saldo da carteira. Sem mês seguinte, ela acaba antes.
- A tela mostra a linha da carteira e a do cenário (`fl_chart`, pelo componente de linha do sistema), e um número: quanto a carteira está acima ou abaixo do cenário, em percentual.
- Mês sem o índice interrompe o cenário: ele vale a partir do primeiro mês depois da falha, e a tela diz desde quando.
- As linhas em reais seguem a máscara do gráfico de patrimônio. O percentual fica visível.
- Quando só o Ibovespa falha, o aviso o cita e diz que a comparação com o CDI está em dia.
- Dois cenários (P15). O cenário "sem o maior ativo" pedido na conversa não entra: não há peso mensal por ativo para calculá-lo sem estimar.

## 8. Antes de comprar

`PurchasePreviewService.preview(snapshot, summary, draft, {high52w}) → PurchasePreview?`, puro. `draft` leva o preço na moeda do ativo (`price`, `currency`) e o convertido em reais (`priceBrl`). `high52w` é preço e moeda: em moedas diferentes, a linha da máxima não aparece.

| Linha | Antes → depois |
|---|---|
| Peso do ativo | `weightPct` → peso com a compra somada ao saldo e ao total |
| Peso da classe | peso atual → peso depois, ao lado da meta, só se ela é da pessoa |
| Preço médio | `avgPrice` → média ponderada com a compra (mascarado) |
| Distância da máxima | preço digitado contra a máxima de 52 semanas, em percentual |
| Magic Number | progresso atual → progresso depois, por `lib/core/utils/magic_number.dart` (mascarado) |

- `PurchasePreviewPanel` entra em `quick_composer_sheet`, abaixo dos campos, só quando o tipo é compra, o ativo é listado e há ativo, quantidade e preço válidos. A cada mudança dos campos o painel recalcula, sem rede.
- A máxima de 52 semanas vem do perfil do ativo (`fetchAssetProfile`). Se o formulário já lê o perfil, usa a mesma leitura; senão, uma leitura por ativo escolhido, cancelada na troca. Sem a máxima, a linha não aparece.
- Duas marcas, com texto e glifo além da cor: quando a compra leva o ativo de menos de 25% para 25% ou mais, e quando o preço está a 5% ou menos da máxima.
- O painel não bloqueia, não pede confirmação e não muda o botão de gravar (T9).
- Linha sem dado fica ausente, nunca zero.

## 9. Tese e balanço no Raio-X

Os dois blocos entram em `_BusinessView` (`security_raiox_pane_business.dart`), montados por construtores de `lib/app/insights/asset.dart`. Nos ativos sem a aba Fundamentos, como renda fixa, a tese fica acima das abas (decisão do titular em 01/01/2027).

### 9.1 Tese

- Só para ativo da carteira. Uma tese por ativo, até 240 caracteres, até 60 teses por conta.
- Vazio: "Por que você tem este ativo?", com campo `CntFieldWell` e o aviso "Esta frase é enviada à IA junto com dados públicos do ativo."
- Gravar, editar e apagar: `PUT` e `DELETE /api/v1/ai/theses/{ticker}`. Falha mantém o texto digitado e oferece tentar de novo.
- Rascunho: o texto não gravado continua ao trocar de aba ou reabrir o Raio-X (`ThesisDrafts`). Só em memória, por titular, entrada e ativo. Acaba ao gravar, descartar ou esvaziar o campo.
- Ao abrir o Raio-X de um ativo com tese, o app chama `POST /api/v1/ai/theses/{ticker}/check`. A API só chama o modelo se o dado trimestral é mais novo que o da última conferência (T10). "Conferir de novo" envia `force: true`.
- Exibição: situação em `CntBadge` ("De pé", "Em dúvida", "Quebrada", "Sem dado para conferir"), com glifo; o motivo, rotulado como gerado por IA; o período de referência e a data da conferência.
- A situação é uma leitura da IA sobre a frase da pessoa. O texto nunca diz para comprar, vender ou manter.

### 9.2 Balanço em linguagem simples

- Para Ações BR com demonstrativo trimestral. Bloco "Último balanço", antes dos documentos.
- Ativo da carteira: o app pede `POST /api/v1/ai/earnings-notes/{ticker}` ao abrir Fundamentos. Ativo fora da carteira: só pelo botão "Resumir balanço".
- Exibição: manchete, três mudanças, um ponto de atenção, o trimestre de referência e o rótulo de IA.
- Abaixo, frase calculada no app quando o ativo está na carteira: "Pesa 8% da sua carteira."
- O texto é o mesmo para todas as contas e não traz dado da carteira (P7).

## 10. Navegação

- `AppDestination.bussola`: `id: 'bussola'`, `path: '/bussola'`, `label: 'Bússola'`, `subtitle: 'O que mudou e merece atenção'`, `group: AppNavGroup.carteira`, ícone `LucideIcons.compass`, `searchTerms: ['achados', 'carta', 'ia', 'insights']`. Sem chave de ligar: o destino está sempre habilitado (P13).
- Posição no enum: logo depois de `visaoGeral`. O branch do roteador entra na mesma posição, porque `goBranch` usa o índice do enum.
- `mobileOverflow`: primeiro da lista.
- Testes que enumeram destinos e precisam acompanhar: `test/app/platform_flags_navigation_test.dart`, `test/core/copy/cnt_terms_test.dart`, `test/core/widgets/sidebar_motion_test.dart`, `test/features/layout/cume_moldura_test.dart`, `test/widget_test.dart`, `test/features/admin/admin_panel_and_personal_actions_test.dart`, `test/features/dividends/robust_dividends_and_admin_menu_test.dart`.
- A barra de comandos encontra a página sem registro, porque percorre `AppDestination.values`.

## 11. Privacidade e estados

- A máscara cobre dinheiro e quantidade. Percentuais, contagens, datas e tickers ficam visíveis. As exceções são o preço médio e o Magic Number do painel de compra, mascarados.
- Textos da IA não têm valor em reais por construção e por conferência, então não mudam com a máscara.
- Frases de acessibilidade seguem a mesma regra da tela.
- Cada aba tem esqueleto com a forma do conteúdo, vazio desenhado com ação, e erro com "Tentar de novo" que preserva o que já estava na tela.
- Aba sem fonte ligada (`InsightSources` com o campo nulo) mostra "Esta aba ainda não está disponível".
- Movimento: só a entrada do conteúdo, uma vez por visita, e nenhum com movimento reduzido.
- Nenhuma notificação do sistema, nenhum modal de novidade, nenhum confete.

## 12. Contrato consumido

Rotas novas, todas em `/api/v1/ai`, definidas na mudança da API:

| Rota | Uso |
|---|---|
| `GET /budget` | chamadas usadas e teto do dia do titular |
| `GET`, `PUT /findings/seen` | achados já vistos pela conta |
| `GET /letters` | cartas guardadas |
| `POST /letters` | carta da semana: devolve a guardada ou gera |
| `POST /explanations` | explicação de uma pergunta |
| `GET /theses` | teses do titular |
| `PUT`, `DELETE /theses/{ticker}` | gravar e apagar a tese |
| `POST /theses/{ticker}/check` | conferir a tese |
| `POST /earnings-notes/{ticker}` | balanço em linguagem simples |

Erros que o app trata: `429` com `reason: daily_limit` (teto do dia), `503` (IA desligada ou indisponível), `502` (resposta reprovada), `409` na tese (edição concorrente) e na explicação (`reason: stale_revision`: o app relê a carteira e pede de novo, uma vez), `422` na tese (`reason: too_many`, ao passar de 60). Em todos, a tela mantém o que é cálculo.

O app usa `dio` com o tempo de IA (25 s) já definido em `dio_client.dart`.

Conferência no app (`ai_text_check.dart`): dinheiro, recomendação e tamanho valem para todo texto. O percentual é comparado com os números enviados só quando o texto foi escrito para aquele pedido (`stored: false`). O texto guardado pode ter nascido de outros números, em outro aparelho ou com outra cotação, e a API já o conferiu contra eles quando o escreveu.

## 13. Orçamento de chamadas ao modelo

Pior caso por titular, com a guarda por titular e a guarda compartilhada:

| Origem | Chamadas |
|---|---|
| Carta | 1 por semana |
| Explicação | até 6 por revisão da carteira, só por toque |
| Tese | 1 por ativo com tese por trimestre, mais as pedidas por botão |
| Balanço | 1 por ativo por trimestre, dividida entre todas as contas |
| Já existentes | análise do ativo e resumo do dia, por toque |

O teto diário por titular e o total (P5) valem para todas as rotas que chamam o modelo. A tela de Carta mostra quantas chamadas restam no dia quando restam três ou menos.

## 14. Conferência do Cume

O design system é conferido em três momentos.

**Em toda onda**, antes do PR:

- `flutter analyze`, `flutter test --exclude-tags integration`, `flutter test --tags golden test/golden`
- `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs`, `node tool/design/catalog_check.cjs`, `node tool/architecture/check.cjs`
- a história da tela da onda em `lib/widgetbook/stories/screens/`, registrada em `test/support/cume_widths.dart`: seis larguras (390, 768, 1200, 1440, 1920, 2560), dois temas, com e sem valores ocultos, sem estouro, conteúdo até a margem direita e prosa até 680
- capturas da tela em 390, 1440 e 2560, nos dois temas, no PR

Nenhum literal novo entra em `literals-baseline.json`: cor, fonte, raio, espaço e duração vêm de `lib/core/theme`.

**Parada 1, no fim da onda 1.** Todas as telas da Bússola, o painel de compra e os blocos do Raio-X existem no Widgetbook com dados de exemplo, antes de ligar API e IA. O titular percorre o catálogo e aprova ou aponta desvios. Como a página fica visível assim que a onda 1 entra na `main` (P13), a aprovação vem antes do merge do PR da onda 1. As ondas 2 a 9 só começam depois da aprovação registrada em `conferencia-cume.md`.

Entre a onda 1 e a onda que liga cada aba, a aba mostra o estado vazio "Esta aba ainda não está disponível", e não um esqueleto permanente.

**Parada 2, na onda 10.** Com o app real: as seis larguras na Web, um aparelho Android e, havendo, um iOS; dois temas; valores ocultos; escala de texto em 200%; teclado e leitor de tela; movimento reduzido. Cada item da lista abaixo recebe "conforme" ou um desvio com captura, em `conferencia-cume.md`. Todo desvio vira tarefa da própria onda 10 e é corrigido antes de arquivar.

Lista de conferência, a partir de `docs/design-system/padroes.md` e do `AGENTS.md`:

1. Primeira dobra na ordem: aviso, abas, frase de abertura, valor principal, indicadores, caminhos, filtros, gráfico ou lista.
2. Um só elemento violeta cheio por dobra.
3. Bricolage Grotesque só no valor principal e nos títulos a partir de 16 px; IBM Plex Sans com números tabulares no restante.
4. Cartões flat com borda de 1 px, sem sombra. Sombra só em camada flutuante.
5. Cantos superelípticos de 10 a 24 por `CntRadius`; selo, barra e pílula circulares.
6. Ícones Lucide. Nenhum widget Material genérico.
7. Conteúdo de margem a margem; colunas por `CntFlowGrid`; indicadores até 392; prosa até 680.
8. Nível e situação com glifo ou texto além da cor. Ganho e perda com sinal.
9. Máscara em cartão, gráfico, dica, acessibilidade e transição.
10. Rótulos com o termo de `CntTerm`; títulos em substantivo curto.
11. Estados de carregando, vazio e erro desenhados por região, com ação.
12. Foco visível, ordem de teclado, alvos de toque e contraste AA nos dois temas.
13. Texto da IA sempre rotulado, e distinguível do texto calculado.

## 15. Paralelismo

A onda 1 e a onda 10 rodam sozinhas. A onda 2 roda sozinha e é curta. As ondas 3 a 9 rodam em paralelo, cada uma numa sessão e num PR próprios, depois da onda 2 na `main`.

Para isso a onda 1 cria, já registrados e vazios, todos os arquivos que as ondas do meio preenchem, e a onda 2 entrega toda a camada de dados. Dono de cada arquivo compartilhado:

| Arquivo | Dono | Regra para as outras ondas |
|---|---|---|
| `lib/core/navigation/app_destination.dart`, `lib/app/router/app_router.dart` | onda 1 | não tocar |
| `lib/app/insights.dart`, `insight_tabs.dart`, `compass_page.dart` | onda 1 | não tocar; a aba é ligada pelo arquivo próprio em `lib/app/insights/` |
| `openspec/contracts/openapi.yaml`, `tool/contracts/contracts.runtime.json`, `tool/architecture/runtime.sha256` | onda 2 | não tocar |
| `lib/features/insights/data/**`, `domain/repositories/**`, `domain/usecases/**`, `ai_text_check.dart` | onda 2 | só consumir |
| `lib/core/di/**` (registro dos cubits e do repositório) | onda 2 | não tocar; cada cubit já está registrado com a implementação vazia da onda 1 |
| `lib/core/utils/cnt_paths.dart`, `lib/app/portfolio_overview.dart`, páginas de Proventos e de Risco | onda 3 | não tocar |
| `lib/app/portfolio_scope.dart` | onda 1 (cria os três construtores, vazios) | ondas 8 e 9 preenchem só `lib/app/insights/asset.dart` |
| `quick_composer_sheet*.dart` | onda 8 | não tocar |
| `security_raiox_pane_business.dart` | onda 9 | não tocar |
| `test/support/cume_widths.dart`, `lib/widgetbook/stories/screens/screens.dart` | onda 1 (registra todas as histórias) | cada onda altera só o arquivo da própria história |

Cada aba tem seus próprios arquivos de vista, cubit, texto e história. Duas ondas do meio nunca editam o mesmo arquivo de `lib/`.

**Como reverter:** `git revert` do merge do PR. As ondas 3 a 9 não deixam nada para trás. Reverter a onda 2 exige reverter antes as do meio já integradas. Não há chave para esconder a página (P13): tirar a Bússola do ar é reverter a onda 1.
