# Tarefas

Dez ondas. A 1, a 2 e a 10 rodam sozinhas. As ondas 3 a 9 rodam em paralelo, cada uma numa sessão e num PR próprios, depois que a 2 estiver na `main`. As regras do paralelo e o dono de cada arquivo compartilhado estão em [design.md](design.md), seção 15. As decisões citadas (T, P) estão em [decisoes.md](decisoes.md).

**Dependência da API** (mudança `jornada-de-ia` em `comprei-no-topo-api`): a onda 1 não depende dela. A onda 2 depende das ondas 1 e 2 da API na `main` dela. A onda 10 depende do deploy das duas partes.

**Toda onda termina com** `flutter analyze`, `flutter test --exclude-tags integration`, `flutter test --tags golden test/golden`, `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs`, `node tool/design/catalog_check.cjs` e `node tool/architecture/check.cjs`, tudo verde; com a história da tela conferida nas seis larguras por `test/support/cume_widths.dart`; e com as capturas de 390, 1440 e 2560 nos dois temas no PR. Nenhum literal novo entra em `tool/design/literals-baseline.json`.

**Antes de começar qualquer onda:** `git fetch` e conferir a distância até `origin/main`.

## Onda 1. Fundamentos e desenho (sozinha)

- **Arquivos:** `lib/features/insights/**` (entidades, `insight_tabs.dart`, `compass_page.dart`, widgets e textos das cinco abas, `purchase_preview_panel.dart`, `thesis_block.dart`, `earnings_note_block.dart`); `lib/app/insights.dart` e `lib/app/insights/*.dart`; `lib/core/navigation/app_destination.dart`; `lib/app/router/app_router.dart`; `lib/app/portfolio_scope.dart`; `lib/core/di/**`; `lib/widgetbook/stories/screens/bussola_*.dart`, `raio_x.dart`, `registro.dart`, `screens.dart`; `test/support/cume_widths.dart`.
- **Requisitos:** "Página Bússola", "Bússola na navegação", "Ponto de novidade na navegação", "Bússola com valores ocultos", "Bússola sem recomendação", "Estados desenhados em cada aba", "Telas da Bússola no catálogo".
- **Saída:** a página aparece na navegação, com as cinco abas desenhadas e dados de exemplo no Widgetbook; no app, cada aba mostra "Esta aba ainda não está disponível" até a onda que a liga (P13).

- [x] 1.1 Entidades de domínio de `design.md`, seção 2, sem lógica: `Insight`, `InsightInput`, `Letter`, `Thesis`, `EarningsNote`, `Question`, `MirrorReading`, `WhatIf`, `PurchasePreview`, `AiBudget`. Todas com `Equatable`, sem `dynamic`.
- [x] 1.2 `InsightTab` (`achados`, `carta`, `perguntas`, `espelho`, `eSe`, com o valor da URL de cada uma) e `InsightSources`, no molde de `JourneySources`. `CompassPage` com `CntPageScaffold(fill: true)`, abas em `CntSegmentedTabs`, a aba lida de `?tab=` e gravada nela.
- [x] 1.3 `AppDestination.bussola` depois de `visaoGeral`, o branch do roteador na mesma posição, primeiro item de `mobileOverflow`, sempre habilitado. Atualizar os sete testes listados em `design.md`, seção 10.
- [x] 1.4 Ponto `CntCount.dot()` no item Bússola da barra lateral, do trilho, da folha "Mais" e da aba "Mais", com nome acessível, ligado a um valor que a onda 3 alimenta. Estado vazio "Esta aba ainda não está disponível" para aba sem fonte ligada.
- [x] 1.5 `lib/app/insights.dart` (`AppCompassPage`) e um arquivo por aba em `lib/app/insights/`, cada um devolvendo a fonte vazia (esqueleto). `lib/app/insights/asset.dart` com os três construtores (`ThesisBuilder`, `EarningsNoteBuilder`, `PurchasePreviewBuilder`) devolvendo nada, fornecidos por `AppPortfolioScope`.
- [x] 1.6 Widgets das cinco abas, do painel de compra e dos dois blocos do Raio-X, completos e sem lógica: recebem a vista pronta. Cada um com carregando, vazio, erro, IA desligada e teto do dia, conforme `design.md`, seções 3 a 9 e 11. Textos nos arquivos de `presentation/copy/`.
- [x] 1.7 Cubits de cada aba e dos blocos, com os estados selados e uma implementação que só emite o estado inicial, registrados na DI.
- [x] 1.8 Histórias em `lib/widgetbook/stories/screens/`: `bussola_achados.dart`, `bussola_carta.dart`, `bussola_perguntas.dart`, `bussola_espelho.dart`, `bussola_e_se.dart`, e variantes em `raio_x.dart` (tese nas quatro situações, balanço) e `registro.dart` (painel de compra com e sem as duas marcas). Cada história com as variantes de estado da 1.6. Registrar todas em `screens.dart` e em `cume_widths.dart`.
- [x] 1.9 **Parada 1 do Cume.** Criar `conferencia-cume.md` nesta pasta com a lista de `design.md`, seção 14, e as capturas de cada história em 390, 1440 e 2560, nos dois temas. Pedir a aprovação do titular antes do merge do PR desta onda, porque a página fica visível ao entrar na `main`. As ondas 2 a 9 só começam com a aprovação registrada no arquivo. Desvio apontado é corrigido nesta onda.

## Onda 2. Contrato e dados (sozinha)

- **Arquivos:** `openspec/contracts/openapi.yaml`; `tool/contracts/contracts.runtime.json`; `tool/architecture/runtime.sha256`; `lib/features/insights/data/**`; `lib/features/insights/domain/repositories/**`, `domain/usecases/**`, `domain/services/ai_text_check.dart`; `lib/core/di/**`.
- **Requisitos:** "Texto da IA conferido antes de exibir", "Resposta da IA restrita à sessão", "Teto do dia informado".
- **Depende de:** ondas 1 e 2 da API na `main` dela.

- [x] 2.1 Copiar a captura e o SHA-256 da API. Atualizar `openapi.yaml` com as rotas de `design.md`, seção 12. `node tool/contracts/check.cjs --api` verde.
- [x] 2.2 `InsightsApi` (Dio, tempo de IA), modelos com `fromJson` e `toJson`, `InsightsRepositoryImpl` devolvendo `Result<T, Failure>`. Mapear `429 daily_limit`, `503`, `502` e `409` em falhas distintas. Teste de cada campo ausente e malformado.
- [x] 2.3 Um caso de uso por operação: ler cartas, pedir carta, explicar pergunta, ler teses, gravar tese, apagar tese, conferir tese, pedir balanço, ler teto, ler achados vistos, marcar achados vistos.
- [x] 2.4 `ai_text_check.dart`: vazio, tamanho, valor monetário, recomendação e percentual fora dos enviados. As duas expressões de dinheiro e de recomendação são as de `ai_journey_note_check.dart`: extrair para um lugar comum de `lib/core` e usar nos dois, sem mudar o comportamento da nota da Travessia. Teste com os mesmos casos da API.
- [x] 2.5 Sessão: todo pedido guarda o titular e a geração da sessão de origem e descarta a resposta se mudaram, como `JourneyNarration`. Teste de troca de conta durante cada pedido.
- [x] 2.6 Registrar repositório e casos de uso na DI, com um repositório falso para o Widgetbook e os testes.

## Onda 3. Achados

- **Arquivos:** `domain/services/insight_engine.dart`, `insight_digest_builder.dart`; `presentation/models/insight_reading.dart`, a vista e o cubit de achados; `presentation/copy/findings_copy.dart`; `lib/app/insights/findings.dart`; `lib/core/utils/cnt_paths.dart`; `lib/app/portfolio_overview.dart` e a página da Visão geral; páginas de Proventos e de Risco e metas (só o caminho); o cabeçalho do Raio-X (`security_raiox_pane_layout.dart`, só a lista de avisos); `bussola_achados.dart`.
- **Requisitos:** "Achados calculados da carteira", "Limiares dos achados de peso e meta", "Limiares dos achados de renda, risco e tese", "Achados de proventos com cobertura", "Identificador e novidade do achado", "Achado de vacância sob demanda", "Duas vozes nos textos calculados", "Achado na tela a que pertence", "Novidade só dentro do app", "Resumo dos achados sem dados sensíveis".

- [x] 3.1 Testes do motor, antes do código: um cenário por linha da tabela de `design.md`, seção 3.2, com o caso no limiar, abaixo e acima; leitura incompleta; carteira vazia; determinismo; ordem.
- [x] 3.2 `insightReading` e `InsightEngine.findings`, com os limiares como constantes nomeadas e os de `cnt_paths.dart` reutilizados. `InsightInput.theses` vem do caso de uso de leitura de teses da onda 2, chamado em `lib/app/insights/findings.dart`; a falha dessa leitura não impede os outros achados.
- [x] 3.3 Textos de cada `kind` em `findings_copy.dart`, nas duas vozes (seca e descontraída, por `CntVoice`), com teste de que as duas trazem os mesmos números e nenhuma contém valor em reais nem verbo de recomendação.
- [x] 3.4 Aba Achados ligada: frase de abertura, contagem por nível, grade, selo "Novo", ponto da navegação. Vistos pela conta: leitura uma vez por sessão, marcação num só pedido ao exibir, estado local atualizado sem esperar, falha sem erro na tela. Testes: outro aparelho já viu; leitura falha; marcação falha; troca de conta.
- [x] 3.5 Vacância sob demanda (`design.md`, seção 3.7): leitura de `getFiiInsight` por fundo da carteira, três por vez, até 40, uma vez por sessão e revisão, com cancelamento. Testes: achado entra quando a leitura chega; falha de um fundo; segunda visita sem requisição; saída durante a leitura.
- [x] 3.6 Achado na Visão geral, caminho em Proventos e em Risco e metas (`incomeInsightPath`, `riskInsightPath`), avisos no cabeçalho do Raio-X.
- [x] 3.7 `buildInsightDigest`, com o teste campo a campo de que nada em reais nem quantidade sai.
- [x] 3.8 História atualizada com dados de exemplo que cobrem os treze tipos.

## Onda 4. Carta da semana

- **Arquivos:** a vista e o cubit da carta; `presentation/copy/letter_copy.dart`; `lib/app/insights/letter.dart`; `bussola_carta.dart`.
- **Requisitos:** "Carta da semana", "Carta ligada aos achados", "Arquivo de cartas", "Carta sem IA", "Texto da IA com limite de leitura".

- [x] 4.1 Testes do cubit: carta guardada; semana sem carta com achados; sem nada a dizer; falha; IA desligada; teto do dia; troca de conta; item com `findingId` desconhecido.
- [x] 4.2 Cubit e fonte: lê as cartas, decide se pede a da semana, envia o resumo dos achados e, se houver, o da Travessia, sem esperar por ela. A semana ISO é calculada no fuso de Brasília.
- [x] 4.3 Aba ligada: carta da semana com o cartão do achado em cada item, arquivo, chamadas restantes quando três ou menos.
- [x] 4.4 História atualizada.

## Onda 5. Perguntas

- **Arquivos:** `domain/services/portfolio_questions.dart`; a vista e o cubit das perguntas; `presentation/copy/questions_copy.dart`; `lib/app/insights/questions.dart`; `bussola_perguntas.dart`.
- **Requisitos:** "Perguntas prontas respondidas por cálculo", "Explicação sob demanda".

- [x] 5.1 Testes dos seis cálculos, com dado completo, parcial e ausente.
- [x] 5.2 Os seis cálculos e os fatos fechados de cada pergunta. `market_drop` usa `RiskCerradoService.simulate` com as mesmas entradas da página de estresse (`risk_cerrado_page_stress.dart`).
- [x] 5.3 Aba ligada: lista, resposta com gráfico e números, "Explicar", explicação conferida e rotulada.
- [x] 5.4 História atualizada.

## Onda 6. Espelho

- **Arquivos:** `domain/services/behavior_mirror.dart`; a vista e o cubit do espelho; `presentation/copy/mirror_copy.dart`; `lib/app/insights/mirror.dart`; `bussola_espelho.dart`.
- **Requisitos:** "Espelho do histórico de compras", "Velas do Espelho sem requisição repetida".

- [x] 6.1 Testes das quatro leituras, do histórico curto e das compras não avaliadas.
- [x] 6.2 `BehaviorMirror.read`, sobre `readPurchases`. Textos das leituras nas duas vozes, com o mesmo teste de números iguais e sem qualificar o comportamento em nenhuma delas.
- [x] 6.3 Fonte em `lib/app/insights/mirror.dart`, reaproveitando `LoadJourneyCandles` e a memória por sessão dele, com cancelamento ao sair e na troca de titular. Teste de que a segunda visita não faz requisição.
- [x] 6.4 Aba ligada e história atualizada.

## Onda 7. E se

- **Arquivos:** `domain/services/what_if_service.dart`; a vista e o cubit; `presentation/copy/what_if_copy.dart`; `lib/app/insights/what_if.dart`; `bussola_e_se.dart`.
- **Requisitos:** "Cenários com os mesmos aportes".

- [x] 7.1 Testes: conta de um cenário com números pequenos; mês sem índice; carteira sem aporte; máscara.
- [x] 7.2 `WhatIfService` com os dois cenários (CDI e Ibovespa), e os textos nas duas vozes.
- [x] 7.3 Aba ligada, com o gráfico de linha do sistema, a leitura para leitor de tela e a história atualizada.

## Onda 8. Antes de comprar

- **Arquivos:** `domain/services/purchase_preview_service.dart`; `presentation/copy/purchase_copy.dart`; `lib/app/insights/asset.dart` (só `PurchasePreviewBuilder`); `lib/features/assets/presentation/widgets/quick_composer_sheet*.dart`; `registro.dart`.
- **Requisitos:** "Painel antes de comprar", "Painel sem bloqueio" (delta de `assets-and-custom-curves`).

- [x] 8.1 Testes do serviço: cada linha; primeira compra de um ativo; compra em dólar; linha sem dado; as duas marcas no limiar.
- [x] 8.2 `PurchasePreviewService.preview`.
- [x] 8.3 Painel no formulário, só em compra de ativo listado, recalculado a cada mudança dos campos. A máxima de 52 semanas pela leitura de perfil que o formulário já faz ou, se não houver, uma por ativo escolhido, cancelada na troca.
- [x] 8.4 Teste de widget: gravar continua com o mesmo número de toques; o painel some em venda e em previdência; valores ocultos.
- [x] 8.5 História atualizada.

## Onda 9. Tese e balanço

- **Arquivos:** os cubits e blocos de tese e de balanço; `presentation/copy/thesis_copy.dart`; `lib/app/insights/asset.dart` (só `ThesisBuilder` e `EarningsNoteBuilder`); `security_raiox_pane_business.dart`; `raio_x.dart`.
- **Requisitos:** "Tese do ativo", "Conferência da tese a cada balanço", "Balanço em linguagem simples" (delta de `assets-and-custom-curves`).

- [x] 9.1 Testes dos cubits: gravar, editar, apagar, falha preservando o texto, conflito, conferência com e sem chamada, "Conferir de novo", classe sem dado, troca de conta.
- [x] 9.2 Bloco da tese no Raio-X de ativo da carteira, com o aviso de envio à IA.
- [x] 9.3 Bloco do balanço: automático para ativo da carteira, por botão para os outros, com a frase calculada do peso.
- [x] 9.4 História atualizada.

## Onda 10. Conferência do Cume e aceite (sozinha)

- **Depende de:** ondas 1 a 9 na `main` e deploy da API.

- [ ] 10.1 **Parada 2 do Cume.** Percorrer a lista de `design.md`, seção 14, com o app real: seis larguras na Web, um aparelho Android e, havendo, um iOS; dois temas; valores ocultos; escala de texto em 200%; teclado e leitor de tela; movimento reduzido. Registrar em `conferencia-cume.md` "conforme" ou o desvio, com captura, para cada item e cada tela.
  - Feito: Web com dados reais e catálogo. Falta: aparelho Android e iOS e leitor de tela, com o titular.
- [x] 10.2 Corrigir todo desvio registrado e repetir o item.
- [x] 10.3 Conferir a privacidade com o tráfego aberto: nenhum pedido a `/api/v1/ai/*` leva valor em reais, saldo ou quantidade.
- [ ] 10.4 Conferir o custo: em `GET /api/v1/admin/usage/ai`, uma semana de uso real fica dentro do teto, e nenhuma chamada foi a modelo pago.
- [x] 10.5 Documentos: `docs/arquitetura-e-design.md` (seção da Bússola, no molde da Travessia), `docs/design-system/padroes.md` se algum padrão novo foi aprovado, `AGENTS.md` (árvore de `features`, regras da Bússola) e `openspec/project.md` (índice de capacidades).
- [ ] 10.6 Aprovação final do titular e arquivar a mudança.
