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

Janela baixa (menos de 760 px de altura): o título desce um papel (D5) e a miniatura limita a altura ao espaço do painel, com o conteúdo cortado por baixo com esmaecimento.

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

`CntTrekScene` (`lib/core/widgets/cnt_trek_scene.dart`) é um `CustomPainter` com `repaint` no progresso, dentro de `RepaintBoundary`. Usa a série e `place` de `CntPinStory` e as marcas de `cnt_pin_marks.dart` e `paintHatchLines`, sem redesenhar o que `CntPinChart` já desenha. Cores só do tema (`context.cnt.graphite` e os papéis `pin`, `primary`, `positive`, `warning`, `topLevel`).

Em ordem de pintura:

1. **O que falta andar:** a linha à frente do caminhante, pontilhada, em `chromeText` a 16%.
2. **Nível do topo:** depois do Topo, tracejado em `topLevel` do alfinete até o fim do mundo, com o rótulo "TOPO". O rótulo acompanha a borda esquerda da janela quando o alfinete sai de vista.
3. **Vale:** hachura na cor do alfinete, do topo até o caminhante, parando onde a linha volta a cruzar o topo (`CntPinStory.recross`).
4. **A linha andada:** `primary`, 3 px, com a área sob ela em degradê até transparente. O patrimônio é o rastro do caminhante.
5. **Proventos:** pontos em `positive` 16 px acima da linha, a cada `0,026` de `0,60` a `0,86`, conforme o caminhante passa.
6. **Acampamento:** barraca a traço em `0,748` e fogueira em `0,718`, com a chama em `warning`. A 35% de opacidade até o caminhante chegar a `0,67`.
7. **Marcos:** um losango de 8 px sob a linha em cada parada, exceto o Topo. Vazado antes, cheio em `primary` depois.
8. **Alfinete:** fincado no topo quando o caminhante chega, com halo e a etiqueta "Você comprou aqui".
9. **Ponto de chegada:** o ponto e o anel do logotipo, 34 px à frente do caminhante, a partir de `0,975`.
10. **Caminhante.**

Descartado: montanhas ao fundo, brilho, paralaxe e céu. A regra de `entrada-paisagem` continua: nada fora dos tokens, nenhum banho violeta.

## D3 · O caminhante

`CntHiker` (`lib/core/widgets/cnt_hiker.dart`): função de pintura que recebe o pé, a altura, a inclinação do terreno e a pose. História no catálogo com as seis poses e imagem de referência.

- **Desenho:** a traço, em `chromeText`, pontas redondas, espessura de 5,5% da altura. Cabeça cheia, tronco, duas pernas, dois braços e mochila em `primaryButtonBg`. Sem rosto, sem cabelo, sem roupa. Altura: 58 px (celular 44 px).
- **Passo pela distância, não pelo relógio:** a fase do passo é `x no mundo / 11`. Parado na rolagem, parado na tela. É isso que mantém a regra de não ter animação em laço.
- **Inclinação:** o corpo gira `−0,3 ×` o ângulo do terreno, limitado a ±0,22 rad.
- **Poses:**

| Pose | Quando | Desenho |
|---|---|---|
| Com o cajado | Antes do Topo | O braço da frente segura o alfinete, mais alto que a cabeça, com a bola em `pin` |
| Sem o cajado | Depois de fincar | Os dois braços balançam com o passo |
| Sentado | A menos de `0,012` do vale e do acampamento | Quadril baixa, pernas para a frente |
| Cabisbaixo | Só no vale | Sentado, com ombro e cabeça para a frente |
| Olhando para trás | A partir de `0,98` | A figura espelhada: olha o topo antigo |

O alfinete some da mão no mesmo quadro em que aparece fincado. A Chegada não tem braços para cima nem efeito: a Travessia não comemora.

## D4 · Movimento, teclado e leitura

- **Nada anima sem a pessoa rolar.** Não há revelação na abertura nem laço. Os painéis não têm transição própria: a opacidade é função do progresso.
- **Faixa de paradas e "Entrar":** tocar numa parada leva a rolagem até ela com `CntMotion.deliberate`. Com movimento reduzido, salta.
- **Movimento reduzido:** o caminhante usa a pose parada (fase 0) em qualquer posição, e os painéis trocam sem deslocamento vertical. A cena continua seguindo a rolagem, porque é a pessoa que a move.
- **Teclado:** `PageDown`, `Espaço` e `↓` avançam uma parada; `PageUp` e `↑` voltam; `Home` e `End` vão às pontas. A ordem do foco é: "Entrar", o painel ativo, a faixa de paradas, o índice. Um atalho "Pular para o acesso", visível só com foco, é o primeiro item.
- **Leitor de tela:** a cena é uma ilustração com uma descrição só. Cada painel é um contêiner com o título como cabeçalho; só o ativo entra na árvore de semântica. A faixa anuncia "Parada 3 de 7, Topo".
- **Desempenho:** a miniatura só é montada para a parada ativa (opacidade acima de zero), dentro de `RepaintBoundary`. A cena pinta só os pontos da série que estão na janela.

## D5 · Texto

Fica em `lib/core/copy/cnt_landing.dart`. Os nomes dos recursos não são escritos ali: vêm de `AppDestination.label`, e um teste garante que toda área do índice com destino usa o rótulo da navegação.

| Parada | Sobrelinha | Título | Texto | Recursos |
|---|---|---|---|---|
| Partida | Investir é uma travessia | Todo mundo já comprou no topo. | Resposta, em `lead`: "O que importa é o que você faz depois." Apoio: "São cinco momentos, e o app tem um lugar em cada um. O caminhante é você." Dica: "Role para atravessar" | – |
| Euforia | 1 · Euforia | Todo mundo está comprando. | Você sobe junto. Antes do próximo passo, dá para olhar o terreno. | Mercado, Panorama de mercado, Explorar ativos |
| Topo | 2 · Topo | Você comprou aqui. | Acontece. O alfinete fica no gráfico, com data e preço, e a carteira passa a ter memória. | Meus ativos, Extrato, Importação e exportação |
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
- **Selo:** toda miniatura leva o selo "Carteira de exemplo" (`CntBadge`) no canto.
- **Toque:** no palco, `IgnorePointer`; tocar na miniatura abre o painel do recurso. No painel, o ponteiro passa (os gráficos respondem), e as ações que navegariam recebem `null`.
- **Tema:** as miniaturas seguem o tema ativo, como o cartão de acesso.

## D7 · Índice e painel de detalhe

- **Índice:** título "Tudo que o app faz" em `posterSm`; apoio "As mesmas áreas que você encontra no menu depois de entrar. Toque em qualquer uma para ver o que ela resolve." Grupos na ordem de `AppNavGroup`, mais "Em todo o app": Carteira (Visão geral, Bússola, Meus ativos, Proventos, Extrato, Risco e metas, Pendências), Mercado e notícias (Mercado, Panorama de mercado, Explorar ativos), Planejamento (Independência financeira, Travessia, Imposto de Renda), Em todo o app (Importação e exportação, Privacidade e aparência, Widget no Android). Cada item: nome e o `subtitle` do destino.
- **Rodapé:** "Acesso por convite. Sua carteira é privada, e só você a vê." e o botão "Entrar com Google".
- **Painel:** `showCntRightDrawer` (folha no celular), com o grupo, o nome, o subtítulo, o parágrafo, três itens e a miniatura grande. Recebe `surface: landing_feature`.

## D8 · Acesso

- **"Entrar" do cabeçalho:** botão contornado com a marca do Google e o texto "Entrar". Dispara `AuthSignInWithGoogleRequested` direto. Ocupado, mostra o carregamento no lugar da marca.
- **Por que sai do primeiro viewport o cartão:** a regra existia para ninguém procurar o botão. O "Entrar" do cabeçalho cumpre isso em todas as posições da rolagem, e a história fica com a tela.
- **Onde a página abre:** na Chegada quando `!kIsWeb` e a largura é menor que 768 px, ou quando o aparelho já teve sessão (`shared_preferences`, chave `landing.returning`, gravada no primeiro acesso concluído). Nos outros casos, na Partida. Na Chegada, o cartão mostra "Conhecer o app", que leva à Partida.
- **Acesso restrito, boas-vindas e conferência de sessão:** sem mudança.

## D9 · O que cai de `auth_login_gate.dart`

`_SignInGateScreen`, `_GateLayout`, `_features`, `_PhoneStack`, `_FillOrScroll`, `_Pitch`, `_MomentStrip` e `_FeaturePill` saem. `_Signature`, `_AccessPanel` (vira o cartão da Chegada) e `_ForbiddenGateScreen` ficam; os dois primeiros mudam para `landing/`. `CntPinChart` continua em uso na tela de acesso restrito e nas boas-vindas, sem mudança.

## Riscos

- **Peso antes do acesso:** as miniaturas trazem componentes de várias áreas para a primeira tela. Medir o tempo até o primeiro quadro na Web antes e depois; se piorar mais de 300 ms, as miniaturas passam a ser montadas depois do primeiro quadro.
- **Rolagem presa no celular web:** a barra do navegador muda a altura da janela. O palco usa a altura do `MediaQuery`, e o percurso é recalculado sem mover a parada ativa.
- **Texto grande:** com escala de texto acima de 1,3 o painel pode não caber sobre a cena. Nesse caso o painel rola por dentro e a miniatura sai.
