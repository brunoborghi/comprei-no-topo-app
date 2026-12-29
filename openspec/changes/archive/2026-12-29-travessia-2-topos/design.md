# Desenho

A aparência segue `../2026-12-29-travessia-1-motor-e-retrospectiva/direcao-visual.md` (seções 5, "Linha" e "Topos", e 6). Onde este arquivo e aquele divergirem sobre aparência, vale aquele.

## 1. Travessia de uma compra (domínio de Ativos)

Arquivo novo: `lib/features/assets/domain/services/purchase_crossing.dart`. Função pura `readCrossings(PurchaseReading reading, List<CandleBarEntity> candles, {required bool holding})`, que devolve um `PurchaseCrossing` por compra com `nearTop == true` e `adjustedPrice` não nulo. Reaproveita a ordenação e o dia da vela de `purchase_reading.dart`; não duplica o ajuste de desdobramento.

Seja `paid` o preço ajustado e `closes` os fechamentos dos pregões **depois** do dia da compra.

| Situação | Regra | Dados |
|---|---|---|
| `crossing` (em travessia) | o último fechamento é menor que `paid` e `holding` é verdadeiro | `days` = dias corridos da compra à última vela; `gapPct` = (último ÷ `paid` − 1) × 100 |
| `overcome` (superado) | o último fechamento é maior ou igual a `paid`, houve fechamento abaixo de `paid`, e `days` ≥ 30 | `overcomeOn` = primeiro pregão depois do último fechamento abaixo de `paid`; `days` = da compra a `overcomeOn`; `gainPct` = (último ÷ `paid` − 1) × 100 |
| `held` (nunca ficou abaixo) | nenhum fechamento abaixo de `paid`, ou a volta levou menos de 30 dias | |
| `closed` (posição encerrada) | o último fechamento é menor que `paid` e `holding` é falso | |
| sem avaliação | a compra não tem `nearTop` avaliado (antes da primeira vela, moeda diferente, preço fora da tolerância) | fica fora, e a contagem de não avaliadas é informada |

"Menor" usa a mesma folga de ponto flutuante de `purchase_reading.dart` (1e-9 relativo). O limite de 30 dias evita chamar de travessia uma oscilação de poucos pregões.

## 2. Quedas atravessadas (domínio de Ativos)

No mesmo arquivo, `readDrops(transactions, candles)` devolve os episódios de queda de um ativo enquanto havia posição.

- **Pico**: o maior fechamento desde a primeira compra (ou desde o fim do episódio anterior), com quantidade em carteira maior que zero.
- **Episódio**: começa no pico quando um fechamento posterior fica em 80% do pico ou menos. Termina na **recuperação**, o primeiro fechamento maior ou igual ao pico.
- Preços das transações e quantidades seguem a escala de hoje, com o mesmo fator de desdobramento de `purchase_reading.dart`.

Para cada episódio **recuperado**:

- `held` é verdadeiro se não houve `TransactionType.venda` do ativo entre o pico e a recuperação e a quantidade ficou acima de zero o tempo todo.
- `boughtDuring` conta as compras feitas em pregão com fechamento em 80% do pico ou menos.

Episódio ainda aberto não gera marco. O marco só existe depois da recuperação: assim ele premia a paciência que deu certo de fato, sem prometer nada no meio da queda.

## 3. Marcos novos (`JourneyKind`, grupo `tops`)

| `kind` | Quando | `date` | `id` | Dados |
|---|---|---|---|---|
| `topOvercome` | compra com situação `overcome` | `overcomeOn` | `top/<ticker>/<aaaa-mm-dd da compra>/<n>` | `ticker`, `count` = dias, `pct` = `gainPct` |
| `heldThroughDrop` | episódio recuperado com `held` | recuperação | `held/<ticker>/<aaaa-mm-dd do pico>` | `ticker`, `count` = dias do pico à recuperação, `pct` = profundidade (negativa) |
| `boughtTheDrop` | episódio recuperado com `boughtDuring` > 0 | recuperação | `dip/<ticker>/<aaaa-mm-dd do pico>` | `ticker`, `count` = compras |

`<n>` distingue duas compras do mesmo ativo no mesmo dia, pela ordem do histórico.

O motor de `travessia-1` passa a receber, além de `JourneyInput`, a lista opcional de resultados por ativo (`crossings`, `drops`). Sem ela, devolve só os marcos de `travessia-1`. Os marcos de topos chegam aos poucos, conforme as velas carregam.

## 4. Carregamento das velas

Caso de uso `LoadJourneyCandles` em `lib/features/journey/domain/usecases/`, sobre o caso de uso de velas que já existe (`lib/features/market_news/domain/usecases/load_market_candles.dart`), fornecido pela composição.

- **Quais ativos**: os que têm ao menos uma compra, são cotados em bolsa e não são de curva personalizada. No máximo 40, pelos de compra mais recente. Os demais são contados como "não avaliados".
- **Período**: diário, 5 anos (o máximo da rota). Compra anterior à primeira vela fica sem avaliação.
- **Concorrência**: três requisições em voo. Sem repetição automática.
- **Dono e ciclo**: o `JourneyBloc`. Começa quando a página fica visível e a carteira está pronta. Sair da página, trocar de titular ou revogar a sessão cancela as requisições pendentes e descarta respostas atrasadas. Conferir o ticker da resposta contra o pedido.
- **Reuso**: resultado guardado em memória por titular, geração da sessão e revisão do livro. Voltar à página na mesma sessão não refaz as chamadas. Nada é gravado no aparelho.
- **Sem timer**: é uma leitura única por visita. Atualizar é ação explícita ("Reavaliar").
- **Falha por ativo**: o ativo fica como "não avaliado" com a ação de tentar só os que falharam. O que já carregou permanece.
- **Progresso**: "Avaliando 12 de 31 ativos", em um `BlocSelector` próprio, para não reconstruir a lista a cada resposta.

Custo: uma chamada por ativo por sessão, no máximo 40. Registrar no PR a medição com a carteira real (quantidade de chamadas e tempo total).

## 5. Página Travessia: três abas

`CntSegmentedTabs`, com conteúdo montado só quando a aba é aberta: **Linha** (inicial), **Topos**, **Retrospectiva** (o conteúdo de `travessia-1`).

### Linha

`CntSummitChart` com a série mensal da carteira (`WealthHistory.ofSnapshot`), o mesmo dado da Visão geral, e os marcos em `pins`.

- O comentário de `CntSummitChart.pins` diz "só no gráfico de uma posição; no da carteira inteira seriam dezenas". Esta mudança revê essa decisão **só para a página Travessia**: os marcos são agrupados **por mês**, um alfinete por mês com a contagem. Atualizar o comentário. A Visão geral continua sem alfinetes.
- Os alfinetes da página usam `CntJourneyPin` (de `travessia-1`): glifo por grupo, contagem quando o mês tem mais de um marco, hastes de duas alturas alternadas. `CntSummitChart` é estendido em `lib/core/widgets/charts/` para recebê-los, para as faixas por ano e para a leitura mês a mês, com a história e as imagens de referência atualizadas (`node tool/design/catalog_check.cjs`). O alfinete de compra perto da máxima do gráfico de posição não muda.
- **Leitura mês a mês**: o ponteiro (ou o dedo arrastado) marca um mês com uma linha vertical e um ponto, e o bloco do alto mostra o mês, o patrimônio dele e a distância para o topo; ao sair, volta ao valor de hoje. O estado do ponteiro fica isolado em `ValueNotifier` ou `BlocSelector` próprio.
- Filtro por grupo acima do gráfico: Todos, Topos, Marcos. (Hábitos entra em `travessia-4`.)
- Tocar um alfinete seleciona o mês: os marcos dele aparecem na faixa inferior do bloco do gráfico, sem abrir painel. O alfinete mais recente vem selecionado.
- Movimento: só a entrada de `direcao-visual.md` 6 (a linha se revela, os alfinetes entram em sequência), uma vez por visita. `RepaintBoundary` no gráfico. `isMasked` repassado.
- Abaixo do gráfico, `CntJourneyTimeline` com os marcos de toda a história, agrupados por ano, mais recente primeiro, com o mesmo filtro.

### Topos (o museu)

Abertura com a frase "n superados, n em travessia." em cartaz, a maior travessia e as compras não avaliadas ao lado. Depois duas seções, cada uma uma grade de `CntCrossingFrame`:

- **Em travessia**, da mais funda para a mais rasa.
- **Superados**, do mais recente para o mais antigo.

Cada peça traz o número de ordem, o percentual (`gapPct` ou `gainPct`), o ticker, o grafismo, a duração em cartaz, a frase da situação e "Compra em … · pago …". O grafismo usa as velas já carregadas daquele ativo, do dia da compra até a última, reduzidas a no máximo 60 pontos por amostragem uniforme (função pura no domínio de `journey`, com teste). Nenhuma requisição nova.

Tocar a peça abre o Raio-X por `AssetDestinations` (`lib/shared/portfolio/asset_destinations.dart`). Rodapé: "n compras não avaliadas", com a explicação na ajuda (anteriores ao histórico de preços, ou fora dos 40 ativos).

Vazio: "Nenhuma compra perto da máxima." Não é erro e não ganha ilustração de falha.

Preço pago e quantidade são mascaráveis. Percentual, datas e durações ficam visíveis.

## 6. Raio-X

No bloco de compras do Raio-X, cada compra perto da máxima ganha a situação: "Superada em 14 meses", "Em travessia há 5 meses" ou nada (para `held` e `closed`). O Raio-X já tem as velas: chama `readCrossings` direto, do próprio domínio de Ativos. `assets` **não** importa `journey`.

## 7. Lembrança na Visão geral

Serviço puro `JourneyRecall.pick(pins, transactions, assets, now, seen)` em `journey/domain/services/`. Devolve no máximo uma lembrança, por esta prioridade:

1. Marco com `date` nos últimos 7 dias.
2. Aniversário de compra: uma compra feita há exatamente n anos (folga de 3 dias para cada lado), com a variação desde então calculada **sem velas**: preço atual do ativo na carteira contra o preço pago ajustado por desdobramento. Só entra se a variação for positiva. Uma compra que ainda perde não vira lembrança.
3. Nada.

A Visão geral não dispara o carregamento de velas. Ela usa só os marcos de `travessia-1` e as lembranças do item 2.

Exibição: uma linha logo abaixo do cabeçalho da Visão geral, com o glifo do grupo em uma cabeça de alfinete, o texto, o atalho "Ver na Travessia" e um botão de fechar (`CntPressable`, rótulo acessível "Dispensar"). Fechar grava o `id` em `DevicePreferences` (chave nova `comprei_no_topo_journey_seen`, lista com prefixo do titular, limite de 200, no adaptador `lib/core/data/shared_device_preferences.dart`). Uma lembrança dispensada não volta. Sem lembrança, a linha não ocupa altura.

A Visão geral é de `portfolio` e não pode importar a apresentação de `journey`: a linha entra como espaço preenchido pela composição em `lib/app/portfolio_overview.dart`, como o painel de Mercado.

## 8. Retrospectiva

Dois cartões a mais em `JourneyYear`, só quando as velas já carregaram: `topsOvercome` (superados no ano) e `longestCrossingDays` (a maior travessia concluída no ano).

## 9. Textos (`CntVoiceCopy`)

| Fato | Seco | Descontraído |
|---|---|---|
| `topOvercome` | Topo superado em n meses | n meses de fé. Valeu |
| Em travessia | Em travessia há n meses | n meses e contando. Segura |
| `heldThroughDrop` | Posição mantida em queda de n% | Mão de aço. Ou esqueceu a senha |
| `boughtTheDrop` | Compra durante queda de n% | Comprou na baixa. Para variar |
| Aniversário de compra | Há n anos você comprou X. Hoje está n% acima | Há n anos você comprou X. Era o topo? Não era |
| Museu vazio | Nenhuma compra perto da máxima | Nenhum topo. Isso é suspeito |
| Cabeçalho do museu | n superados, n em travessia | n vencidos, n em andamento |

Durações abaixo de 60 dias aparecem em dias; acima, em meses inteiros.

## 10. Fora desta mudança

Trilha da renda, hábitos, gravação no Firestore, IA, alfinetes no gráfico da Visão geral, rota nova na API. Se a medição do item 4 mostrar mais de 15 segundos para a carteira real, registrar em Desvios e propor, em mudança própria, uma rota que entregue as travessias calculadas no servidor.
