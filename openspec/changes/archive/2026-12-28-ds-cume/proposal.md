# Cume: repaginação do design system

## Why

A proposta `ux-experiencia-clara` resolveu a leitura e deixou paleta, tipografia e forma dos componentes fora do escopo. A [auditoria](auditoria.md) de 27/12/2026 sobre `lib/core/theme`, `lib/core/widgets`, o Widgetbook e as capturas de tela mostra uma base disciplinada e sem assinatura.

- **O produto não tem um traço próprio.** Grafite, violeta e IBM Plex Sans em tudo descrevem dezenas de painéis. A história do nome (a linha e o alfinete de `CntPinChart`) já existe, mas só aparece na tela de entrada.
- **Os tokens param na cor.** Não há escala de espaçamento, de movimento nem de profundidade. O código usa 13 durações, 23 valores de espaço e 139 tamanhos de fonte escritos à mão.
- **A cor dos dados confunde.** Quatro das oito classes de ativo ficam no arco entre violeta e azul. ETFs não têm cor e herdam o violeta da marca.
- **O tema claro é plano demais.** Fundo, superfície e card publicam `#FFFFFF`. A separação depende só da borda.
- **Os gráficos estão corretos e genéricos.** Grade tracejada, barras com gradiente, tooltip sem destaque. O gráfico do Mercado usa verde, vermelho e fundo próprios, fora dos tokens.
- **Não há teste visual.** Uma mudança de tema hoje só é conferida a olho.
- **Faltam componentes, e as telas os refazem.** Um segundo levantamento, tela por tela, achou cerca de 40 padrões feitos à mão: barra de progresso em oito lugares, sanfona em oito, linha de rótulo e valor em nove, três cartões de índice diferentes só no Mercado. Não existe widget de botão nem de campo de texto: são 191 e 45 chamadas diretas ao Material.
- **O gráfico do Mercado contradiz o app.** A página tem 30 cores escritas, e a legenda de indicadores mostra cores diferentes das linhas desenhadas.
- **A paleta de classes falha em daltonismo.** Cinco pares no escuro e quatro no claro ficam abaixo do limite de distinção.

## What Changes

O responsável decidiu em 27/12/2026: repaginação, fonte de display nova (Bricolage Grotesque), tema claro com fundo tingido e profundidade só nas camadas flutuantes.

A proposta tem dez documentos e uma prova em Flutter. [assinatura.md](assinatura.md) define o que torna o produto único, [lentes.md](lentes.md) atende o analítico e o fundamentalista com o mesmo dado, e [viabilidade-flutter.md](viabilidade-flutter.md) diz com que API cada peça se constrói, com o que já foi provado em [prova/](prova/README.md). [design.md](design.md) registra as decisões. [tokens.md](tokens.md), [componentes.md](componentes.md), [graficos.md](graficos.md), [telas.md](telas.md) e [padroes.md](padroes.md) trazem a especificação que o executor segue. [tasks.md](tasks.md) divide o trabalho em 27 PRs.

- **A linha e o alfinete.** A gramática de `CntPinChart`, já no ar na tela de entrada, vira a linguagem dos dados: compras marcadas por alfinetes, nível do topo tracejado, distância do topo e ponto de chegada. Nenhum grafismo de curvas de nível.
- **Distância do topo e compras no gráfico.** O patrimônio e cada posição mostram o nível do topo e a distância até ele. As compras aparecem como alfinetes sobre o preço, em rosa quando foram perto da máxima.
- **Duas lentes e a bancada.** Preferência Preço ou Negócio reordena o Raio-X, a Visão geral e as colunas de Meus ativos, sem esconder nada. Modo de tabela densa com teclado. Doze gráficos e blocos novos, todos sobre dado que a API já entrega.
- **Origem à vista e resposta em frase.** Todo indicador de fundamento mostra fonte e defasagem. Todo gráfico abre com uma frase que responde à pergunta do título.
- **BREAKING: paleta refeita em OKLCH**, com neutros de leve fundo violeta, três níveis de texto, quatro forças de borda e barra lateral mais escura que o conteúdo.
- **BREAKING: tipografia em duas vozes.** Uma fonte de display para títulos e para o valor principal de cada tela. IBM Plex Sans tabular continua em corpo, tabelas e números.
- **Tokens novos**: espaço, raio, traço, movimento e profundidade, publicados em `design-tokens.json` 4.0.0.
- **67 componentes especificados em oito famílias**: 30 refinados e 37 novos. Entre os novos: botão e campo como widgets, com tamanhos e estado de espera, campo numérico, lista de sugestões, intervalo de datas, deslizante com rótulo, valor monetário, variação, número que rola, selo, contador, barra de progresso, legenda, cartão de cotação, sanfona, vazio genérico, aviso com ação e diálogo.
- **Um só desenho de foco** e cinco estados obrigatórios por região com dado: carregando, vazio, falha, dado antigo e valores ocultos.
- **17 telas recompostas** com esses componentes, cada uma com a lista do que sai do código.
- **Gráficos redesenhados**: tema próprio, rótulo no fim da linha, marca do Topo, tooltip em camada, entrada animada uma vez e esqueleto com forma de gráfico.
- **Dez gráficos novos**: minigráfico único, barra de alocação, desvio da meta, matriz de correlação, grade de intensidade, medidor, barra de faixa, cascata, faixa de meses e mapa de posições.
- **TradingView no tema**: cores, grade e fonte passam a vir do Flutter. Ligar um indicador deixa de recriar o gráfico. A legenda passa a mostrar as cores desenhadas.
- **Rede de proteção**: testes de imagem com `alchemist` e cinco verificadores (paleta, valores escritos à mão, widgets do Material em `features`, publicação dos tokens e cobertura do catálogo).
- **Remoção de código sem uso**: oito itens sem referência, depois de confirmados.

Fora do escopo: cálculos, contratos da API, Firestore, rotas, ordem do menu, textos do catálogo `CntTerm`, desenho do logotipo e do favicon.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- `shell-and-design-system`: identidade, tokens, tipografia, superfícies, profundidade, movimento, gráficos e teste visual.
- `app-branding-and-splash`: a tela de entrada adota a fonte de display e mantém a ilustração do alfinete.
- `live-market-and-news-focus`: o gráfico do Mercado recebe o tema pelo contrato da ponte.
- `portfolio-overview`: distância do topo e ordem dos blocos pela lente.
- `assets-and-custom-curves`: compras marcadas, Raio-X em duas lentes, origem dos fundamentos e número mágico.

## Impact

- **Código:** `lib/core/theme`, `lib/core/widgets`, `lib/widgetbook`, `assets/fonts`, `assets/charts/tv_chart.html` e, na adoção, `lib/features/**/presentation`.
- **Contratos:** `openspec/contracts/design-tokens.json` vai a 4.0.0. As chaves atuais permanecem e ganham valores novos.
- **Regras:** `AGENTS.md` (seções 2 e 4.5), `.agents/rules/03`, `06`, `07` e `08`, `openspec/antigravity/VISUAL_BLUEPRINT.md` e `openspec/flutter-overrides.md`.
- **Dependências:** `alchemist` em desenvolvimento. Nenhuma de produção.
- **Testes:** `test/core/theme/*` muda com os valores. Buscas por cor e tamanho exatos precisam acompanhar.
- **Peso:** uma fonte variável recortada para latim, de 239 KB. O alvo era 120 KB; o eixo de largura foi mantido.
- **Tamanho:** 23 PRs previstos em dez ondas. As ondas 3 (componentes) e 8 (adoção por tela) concentram o trabalho.
- **Documentação:** ao arquivar, as especificações passam a morar em `docs/design-system/`.

## Relação com propostas abertas

| Proposta | Relação |
|---|---|
| `ux-experiencia-clara` | As ondas 5 e 6 dela tocam Mercado, Explorar, independência e IR. As ondas 0 a 7 daqui ficam em `core`, no Widgetbook e na ponte do TradingView e podem andar em paralelo. A adoção por tela (onda 8) começa depois que aquela for integrada. A tarefa 0.2 dela (corrigir menções a papel quente) é absorvida pela tarefa 1.15 daqui. O delta de `shell-and-design-system` troca o requisito "Temas grafite sóbrio e claro neutro", que na especificação vigente ainda se chama "Temas grafite sóbrio e papel quente". O delta daqui retira esse e acrescenta o novo, e `ux-experiencia-clara` faz a mesma troca: a mudança que for arquivada depois precisa retirar essa parte do próprio delta. O requisito "Chrome grafite no tema claro" só muda depois da decisão da tarefa 0.8. |
| `ux-phase-5-accessibility-quality` | O roteiro de teclado, leitor de tela e aparelho físico é repetido no aceite da onda 9. |
| `improve-portfolio-ux` | Sem sobreposição. Os estados DS03 e DS05 ganham a aparência nova sem mudar de comportamento. |
