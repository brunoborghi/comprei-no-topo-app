# Tarefas

## 0. Aprovação visual (antes de qualquer outra tarefa)
- [x] 0.1 Ler `direcao-visual.md` e os arquivos de `prototipo/`.
- [x] 0.2 Componentes `CntJourneyPin`, `CntJourneyTimeline`, `CntStoryStage`, `CntMonthDots` e `CntMiniBars` em `lib/core/widgets`, com história no Widgetbook e imagens de referência; estilos de cartaz que faltarem em `CntTextStyles`, com o contrato republicado.
- [x] 0.3 Página Travessia e cartão de compartilhar montados com os dados fictícios do protótipo, sem motor e sem carteira.
- [x] 0.4 Capturas em `evidencias/etapa-0/`: 390, 768 e 1440 px, claro e escuro, com e sem valores ocultos, nas duas vozes; e o cartão de compartilhar.
- [x] 0.5 **Parar e pedir a aprovação do responsável.** As tarefas 1 em diante só começam depois dela. Ajustes pedidos são feitos aqui.

## 1. Motor
- [x] 1.1 Entidades `JourneyPin`, `JourneyKind`, `JourneyGroup`, `JourneyInput`, `JourneyYear` em `lib/features/journey/domain/entities/` (Dart puro, `Equatable`).
- [x] 1.2 `JourneyEngine.pins` com as cinco regras de `design.md` 3. Um teste por linha da tabela e por detalhe: topos seguidos, mês nulo, leitura incompleta, 29 de fevereiro, empate de datas.
- [x] 1.3 Situação "provento recebido" em um ponto único de `dividends/domain`, usado pelo motor e por `MagicNumberService` (teste de que o Magic Number não mudou).
- [x] 1.4 `summarizeYear` com os campos de `design.md` 4. Testes: ano sem ano anterior, ano corrente incompleto, empate em mais comprado, ano sem proventos.

## 2. Estado
- [x] 2.1 `JourneyBloc` (eventos: leitura da carteira, troca de ano; estados selados: carregando, vazio, parcial, pronto, falha). `bloc_test` de cada transição e da troca de titular.
- [x] 2.2 Registro na DI e composição em `lib/app`, com a página observando `PortfolioFeed` por seletor.

## 3. Página
- [x] 3.1 Destino, rota e `mobileOverflow`; contagens dos testes de navegação atualizadas.
- [x] 3.2 Página ligada ao estado: seletor de ano, palco, índice, linha do tempo dos marcos e os cinco estados.
- [x] 3.2a Movimento de entrada uma vez por visita e nada animado com movimento reduzido (teste de widget com `MediaQuery.disableAnimations`).
- [x] 3.3 Textos nas duas vozes em `CntVoiceCopy` (teste das duas versões por tipo).
- [x] 3.4 Valores ocultos e `Semantics` (teste: nenhum `R$` na árvore nem nos rótulos com a máscara ligada).
- [x] 3.5 Compartilhar: cartão 1080 × 1350 e entrega pelo contrato de arquivos (teste de que o cartão não tem reais, quantidades nem tickers).
- [x] 3.6 Testes de widget em 390, 768, 1200 e 1440 px, nos dois temas, com escala de texto 200%.

## 4. Especificação e documentos
- [x] 4.1 `openspec validate travessia-1-motor-e-retrospectiva --strict` válido.
- [x] 4.2 `AGENTS.md`: `journey/` na árvore de funcionalidades e um item "Travessia" na seção de identidade visual com as três regras de produto.
- [x] 4.3 `docs/arquitetura-e-design.md`: seção "Travessia" com a origem dos dados e a proibição de rede nesta etapa.

## 5. Verificação
- [ ] 5.1 Comandos de `tool/contracts/README.md` ("Verificação local"), todos verdes.
- [x] 5.2 Capturas por teste em `evidencias/`: página em 390 e 1440 px, claro e escuro, com e sem valores ocultos, e o cartão de compartilhar.
- [ ] 5.3 Conferência manual com a carteira real do responsável: cada marco e cada número da retrospectiva de 2026 bate com Proventos e com a Visão geral.

## Critérios de aceite
- Com a carteira carregada, abrir `/travessia` não dispara nenhuma requisição.
- Os marcos são os mesmos em duas leituras seguidas da mesma carteira (ids estáveis).
- Com leitura incompleta não aparece marco algum.
- Com valores ocultos não há valor em reais na tela, no leitor de tela nem na imagem compartilhada.
- O responsável aprovou as capturas da etapa 0, e as capturas finais correspondem a elas.

## Desvios
Etapa 0:

- **Marcos e telas do protótipo.** A página mostra só os cinco tipos de marco e as sete telas desta mudança. Ficaram de fora do protótipo os marcos de topos por ativo, renda e hábitos e as telas "Topos superados" e "Maior travessia". Por isso o total é 6 marcos, e não 11. O protótipo não tem números de 2023, então o seletor vai de 2024 a 2026. Os números são de protótipo e não passaram pelo motor.
- **Cartão de compartilhar.** É desenhado em 360 × 450 e exportado a 3x, o que dá 1080 × 1350. Assim usa os estilos do tema, sem tamanhos próprios. Os rótulos ficaram "proventos sobre 2025" e "de novo topo", para caberem em uma linha.
- **Estilos novos.** `posterXl`, `poster`, `posterSm`, `lead`, `figure` e `heading`. O eixo `opsz` para em 96, o limite do arquivo da fonte. `CntAmountSize` ganhou `posterXl`, `posterSm` e `figure`, e a imagem de referência de `CntAmount` mudou.
- **`CntMonthDots` e `CntMonthStrip`.** Já existia `CntMonthStrip`, com cursor, tabela e meses previstos. `CntMonthDots` ficou separado por ser um grafismo sem interação, pedido por nome na direção visual.
- **Peças de apoio não previstas.** `CntJourneyHead` (a cabeça do alfinete sozinha), `CntEntrance` (a entrada única, na lista de exceções do catálogo), `cnt_dot_grid.dart` e `cnt_smooth_path.dart`. `CntPageScaffold` ganhou `slivers`, para a linha do tempo ser preguiçosa.
- **Palco.** Todas as telas ocupam a altura da maior, para o índice não se mover. Voltar na primeira leva à última, como no protótipo. O conteúdo sobe levemente a cada troca de tela. `CntMiniBars` ganhou as iniciais dos meses.
- **`newSummit`.** O marco de um mês usa o texto da tabela de `design.md` 6, sem o ponto final de `newSummit`. Os outros títulos de marco também não têm ponto.
- **Movimento.** O registro da entrada única em `openspec/flutter-overrides.md` foi feito nesta etapa.
- **Capturas.** Mostram só a página, sem a moldura do app, porque a rota é da tarefa 3.1. Com valores ocultos, o palco está na tela de proventos, a que tem dinheiro. No app, o cabeçalho da moldura também mostra o nome da página: decidir na 3.1 se o título se repete.
- **Imagens de referência.** Foram geradas no Windows. Se o CI em Linux as desenhar diferente, vale a do CI.

Etapa 1 em diante:

- **Leitura completa.** `complete` é verdadeiro quando a leitura traz a revisão, que a origem de dados só preenche depois de a API confirmar `coverage.complete`. Não usa `incomeBook.complete`: ele é falso em produção para a carteira toda e deixaria a página sempre parcial.
- **Lista de proventos com limite.** A API devolve até 500 proventos, do mais recente ao mais antigo. Com 500, a lista pode estar cortada: não há marco de primeiro provento, e o maior pagador e a variação do ano aberto só existem para os anos cobertos por inteiro. Os totais mensais não têm esse limite.
- **Variação dos proventos no ano aberto.** Compara com o ano anterior até o mesmo dia, como Proventos, e a tela diz "Sobre o mesmo período de". `design.md` 4 pede só "contra o ano anterior", e meio ano contra um inteiro pareceria queda. O cartão de compartilhar mantém "proventos sobre 2025".
- **Datas.** O recorde do mês corrente usa o dia de hoje, não o fim do mês, que ainda não chegou. O dia é o de Brasília. Transação cancelada ou futura não conta.
- **Campos a mais.** `JourneyPin.since` guarda o começo da sequência de topos ("Agosto a outubro"). `JourneyYear` traz também o mês do topo, os meses de saldo e de proventos e os anos investindo, que as telas aprovadas usam.
- **Aportes sem dado.** Se nenhum mês da história informa entrada de dinheiro, a tela de aportes não existe. "Zero de 12" afirmaria o que a origem não disse.
- **Rentabilidade do ano.** A leitura não entrega o retorno do ano civil. Pela regra de `design.md` 4, o cartão não existe.
- **Textos do ano aberto.** A distância do topo diz "O ano está no topo" enquanto o ano não termina.
- **Cabeçalho do app.** Por decisão do responsável, ele não repete "Travessia" (`AppDestination.titleInPage`). Por isso o título de cartaz aparece em todos os estados.
- **Página e conteúdo.** `JourneyPage` é a rota e liga o estado. O desenho aprovado passou para `JourneyContent`, que o Widgetbook usa com a fixture.
- **Capturas finais.** Estão em `evidencias/final/`, com a moldura do app e uma carteira fictícia que passa pelo motor. Tem mais marcos que o protótipo, porque a história começa em 2023.
- **5.1 aberta.** `tool/architecture/check.cjs` e `tool/contracts/check.cjs` não rodaram: falta o módulo `js-yaml` nesta máquina.
- **5.3 aberta.** Depende da carteira real do responsável. Proventos concilia parte dos valores com uma referência externa, então a soma do ano pode diferir da série mensal usada aqui: conferir esse número primeiro.

Página com abas:

- **Abas.** Linha, Topos, Renda, Hábitos e Retrospectiva ficam em `CntUnderlineTabs`, que ganhou a variante `display`. A aba vai em `?tab=`. Sem fonte de dados para a Linha, a página abre na Retrospectiva.
- **Fontes.** Cada aba nova lê `JourneySources`. No app ainda não há fonte ligada, e a aba mostra um vazio. `design.md` das mudanças 2 e 4 não define o vazio da Linha nem o de Hábitos: ficaram "Nenhum saldo mensal no histórico" e "Nenhum aporte no histórico".
- **Resumo do alto.** "Topos superados" e "de constância" saem das fontes de Topos e de Hábitos, e não aparecem sem elas.
- **Cartão de compartilhar.** No ano aberto, o rótulo é "proventos sobre o mesmo período de 2025", e quebra em até três linhas.
- **Capturas.** Estão em `evidencias/abas/`, com os dados fictícios. As de `evidencias/final/` são da página sem abas.
