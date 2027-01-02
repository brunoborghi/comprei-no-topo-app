# Design: Entrada em travessia

Referência visual e de comportamento: [prototipo/index.html](prototipo/index.html). Onde este texto e o protótipo divergirem, vale este texto. O protótipo é HTML só para decidir o desenho: nada dele entra no app, e as miniaturas dele são desenhos, não os componentes reais.

## Decisões do Bruno (01/01/2027)

| # | Decisão | Escolha |
|---|---|---|
| B1 | Personagem | Caminhante com o alfinete como cajado |
| B2 | Plataforma | Flutter. Longa na Web e no tablet; no app instalado do celular abre na Chegada |
| B3 | Demonstração | Componentes reais com carteira fictícia |
| B4 | Quem não está na lista | Só entrar, por convite. Sem pedido de acesso e sem mudança na API |
| B5 | Formato | Palco fixo; a rolagem move a câmera |
| B6 | Identidade | O caminhante é "você": sem nome, texto em segunda pessoa |
| B7 | Acesso | "Entrar" fixo no cabeçalho e cartão na Chegada |
| B8 | Profundidade | Paradas, índice e painel de detalhe |
| B9 | Direção visual | Aurora: céu que muda por parada, três cadeias de montanhas em paralaxe, brilho na linha e sol nascendo na Chegada. Escolhida no protótipo entre Noite, Aurora, Contorno e a versão sóbria |
| B10 | Chegada | O caminhante fica feliz: braços para o alto, sorriso e faíscas |

B9 e B10 revogam, só para a entrada, o descarte de montanhas, brilho, paralaxe e céu feito em `entrada-paisagem` (D2 de lá). O resto do app continua sem eles.

## Decisões do plano, confirmadas pelo Bruno em questionário (01/01/2027)

As sete foram revistas e mantidas. Alternativas recusadas: ativos reais na carteira de exemplo (P1), miniatura do palco respondendo ao ponteiro (P2), TradingView real com dados fixos no painel ou na parada (P3), abrir sempre na Partida (P4), tom descontraído por inteiro ou chave de duas vozes (P5), Administração como "Transparência" (P6) e o texto da página em HTML para buscadores (P7).

| # | Decisão | Motivo |
|---|---|---|
| P1 | Ativos da carteira de exemplo com códigos inventados (`TOPO3`, `CUME11`, `TRVS34`; ver D6) | Página pública com ativo real e resultado fictício pode ser lida como recomendação |
| P2 | Miniatura do palco não responde ao toque; a do painel responde ao ponteiro | Toque no palco precisa rolar a página e abrir o painel |
| P3 | Mercado na entrada sem WebView do TradingView | WebView antes do acesso pesa e o gráfico real pede dado da API |
| P4 | Quem já entrou neste aparelho abre na Chegada também na Web | Quem volta depois de sair quer o botão, não a história |
| P5 | Sem humor a mais: o tom é o do nome, como na entrada atual | `assinatura` já trata a entrada como lugar do humor do nome |
| P6 | Administração fora do índice | Área interna |
| P7 | Nada de SEO além de descrição e imagem de compartilhamento em `web/index.html` | O Flutter Web não é indexável; página HTML foi descartada em B2 |

## D1 · Estrutura da página

`LandingPage` é um `CustomScrollView` com dois trechos:

1. **Travessia:** `SliverMainAxisGroup` com o palco em `SliverPersistentHeader(pinned: true)` de altura igual à da janela, seguido de um espaçador com o percurso. O palco fica preso enquanto o percurso rola e sai com o grupo. Se o `SliverMainAxisGroup` não empurrar o cabeçalho preso ao fim do grupo na versão do Flutter em uso, a alternativa é o palco em `Stack` sobre a rolagem, transladado por `max(0, offset - percurso)`. Um teste de widget cobre o comportamento, qualquer que seja a forma.

   **Forma usada (onda 1):** `SliverMainAxisGroup`, com `PinnedHeaderSliver` no lugar de `SliverPersistentHeader`, que pediria um delegado para uma altura fixa. No Flutter 3.50.3 o grupo empurra o cabeçalho preso ao fim do percurso, e a alternativa em `Stack` não foi necessária. O teste é "o palco fica preso no percurso e sai com ele", em `landing_page_test.dart`.
2. **Índice:** "Tudo que o app faz" e o rodapé, em rolagem comum, sobre `canvas` do tema escuro.

Percurso: seis trechos entre as sete paradas. Cada trecho mede `0,9 × altura da janela`, entre `560` e `900` px.

O progresso `t`, de 0 a 6, é um `ValueNotifier<double>` alimentado pelo `ScrollController`. Só o pintor da cena, os painéis e a faixa o ouvem. A página não é reconstruída ao rolar.

### O palco

De cima para baixo, em camadas:

| Camada | Desktop (≥ 1200) e tablet | Celular (< 768) |
|---|---|---|
| Cabeçalho | 64 px: assinatura (`_Signature` atual) à esquerda, "Entrar" à direita | 56 px |
| Painéis | Do cabeçalho até 54% da altura. Duas colunas: texto e miniatura (máx. 440 px; tablet 336 px) | Do cabeçalho até 60% da altura. Uma coluna, sem miniatura; o cartão de acesso aparece na Chegada |
| Cena | Tela inteira, atrás. A linha ocupa a faixa de `57% + 24 px` da altura, com `28%` de altura | Faixa a partir de `63% + 24 px`, com `22%` |
| Faixa de paradas | 52 px no rodapé do palco, sete botões | Só o nome da parada ativa e seis marcas |

Janela baixa (menos de 760 px de altura): o título desce um papel (D5) e a miniatura limita a altura ao espaço do painel, com o conteúdo cortado por baixo com esmaecimento. O esmaecimento só aparece quando a miniatura passa do espaço: nas janelas de 1440 × 900, 1024 × 768 e 768 × 1024 ela cabe inteira (D6).

**Celular, medido na onda 1.** O cartão de acesso com o título e o texto da Chegada não cabe em 60% de uma janela de 844 px, e em 640 px nem o título cabe. O botão do Google tem prioridade: abaixo de 510 px de painel sai o texto, e abaixo de 430 px sai também a sobrelinha e o título (com erro no cartão, 90 px antes). No celular baixo, com menos de 760 px, o título desce mais um papel: `hero` na Partida e `display` nas outras paradas.

**Títulos.** As linhas são equilibradas, como no `text-wrap: balance` do protótipo, com largura máxima de 9,5 corpos. A Partida não tem miniatura, e o título usa as duas colunas.

### Paradas e câmera

As paradas ficam em `CntPinStory.stops`, na série de 0 a 1:

| Parada | Posição | Momento de `CntPinStory.moments` |
|---|---|---|
| Partida | `0,03` | Euforia |
| Euforia | `0,17` | Euforia |
| Topo | `0,34` (`peakX`) | Topo |
| Arrependimento | `0,56` (`troughX`) | Arrependimento |
| Paciência | `0,73` | Paciência |
| Novo topo | `0,93` | Novo topo |
| Chegada | `0,985` | Novo topo |

`CntTrek` (novo, Dart puro em `lib/core/widgets/cnt_trek.dart`) tem a conta:

- **Posição do caminhante:** com `i = floor(t)` e `f = t - i`, `g = clamp((f - 0,18) / 0,64)`, `posição = lerp(stops[i], stops[i+1], g²(3 - 2g))`. O caminhante fica parado nos 18% de cada ponta do trecho: é a pausa da parada.
- **Mundo:** largura `max(2,4 × L, 1900)` (celular: mínimo `1400`), com margem de `0,14 × L` de cada lado, em que `L` é a largura da janela.
- **Câmera:** `x do caminhante − 0,36 × L` (celular `0,42 × L`), limitada ao mundo.
- **Parada ativa:** `round(t)`.
- **Opacidade do painel `k`:** `clamp(1 − |t − k| × 2,6)`, com deslocamento vertical de `(k − t) × 26` px.

## D2 · A cena

`CntTrekScene` (`lib/core/widgets/cnt_trek_scene.dart`) é um `CustomPainter` com `repaint` no progresso e no ponteiro, dentro de `RepaintBoundary`. O fundo (D2.1) é pintado antes das camadas abaixo. Usa a série e `place` de `CntPinStory` e as marcas de `cnt_pin_marks.dart` e `paintHatchLines`, sem redesenhar o que `CntPinChart` já desenha. Cores só do tema (`context.cnt.graphite`, os papéis `pin`, `primary`, `positive`, `warning`, `topLevel` e os tokens novos de `CntAurora`).

**Forma usada (onda 2A).** `CntTrekScene` é um widget que traz o pintor, a `RepaintBoundary` e a leitura do movimento reduzido. O celular sai da largura dele, não de um parâmetro. Depois do fundo, tudo é desenhado nas coordenadas do mundo, para a hachura e os pontilhados andarem com a linha. Três diferenças do protótipo, vistas ao renderizar a entrada:

- **Alfinete fincado** na altura do cajado (1,1 × a do caminhante), e não a 40 px. A 40 px ele ficava atrás do corpo de quem o fincou, justamente na parada do Topo. Usa `paintPin`, com a bola do tamanho da do cajado.
- **"TOPO"** em `chromeText`, com sombra em `chrome`: em `chromeMuted` o rótulo sumia no laranja da Chegada.
- **Marcos** também na Partida e na Chegada, como diz o item 7. O protótipo os omitia.

Em ordem de pintura:

1. **O que falta andar:** a linha à frente do caminhante, pontilhada, em `chromeText` a 16%.
2. **Nível do topo:** depois do Topo, tracejado em `topLevel` do alfinete até o fim do mundo, com o rótulo "TOPO". O rótulo acompanha a borda esquerda da janela quando o alfinete sai de vista.
3. **Vale:** hachura na cor do alfinete, do topo até o caminhante, parando onde a linha volta a cruzar o topo (`CntPinStory.recross`).
4. **A linha andada:** `primary`, 3 px, com halo de 18 px na mesma cor a 85% e a área sob ela em degradê até transparente. O patrimônio é o rastro do caminhante.
5. **Proventos:** pontos em `positive` 16 px acima da linha, a cada `0,026` de `0,60` a `0,86`, conforme o caminhante passa.
6. **Acampamento:** barraca a traço em `0,748` e fogueira em `0,718`, com a chama em `warning`. A 35% de opacidade até o caminhante chegar a `0,67`.
7. **Marcos:** um losango de 8 px sob a linha em cada parada, exceto o Topo. Vazado antes, cheio em `primary` depois.
8. **Alfinete:** fincado no topo quando o caminhante chega, com halo de 18 px e a etiqueta "Você comprou aqui".
9. **Ponto de chegada:** o ponto e o anel do logotipo, 34 px à frente do caminhante, a partir de `0,975`, com halo de 25 px.
10. **Faíscas da chegada** (D3).
11. **Caminhante.**

### D2.1 · O fundo Aurora

Tudo é função da posição do caminhante (`x`, de 0 a 1) e do ponteiro. Nada depende do relógio.

**Céu.** Degradê vertical do alto até 90 px abaixo do horizonte, que fica no meio da faixa da linha. As cores são interpoladas entre estes pontos:

| `x` | Alto | Horizonte | Leitura |
|---|---|---|---|
| `0` | `#140C2A` | `#53308A` | Fim de tarde |
| `0,34` | `#1D0F33` | `#A04474` | Euforia: rosa |
| `0,56` | `#040406` | `#0F0F1B` | Vale: quase preto |
| `0,73` | `#0B0B20` | `#2A2F6A` | Paciência: noite azul |
| `1` | `#221851` | `#E07C5C` | Chegada: amanhecer |

**Estrelas.** 120 pontos em posições fixas, de raio 0,5 a 1,6 px, em `chromeText`. A opacidade de cada uma é multiplicada por `0,25 + 0,5 × noite`, com `noite = clamp((x − 0,28) / 0,24) × (1 − 0,75 × clamp((x − 0,88) / 0,1))`: acendem na queda e se apagam no amanhecer.

**Clarão da euforia.** Degradê radial rosa (`#FF76B4` a 28%), de 360 px, a 30% da largura, no horizonte. Some até `x = 0,45`.

**Sol.** `nascer = clamp((x − 0,62) / 0,36)`. Disco de 30 px (`#FFECC8`) a 70% da largura, que sobe de 70 px abaixo do horizonte a 100 px acima. Clarão radial de 420 px: `#FFD696` a 75% no centro, `#F78C6E` a 40% em um quarto do raio, transparente na borda. Disco e clarão têm opacidade `nascer`.

**Montanhas.** Três cadeias pintadas de trás para a frente, cada uma preenchida com a cor do horizonte misturada a `chrome` e com o cume riscado em 1 px (horizonte clareado em 35%, opacidade `0,10 + 0,14 × nascer`):

| Cadeia | Paralaxe | Altura (parte da janela) | Escala (px) | Semente | Mistura com `chrome` | Base abaixo do horizonte |
|---|---|---|---|---|---|---|
| Fundo | `0,10` | `0,30` | 520 | 1,3 | 42% | 30 px |
| Meio | `0,22` | `0,22` | 380 | 4,1 | 66% | 64 px |
| Frente | `0,42` | `0,15` | 300 | 7,7 | 86% | 98 px |

Perfil: `0,58 × (1 − |sen(u + s)|) + 0,30 × (1 − |sen(2,13u + 2,7s)|) + 0,12 × (1 − |sen(4,7u + s)|)`, com `u = (x da tela + câmera × paralaxe + ponteiro × paralaxe × 40) / escala`.

**Paralaxe do ponteiro.** `ponteiro` vai de −1 a 1 pela largura da janela. Desloca as montanhas (acima), as estrelas em 5 px e o sol em 6 px. Só existe com mouse; no toque é zero.

**Véus de leitura.** Um degradê horizontal de `chrome` a 62% até transparente, em 75% da largura, sobre a área dos painéis; e um vertical de transparente a 92% nos 130 px de baixo, sob a faixa de paradas. O texto dos painéis MUST manter contraste AA em todas as posições do céu: conferir no rosa da Euforia e no laranja da Chegada.

**Véu dos painéis, como ficou na onda 2A.** O degradê horizontal terminava num corte reto na altura da linha, visível em todas as paradas. Passou a ser uma elipse com centro no canto de cima à esquerda, com os mesmos 62% de `chrome` até 40% do raio e transparente na borda. Raios: a largura da janela (1,5 vez no celular) por 1,2 vez a distância até a linha. `landing_scene_test.dart` mede o contraste do texto real nas sete paradas e em seis janelas; sem o véu, falha no Novo topo e na Chegada.

**Tokens.** (Feito na onda 1. As opacidades de `sunGlow`, `sunRim` e `euphoriaGlow` já estão na cor: o pintor não as aplica de novo. O contrato passou a 5.1.0.) As cores do céu, do sol e do clarão não existem no tema. Entram em `lib/core/theme` como `CntAurora` (os cinco pares do céu, `sunDisc`, `sunGlow`, `sunRim`, `euphoriaGlow`), iguais nos dois temas. O contrato `design-tokens.json` é regenerado (`flutter test tool/design/publish_tokens.dart`) e `node tool/design/widget_tokens.cjs --update` é conferido.

**Movimento reduzido:** sem paralaxe do ponteiro. O céu continua seguindo a rolagem.

Continua proibido: animação em laço (estrela piscando, nuvem passando, sol pulsando) e banho de cor sobre os painéis.

## D3 · O caminhante

`CntHiker` (`lib/core/widgets/cnt_hiker.dart`): função de pintura que recebe o pé, a altura, a inclinação do terreno e a pose. História no catálogo com as seis poses e imagem de referência.

- **Desenho:** a traço, em `chromeText`, pontas redondas, espessura de 5,5% da altura. Cabeça cheia, tronco, duas pernas, dois braços e mochila em `primaryButtonBg`. Sem rosto até a Chegada (lá ganha o sorriso), sem cabelo, sem roupa. Altura: 58 px (celular 44 px).
- **Passo pela distância, não pelo relógio:** a fase do passo é `x no mundo / 11`. Parado na rolagem, parado na tela. É isso que mantém a regra de não ter animação em laço.
- **Inclinação:** o corpo gira `−0,3 ×` o ângulo do terreno, limitado a ±0,22 rad.
- **Poses:**

| Pose | Quando | Desenho |
|---|---|---|
| Com o cajado | Antes do Topo | O braço da frente segura o alfinete, mais alto que a cabeça, com a bola em `pin` |
| Sem o cajado | Depois de fincar | Os dois braços balançam com o passo |
| Sentado | A menos de `0,012` do vale e do acampamento | Quadril baixa, pernas para a frente |
| Cabisbaixo | Só no vale | Sentado, com ombro e cabeça para a frente |
| Feliz | `alegria = clamp((x − 0,962) / 0,02)` | Os dois braços sobem até 2,5 rad da vertical, as pernas abrem 0,32 rad, o passo para e um sorriso (arco em `chrome`) aparece na cabeça a partir de `alegria = 0,3` |

**Movimento reduzido:** a fase do passo é zero. As poses que pertencem a uma parada (sentado, cabisbaixo, feliz) continuam, porque são o lugar em que ele está, e não movimento.

O alfinete some da mão no mesmo quadro em que aparece fincado.

**Faíscas da chegada.** Seis estrelas de quatro pontas em volta da cabeça, com opacidade `alegria` e halo de 10 px, que se afastam 40% conforme a alegria cresce. Posições (px, a partir do topo da cabeça), raio e cor: `(−34, −18)` 5 `warning`; `(30, −30)` 6 `primary`; `(−14, −44)` 4 `primary`; `(44, 2)` 4 `warning`; `(−46, 10)` 3,5 `positive`; `(10, −58)` 3,5 `positive`.

**Exceção à regra da Travessia.** Dentro do app, a Travessia não comemora. Na entrada, o caminhante comemora ter chegado, não um resultado: a cena não tem valor em dinheiro, as faíscas são estáticas (função da rolagem) e não há confete nem modal. A regra do app não muda.

## D4 · Movimento, teclado e leitura

- **Nada anima sem a pessoa rolar ou mover o ponteiro.** Não há revelação na abertura nem laço. Os painéis não têm transição própria: a opacidade é função do progresso.
- **Faixa de paradas e "Entrar":** tocar numa parada leva a rolagem até ela com `CntMotion.deliberate`. Com movimento reduzido, salta.
- **Movimento reduzido:** o passo para (fase 0), a faixa e as teclas saltam, os painéis trocam sem deslocamento vertical e o ponteiro não move o fundo. A pose ainda muda com a parada: o caminhante senta no vale e no acampamento e comemora na Chegada. São figuras estáticas, e a cena continua seguindo a rolagem, porque é a pessoa que a move.
- **Teclado:** `PageDown`, `Espaço` e `↓` avançam uma parada; `PageUp`, `Shift + Espaço` e `↑` voltam; `Home` e `End` vão às pontas. A ordem do foco é: "Entrar", o painel ativo, a faixa de paradas, o índice. Um atalho "Pular para o acesso", visível só com foco, é o primeiro item.
  - Da Chegada em diante, as mesmas teclas rolam o índice, e `End` vai ao fim dele. `PageUp` volta até a Chegada antes de voltar uma parada.
  - Com um botão em foco, o espaço é do botão. Com `Ctrl`, `Alt` ou `⌘`, a tecla é do navegador.
  - O foco num item do palco não move a rolagem da página: o palco está preso, e a história voltaria ao começo. Com o texto grande, só o painel rola por dentro até o item.
- **Leitor de tela:** a cena é uma ilustração com uma descrição só. Cada painel é um contêiner com o título como cabeçalho; só o ativo entra na árvore de semântica. A faixa anuncia "Parada 3 de 7, Topo".
- **Desempenho do fundo:** as montanhas são calculadas a cada 6 px de largura. Se a rolagem cair de 60 quadros por segundo no Android intermediário, a cadeia do fundo e as estrelas passam a ser pintadas em uma imagem guardada, refeita só quando o céu muda mais de um tom.
- **Desempenho:** a miniatura só é montada para a parada ativa (opacidade acima de zero), dentro de `RepaintBoundary`. A cena pinta só os pontos da série que estão na janela.

## D5 · Texto

Fica em `lib/core/copy/cnt_landing.dart`. Os nomes dos recursos não são escritos ali: vêm de `AppDestination.label`, e um teste garante que toda área do índice com destino usa o rótulo da navegação.

| Parada | Sobrelinha | Título | Texto | Recursos |
|---|---|---|---|---|
| Partida | Investir é uma travessia | Todo mundo já comprou no topo. | Resposta, em `lead`: "O que importa é o que você faz depois." Apoio: "São cinco momentos, e o app tem um lugar em cada um. O caminhante é você." Dica: "Role para atravessar" | – |
| Euforia | 1 · Euforia | Todo mundo está comprando. | Você sobe junto. Antes do próximo passo, dá para olhar o terreno. | Mercado, Panorama de mercado, Explorar ativos |
| Topo | 2 · Topo | Você comprou aqui. | Acontece. O alfinete marca a data no gráfico, e a carteira passa a ter memória. | Meus ativos, Extrato, Importação e exportação |
| Arrependimento | 3 · Arrependimento | Dá vontade de vender tudo. | O vale é onde se decide pior. Aqui o app troca o susto por leitura. | Risco e metas, Bússola, Pendências |
| Paciência | 4 · Paciência | Quem ficou seguiu aportando. | Enquanto a linha não volta, a renda chega. E dá para contar. | Proventos, Imposto de Renda, Widget no Android |
| Novo topo | 5 · Novo topo | O topo antigo ficou para trás. | A Travessia guarda os marcos do caminho: o que você fez, não quanto ganhou. | Travessia, Independência financeira, Visão geral |
| Chegada | Sua vez | A sua linha começa aqui. | O caminho acima é o de todo mundo. O seu fica guardado depois de entrar. | Cartão de acesso |

Papéis: título da Partida em `poster` (`posterSm` em janela baixa e no celular); títulos das outras paradas em `posterSm` (`hero` em janela baixa e no celular); resposta em `lead`; sobrelinha em `primary`. O "Widget no Android" só aparece como recurso da parada fora do iOS; no iOS o terceiro recurso da Paciência é "Privacidade e aparência".

Cartão de acesso: título "Entrar"; texto "Use a conta Google autorizada. O acesso é por convite. Sua carteira é privada, e só você a vê."; botão "Entrar com Google" com a marca oficial. Saudação pela hora (`authGreeting`) mantida acima do título. O erro de acesso aparece no cartão; se a tentativa partiu do cabeçalho, a página vai à Chegada para mostrá-lo.

Os textos do painel de detalhe das 16 áreas (subtítulo, parágrafo e três itens cada) estão no objeto `FEATURES` do protótipo e são o ponto de partida. Antes de gravar, a onda 2C confere cada afirmação com a spec da área em `openspec/specs/` e corta o que o app ainda não faz. Nenhum texto promete resultado, e nenhum usa "garantido", "lucro" ou número de rentabilidade.

## D6 · Miniaturas e carteira de exemplo

- **Contrato:** `LandingShowcase`, em `lib/features/auth/presentation/models/landing_content.dart`, com `Widget? miniature(BuildContext, LandingFeature, {required bool large})`. A área `auth` não importa outras áreas. A implementação fica em `lib/app/landing.dart`, como `lib/app/journey.dart` faz com `JourneySources`, e chega ao portão por `AuthLoginGate(showcase:)` em `lib/app/app.dart`.
- **Dados:** `lib/shared/showcase/` recebe a carteira de exemplo, movida de `lib/widgetbook/catalog_fixtures.dart` e dos `journey_*_fixture.dart`. O catálogo passa a importar de lá: uma fonte só. Os ativos trocam para códigos inventados: `TOPO3` (ação), `CUME11` (FII), `TRVS34` (exterior) e "Tesouro IPCA+ 2035". Sem logotipo: o selo de letras.
- **Componentes:** seções reais, não a página inteira reduzida. Ponto de partida: os blocos `_OverviewFixture`, `_AssetsFixture`, `_DividendsFixture`, `_RiskFixture`, `_MarketFixture`, `_FireFixture` e `_TaxFixture` de `catalog_fixtures.dart` e as abas da Travessia com os dados de exemplo. Blocs de mentira, como o catálogo já faz. Nenhum repositório real, nenhum `Dio`, nenhum Firestore.
- **Uma miniatura por parada,** a do primeiro recurso: Mercado (cotação e velas de exemplo, sem WebView), Meus ativos, Risco e metas, Proventos, Travessia (aba Linha). No painel de detalhe, a miniatura é a do recurso aberto, maior. Áreas sem bloco pronto (Bússola, Extrato, Pendências, Panorama, Explorar, Importação, Privacidade, Widget) recebem o delas na onda 2B, ou o painel fica só com texto: nunca com desenho no lugar.
- **Altura no palco (onda 3):** a miniatura da parada recebe a altura que sobra no painel (`LandingLayout.miniatureRoom`) e dá ao gráfico o que resta dela, entre 72 e 210 px. Saem a leitura, os botões, as notas e a segunda seção; o texto não diminui. A do painel de detalhe continua inteira.
- **Uma carteira só (onda 3):** a Linha da Travessia saía de um protótipo próprio, de R$ 148.320. Agora ela deriva da carteira de exemplo e fecha em R$ 428.750,42, e os marcos saem das compras e dos proventos dela. Os dados de Topos, Renda, Hábitos e Retrospectiva continuam os do protótipo: só o catálogo e os testes os usam, e a entrada não os mostra.
- **Selo:** toda miniatura leva o selo "Carteira de exemplo" (`CntBadge`) no canto.
- **Toque:** no palco, `IgnorePointer`; tocar na miniatura abre o painel do recurso. No painel, o ponteiro passa (os gráficos respondem), e as ações que navegariam recebem `null`.
- **Tema:** as miniaturas seguem o tema ativo, como o cartão de acesso.

## D7 · Índice e painel de detalhe

- **Índice:** título "Tudo que o app faz" em `posterSm`; apoio "As mesmas áreas que você encontra no menu depois de entrar. Toque em qualquer uma para ver o que ela resolve." Grupos na ordem de `AppNavGroup`, mais "Em todo o app": Carteira (Visão geral, Bússola, Meus ativos, Proventos, Extrato, Risco e metas, Pendências), Mercado e notícias (Mercado, Panorama de mercado, Explorar ativos), Planejamento (Independência financeira, Travessia, Imposto de Renda), Em todo o app (Importação e exportação, Privacidade e aparência, Widget no Android). Cada item: nome e o `subtitle` do destino.
- **Rodapé:** "Acesso por convite. Sua carteira é privada, e só você a vê." e o botão "Entrar com Google".
- **Painel:** `showCntRightDrawer` (folha no celular), com o grupo, o nome, o subtítulo, o parágrafo, três itens e a miniatura grande. Recebe `surface: landing_feature`.
- **Navegador próprio (onda 3):** o portão fica no `builder` do `MaterialApp.router`, acima do roteador, e ali não há `Navigator` nem `Overlay`. No app, abrir o painel quebraria. `LandingRoute` (`landing/landing_route.dart`) dá à entrada um navegador de uma página só. O "voltar" do Android fecha o painel; sem painel, sai do app.

## D8 · Acesso

- **"Entrar" do cabeçalho:** botão contornado com a marca do Google e o texto "Entrar". Dispara `AuthSignInWithGoogleRequested` direto. Ocupado, mostra o carregamento no lugar da marca.
- **Por que sai do primeiro viewport o cartão:** a regra existia para ninguém procurar o botão. O "Entrar" do cabeçalho cumpre isso em todas as posições da rolagem, e a história fica com a tela.
- **Onde a página abre:** na Chegada quando `!kIsWeb` e a largura é menor que 768 px, ou quando o aparelho já teve sessão (`shared_preferences`, chave `landing.returning`, gravada no primeiro acesso concluído, lida e escrita por `DevicePreferences.returning`, que `app.dart` entrega ao portão). Nos outros casos, na Partida. Na Chegada, o cartão mostra "Conhecer o app", que leva à Partida.
- **Acesso restrito, boas-vindas e conferência de sessão:** sem mudança.

## D9 · O que cai de `auth_login_gate.dart`

`_SignInGateScreen`, `_GateLayout`, `_features`, `_PhoneStack`, `_FillOrScroll`, `_Pitch`, `_MomentStrip` e `_FeaturePill` saem. `_Signature`, `_AccessPanel` (vira o cartão da Chegada) e `_ForbiddenGateScreen` ficam; os dois primeiros mudam para `landing/`. `CntPinChart` continua em uso nas boas-vindas, sem mudança; a tela de acesso restrito usa `CntPinArt`. Depois da onda 1, `CntPinChart.moments`, `CntPinChart.scrub` e `CntPinStory.reached` não têm mais quem os use no app: ficam até a 2A decidir se aproveita algum, e saem na onda 3 se não. **Decisão da 2A:** a cena não aproveita nenhum, porque o momento da parada e o cursor não existem nela. Os três saíram: `reached` na 2A, `moments` e `scrub` na onda 3, com a história do catálogo e as linhas de `componentes.md` que os mostravam.

**Durante o acesso a página não pode ser remontada.** O portão tirava a tela de dentro de `CntWebRefresh` enquanto o acesso estava ocupado, e isso perderia a posição da rolagem de quem toca em "Entrar" no meio da história. A onda 1 mantém a mesma árvore e, nessa hora, puxar a página não atualiza nada.

## Encaixes para as ondas seguintes

| Encaixe | Onde | Quem usa |
|---|---|---|
| `LandingScene(progress:, pointer:)` | `landing/landing_scene.dart`: trocar o pintor provisório por `CntTrekScene`. `pointer` já vem de −1 a 1, e zero no toque e com movimento reduzido | 2A |
| `CntTrek.position` e `CntTrekView` | `cnt_trek.dart`: posição, mundo, câmera e faixa da linha | 2A |
| `LandingShowcase` | `landing_content.dart`. O palco já pede a miniatura do primeiro recurso e a envolve em `IgnorePointer` e `RepaintBoundary` | 2B |
| `LandingIndex(showcase:, busy:, onSignIn:)` | `landing/landing_index.dart`, vazio, já no fim da página | 2C |
| `LandingGoogleButton` e `LandingGraphite` | O botão do rodapé e as cores do tema escuro para o índice | 2C |
| `LandingPanel` | O recurso e a miniatura da parada abrem `showLandingFeature`. O recurso recebe o foco antes, para tê-lo de volta ao fechar | 3 |
| `LandingPage(onAction:)` | Recebe toda `LandingAction` (`presentation/analytics/landing_action.dart`): parada vista, salto, origem do acesso, "Conhecer o app" e painel aberto. Ninguém o usa ainda: é o único ponto a ligar na 3.5 | 3.5 |

## Riscos

- **Peso antes do acesso:** as miniaturas trazem componentes de várias áreas para a primeira tela. Medir o tempo até o primeiro quadro na Web antes e depois; se piorar mais de 300 ms, as miniaturas passam a ser montadas depois do primeiro quadro.
- **Rolagem presa no celular web:** a barra do navegador muda a altura da janela. O palco usa a altura do `MediaQuery`, e o percurso é recalculado sem mover a parada ativa.
- **Texto grande:** com escala de texto acima de 1,3 o painel pode não caber sobre a cena. Nesse caso o painel rola por dentro e a miniatura sai.

## Conferência dos textos das paradas (onda 3, 01/01/2027)

Cada frase das sete paradas foi comparada com a tabela da onda 2C, abaixo, e com o código.

| Parada | No plano | Agora | Motivo |
|---|---|---|---|
| Topo | "O alfinete fica no gráfico, com data e preço" | "O alfinete marca a data no gráfico" | O mesmo corte de Meus ativos. O gráfico marca a data; o preço da compra só aparece ao apontar o alfinete, e o preço médio é uma linha |

As outras ficaram. "O app tem um lugar em cada um": de Euforia a Novo topo, cada parada tem três áreas. "A renda chega, e dá para contar": Proventos soma o recebido por mês, sem prometer que virá. "O que você fez, não quanto ganhou": nenhum marco nasce de rentabilidade (`journey-and-milestones`). "O seu fica guardado depois de entrar": a carteira é da conta.

As miniaturas das paradas também foram comparadas com os cortes, e nenhuma os contraria. Proventos mostra o recebido, sem agenda. Meus ativos mostra os alfinetes nas datas e o custo como linha. Risco e metas mostra a queda já medida.

## Conferência dos textos das áreas (onda 2C, 01/01/2027)

Cada afirmação do objeto `FEATURES` do protótipo foi comparada com a spec da área e com o código. Os textos gravados estão em `CntLandingGuide`, no fim de `lib/core/copy/cnt_landing.dart`. O que não aparece na tabela foi mantido no sentido, às vezes com outra redação.

| Área | No protótipo | Agora | Motivo |
|---|---|---|---|
| Visão geral | "Leva às outras telas por até três caminhos" | Cortado | A Visão geral não tem `CntPathList` |
| Visão geral | "Distância do pico" | "Distância do topo" | É o nome usado na spec da área |
| Visão geral | Ordem dos blocos conforme a visão | Conforme a visão ou a que a pessoa montar | O modo Organizar já existe |
| Bússola | Achados "desde a última leitura" | O que os achados medem: concentração, desvio da meta, renda e risco | O achado compara a carteira com limiares, não com a última leitura. "Novo" só marca o que a conta ainda não viu |
| Bússola | "Quando a IA falha, a tela diz que falhou" | Cortado. Entrou que a IA explica o cálculo e não recomenda compra nem venda | Verdade, mas é detalhe de falha. O limite da IA diz mais a quem ainda não entrou |
| Bússola | Perguntas prontas, junto da IA | "Respondidas por cálculo" | A resposta é do app, e a IA só explica se a pessoa pedir |
| Bússola | "E se: o efeito de uma decisão antes de tomá-la" | Os mesmos aportes no CDI e no Ibovespa | A aba E se compara o passado. O antes e depois de uma compra é o painel do lançamento |
| Meus ativos | Compra alfinetada "com data e preço médio" | "Na data em que aconteceu" | O alfinete marca a data. O preço médio é uma linha do gráfico, não de cada compra |
| Meus ativos | "A partir de 1200 px" | "Em tela larga" | Medida técnica |
| Proventos | "Agenda do que já foi anunciado" | "Recebido e a receber, sem misturar os dois" | Não há agenda em Proventos. O anunciado fica em "A receber", e a agenda é a do Panorama |
| Proventos | "DY e rendimento sobre o custo, lado a lado" | Maiores pagadores por valor, DY ou Yield on Cost | São ordens do ranking, e o rótulo é o termo de mercado |
| Extrato | "Desdobramentos e bonificações sem mexer no custo" | "Desdobramento, grupamento e bonificação ajustam o preço médio" | A bonificação pode somar custo |
| Extrato | "Ajuste manual de eventos quando a fonte erra" | Cortado. Entrou a correção e a exclusão de movimentação | `corporateEventOverrides` é lido da API e entra no backup, mas nenhuma tela o edita |
| Risco e metas | "Rebalanceamento pelo aporte" | "Aporte simulado nos ativos abaixo do peso ideal, sem vender" | É simulação: nada é executado |
| Pendências | Dado "antigo" | "Estimado ou faltando" | São os casos que a tela lista |
| Pendências | "De onde veio cada dado" | Cortado. Entrou o histórico de rentabilidade, com os meses estimados marcados | A tela não mostra a origem de cada dado |
| Mercado | "Do gráfico direto para o Raio-X" | Cortado. Entraram as compras e o preço médio sobre as velas | O caminho só existe para ativo da carteira |
| Panorama de mercado | "Com dados públicos do Banco Central e do Tesouro" | Cortado | Há outras fontes, e a série do Tesouro ou do fluxo pode ser de referência |
| Explorar ativos | Busca de cripto | Ações, fundos imobiliários, fundos listados e ações dos Estados Unidos | São as classes de `ExploreScreener.classes` |
| Explorar ativos | "Alertas de preço" | Alertas de preço, de variação no dia e de provento anunciado | O formulário tem os três |
| Independência financeira | "Patrimônio alvo pelo gasto mensal" | Pela renda mensal desejada | É o parâmetro da tela |
| Independência financeira | "Quanto da meta a renda de hoje já cobre" | Cortado. Entrou o Magic Number | O percentual da tela é do patrimônio sobre o alvo, não da renda |
| Travessia | "O museu dos topos que você comprou e superou" | Compras perto da máxima, em travessia e superadas | A aba mostra também as que não foram superadas |
| Imposto de Renda | "O que a Receita vai perguntar, já separado" | "O que a declaração pede, separado por ano", com o aviso de cálculo auxiliar | Há classes fora do cálculo, e a spec exige o aviso |
| Imposto de Renda | "Vendas do mês, isenções e DARF" | Vendas em bolsa por mês, com a isenção e o imposto estimado | O valor é estimativa, e renda fixa e Tesouro ficam fora da apuração mensal |
| Imposto de Renda | Rendimentos "tributados" | "De tributação exclusiva" | É a seção que o relatório traz |
| Importação e exportação | "A leitura é feita por IA no servidor" | O arquivo é lido no aparelho. Em planilha desconhecida, a IA identifica as colunas sem receber os valores | A IA recebe só os cabeçalhos e a contagem de linhas |
| Importação e exportação | "Importa transações, não saldos" | Linhas novas, repetidas e em conflito separadas na revisão | O backup em JSON leva também produtos e metas |
| Importação e exportação | "Nenhuma chave de IA ou de mercado no aparelho" | Cortado | Detalhe interno, sem uso para quem lê |
| Privacidade e aparência | "Ninguém mais a lê" | "A carteira é privada, e só você a vê" | O servidor lê a carteira para calcular. É a frase do cartão de acesso |
| Privacidade e aparência | Temas "Grafite e Claro" | Tema escuro, claro e alto contraste | São os nomes em Minha conta |
| Widget no Android | "A linha do patrimônio" | A variação do dia e a linha dos últimos 30 dias | É o que o widget 4 × 2 desenha |
| Widget no Android | "Toque para abrir na Visão geral" | "Toque na variação para abrir a Visão geral" | O toque na faixa troca o cartão |

**Widget:** o 4 × 2 está no código, e a conferência em aparelho com a API publicada (tarefa 2.9 de `widget-android`) segue aberta. Os outros tamanhos não existem e não são citados.

**Painel de detalhe:** `showLandingFeature`, em `landing/landing_feature_panel.dart`, é o único caminho para abri-lo, com a origem `stop` ou `index`. O catálogo de eventos e o parâmetro `surface` das camadas ainda não existem: a origem é recebida e não é enviada. A ligação é da tarefa 3.5.
