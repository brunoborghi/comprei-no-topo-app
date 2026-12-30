# Design: Acompanhamento pela BRAPI (app)

Ler antes `brapi-acompanhamento/design.md` em `comprei-no-topo-api` (rotas, formas e Firestore) e `docs/arquitetura-e-design.md`. Prefixos: `F/` = `lib/features/`, `MN/` = `lib/features/market_news/`.

## Regras gerais

- As de `brapi-fundamentos/design.md` deste repositório.
- Link externo abre com `url_launcher`, fora do app.
- As ondas 1 a 4 só mexem nos arquivos de que são donas. Modelos, fontes de dados, repositórios, registro, `CntTerm`, `pubspec.yaml`, contratos e encaixes são da Onda 0.
- `lib/core/widgets/app_shell.dart` é override protegido (`openspec/flutter-overrides.md`): só o sino entra, na Onda 3, sem mexer em gesto, animação ou medida.

## Onda 0 · Dados e encaixes (sozinha)

- Contrato HTTP: notícias `feedVersion=3`, calendário com os campos novos, `/market/ownership/{ticker}`, `/market/options/{ticker}` e `/chain`, `yieldCurves` com `provenance` e `referenceDate`.
- `openspec/contracts/firestore-contract.json`: `AlertRuleType` ganha `day_up_pct`, `day_down_pct`, `dividend_announced`; `priceAlerts` ganha `lastFiredAt` e `firedValue` (escritos pelo servidor); coleções novas `notices` e `devices`, com os campos do design da API e limite de 200 avisos por titular.
- Dados: leitura de notícias v3 e do calendário em `MN/data/repositories/live_market_repository_impl.dart` e modelos; controle e opções em `MN/data/datasources/market_remote_datasource.dart`; avisos e aparelhos em arquivos novos de `F/notices/data/` e `domain/`.
- `pubspec.yaml`: `firebase_messaging`.
- `CntTerm`: Volatilidade implícita, IV Rank, Strike, Delta, Contratos em aberto, Free float.
- Encaixes em `F/assets/presentation/widgets/security_raiox_pane_body.dart`, com o conteúdo antigo intacto: notícias do ativo, controle (só ações da B3) e opções (só quando houver vencimentos).

## Onda 1 · Notícias

Dono: `MN/presentation/pages/news_focus_page_news.dart`, `MN/presentation/widgets/market_indices_and_news_row.dart`, arquivo novo `F/assets/presentation/widgets/security_news_section.dart`.

- Item: selo do tipo de evento, título, duas linhas de resumo, veículo e hora. Relevância 4 e 5 levam o marcador de destaque; não há cor de ganho ou perda no sentimento, só o rótulo na ajuda.
- Filtro "Relevantes" (relevância mínima 4), desligado por padrão, e filtro por tipo de evento. Os dois vão à API.
- Toque no item abre `showCntRightDrawer`: pontos principais, ativos citados e a lista de fontes, cada uma com link.
- Item com `generated` verdadeiro mostra "Resumo gerado por IA a partir das fontes".
- Item do feed de reserva (sem tipo nem resumo) aparece como hoje.
- Raio-X: as 5 notícias mais recentes do ativo, com "Ver todas" levando a Notícias filtrada pelo ativo.

## Onda 2 · Agenda e controle

Dono: `MN/presentation/pages/news_focus_page_calendar.dart`, `F/assets/presentation/widgets/security_raiox_pane_layout.dart` (só o cabeçalho), arquivos novos `F/assets/presentation/widgets/ownership_section.dart` e `F/assets/presentation/bloc/ownership_bloc.dart`.

- Calendário: resultado com "confirmada" ou "estimada"; resultado publicado ganha o estado; data remarcada mostra a anterior. Categoria nova "Subscrições", com o período de negociação do direito e o preço.
- Cabeçalho do Raio-X: "Resultado em dd/mm" e, se for o caso, "estimada".
- Seção "Controle" no Raio-X:
  - Administradores: barras mensais de 24 meses, compras para cima e vendas para baixo, por grupo (controlador, conselho, diretoria). Sem cor de ganho e perda.
  - Acionistas: os 15 maiores, com percentual total; Free float em destaque; data de referência.

## Onda 3 · Alertas e avisos

Dono: `F/explore_fire_tax/presentation/pages/explore_page_alerts.dart`, `F/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart`, a parte de alertas de `lib/app/app.dart`, `lib/app/portfolio_overview.dart` e `lib/app/router/app_router.dart`, a pasta nova `F/notices/presentation/`, o arquivo novo `lib/core/notifications/push_service.dart`, o sino em `lib/core/widgets/app_shell.dart`, e a configuração de plataforma (`android/`, `ios/`, `web/firebase-messaging-sw.js`).

- A avaliação de alerta no aparelho sai. O estado do alerta (ativo, disparado, com hora e preço) vem do Firestore.
- Formulário: regras atuais mais "Alta no dia maior que", "Queda no dia maior que" e "Provento anunciado" (sem valor). Qualquer ticker do catálogo, não só da carteira.
- Alerta disparado aparece com hora e preço e o botão "Reativar".
- Limite de 50 ativos; ao chegar nele, o formulário explica e não cria.
- Sino no cabeçalho com contador de não lidos. Abre a caixa de avisos em `showCntRightDrawer`: lista por data, toque leva ao Raio-X do ativo e marca como lido; "Marcar todos como lidos".
- Push: a permissão é pedida ao criar o primeiro alerta, depois de uma frase que explica o motivo. Negada, o app não pede de novo; a tela de alertas mostra como ligar nas configurações do sistema.
- O registro do aparelho é gravado em `devices` ao conceder a permissão e a cada troca; apagado ao sair da conta.
- Toque no push abre o Raio-X do ativo, por rota do `GoRouter`.
- A rota `/avisos` existe para o link direto e abre a mesma caixa.
- O alerta de exemplo do visitante (ITUB4) sai.

## Onda 4 · Opções e curva de juros

Dono: arquivos novos `F/assets/presentation/widgets/options_section.dart`, `options_drawer.dart` e `F/assets/presentation/bloc/options_bloc.dart`; `MN/presentation/widgets/bcb_macro_section.dart` (só a curva).

- Raio-X, visão Técnica: "Volatilidade implícita" com o valor, o IV Rank e a data do pregão; botão "Opções".
- Painel lateral: seletor de vencimento; `CntSegmentedTabs` com Calls e Puts; tabela com Strike, último, Volatilidade implícita, Delta e Contratos em aberto; a linha do strike mais próximo do preço do ativo vem marcada. Série sem volatilidade mostra "—".
- Ativo sem opções: a seção não aparece.
- Curva de juros: linha da taxa prefixada por prazo; juro real e inflação implícita só nos pontos em que vierem; data de referência; sai o estado "Curva de juros indisponível" quando houver pontos.

## Validação

O bloco "Validação" de `brapi-fundamentos/design.md` deste repositório. Onda 3, em aparelho: Android e iOS recebem o push de um alerta de teste com o app fechado; Web com o app aberto em outra aba.
