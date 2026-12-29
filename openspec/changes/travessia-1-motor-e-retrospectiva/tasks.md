# Tarefas

## 0. Aprovação visual (antes de qualquer outra tarefa)
- [ ] 0.1 Ler `direcao-visual.md` e os arquivos de `prototipo/`.
- [ ] 0.2 Componentes `CntJourneyPin`, `CntJourneyTimeline`, `CntStoryStage`, `CntMonthDots` e `CntMiniBars` em `lib/core/widgets`, com história no Widgetbook e imagens de referência; estilos de cartaz que faltarem em `CntTextStyles`, com o contrato republicado.
- [ ] 0.3 Página Travessia e cartão de compartilhar montados com os dados fictícios do protótipo, sem motor e sem carteira.
- [ ] 0.4 Capturas em `evidencias/etapa-0/`: 390, 768 e 1440 px, claro e escuro, com e sem valores ocultos, nas duas vozes; e o cartão de compartilhar.
- [ ] 0.5 **Parar e pedir a aprovação do responsável.** As tarefas 1 em diante só começam depois dela. Ajustes pedidos são feitos aqui.

## 1. Motor
- [ ] 1.1 Entidades `JourneyPin`, `JourneyKind`, `JourneyGroup`, `JourneyInput`, `JourneyYear` em `lib/features/journey/domain/entities/` (Dart puro, `Equatable`).
- [ ] 1.2 `JourneyEngine.pins` com as cinco regras de `design.md` 3. Um teste por linha da tabela e por detalhe: topos seguidos, mês nulo, leitura incompleta, 29 de fevereiro, empate de datas.
- [ ] 1.3 Situação "provento recebido" em um ponto único de `dividends/domain`, usado pelo motor e por `MagicNumberService` (teste de que o Magic Number não mudou).
- [ ] 1.4 `summarizeYear` com os campos de `design.md` 4. Testes: ano sem ano anterior, ano corrente incompleto, empate em mais comprado, ano sem proventos.

## 2. Estado
- [ ] 2.1 `JourneyBloc` (eventos: leitura da carteira, troca de ano; estados selados: carregando, vazio, parcial, pronto, falha). `bloc_test` de cada transição e da troca de titular.
- [ ] 2.2 Registro na DI e composição em `lib/app`, com a página observando `PortfolioFeed` por seletor.

## 3. Página
- [ ] 3.1 Destino, rota e `mobileOverflow`; contagens dos testes de navegação atualizadas.
- [ ] 3.2 Página ligada ao estado: seletor de ano, palco, índice, linha do tempo dos marcos e os cinco estados.
- [ ] 3.2a Movimento de entrada uma vez por visita e nada animado com movimento reduzido (teste de widget com `MediaQuery.disableAnimations`).
- [ ] 3.3 Textos nas duas vozes em `CntVoiceCopy` (teste das duas versões por tipo).
- [ ] 3.4 Valores ocultos e `Semantics` (teste: nenhum `R$` na árvore nem nos rótulos com a máscara ligada).
- [ ] 3.5 Compartilhar: cartão 1080 × 1350 e entrega pelo contrato de arquivos (teste de que o cartão não tem reais, quantidades nem tickers).
- [ ] 3.6 Testes de widget em 390, 768, 1200 e 1440 px, nos dois temas, com escala de texto 200%.

## 4. Especificação e documentos
- [ ] 4.1 `openspec validate travessia-1-motor-e-retrospectiva --strict` válido.
- [ ] 4.2 `AGENTS.md`: `journey/` na árvore de funcionalidades e um item "Travessia" na seção de identidade visual com as três regras de produto.
- [ ] 4.3 `docs/arquitetura-e-design.md`: seção "Travessia" com a origem dos dados e a proibição de rede nesta etapa.

## 5. Verificação
- [ ] 5.1 Comandos de `tool/contracts/README.md` ("Verificação local"), todos verdes.
- [ ] 5.2 Capturas por teste em `evidencias/`: página em 390 e 1440 px, claro e escuro, com e sem valores ocultos, e o cartão de compartilhar.
- [ ] 5.3 Conferência manual com a carteira real do responsável: cada marco e cada número da retrospectiva de 2026 bate com Proventos e com a Visão geral.

## Critérios de aceite
- Com a carteira carregada, abrir `/travessia` não dispara nenhuma requisição.
- Os marcos são os mesmos em duas leituras seguidas da mesma carteira (ids estáveis).
- Com leitura incompleta não aparece marco algum.
- Com valores ocultos não há valor em reais na tela, no leitor de tela nem na imagem compartilhada.
- O responsável aprovou as capturas da etapa 0, e as capturas finais correspondem a elas.

## Desvios
(preencher na execução)
