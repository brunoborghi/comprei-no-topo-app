# Tarefas: Entrada em travessia

Ler antes: `proposal.md`, `design.md`, os deltas em `specs/` e abrir `prototipo/index.html` no navegador.

**Aceite comum a toda onda:** `flutter analyze` com 0 problemas; `flutter test` 100% verde fora das imagens de referência; `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs` e `node tool/design/catalog_check.cjs` sem aumento de inventário; nenhuma chamada a `/api/*` nem ao Firestore antes do acesso.

**Ondas:** a 1 e a 3 rodam sozinhas. As 2A, 2B e 2C rodam em paralelo depois da 1 e não têm arquivo de `lib/` em comum. Arquivos compartilhados têm dono:

| Arquivo | Dono |
|---|---|
| `lib/features/auth/presentation/widgets/auth_login_gate.dart`, `lib/app/app.dart` | Onda 1 |
| `lib/features/auth/presentation/models/landing_content.dart` (contrato) | Onda 1; as outras só leem |
| `lib/core/copy/cnt_landing.dart` | Onda 1 cria com os textos das paradas; a 2C acrescenta os do painel, em bloco próprio no fim do arquivo |
| `lib/core/widgets/cnt_trek*.dart`, `cnt_hiker.dart`, `cnt_pin_story.dart` | Onda 1 cria `cnt_trek.dart` e altera `cnt_pin_story.dart`; a 2A é dona dos pintores |
| `landing/landing_scene.dart` | Onda 1 cria com a cena provisória; a 2A troca o pintor |
| `landing/landing_index.dart` | Onda 1 cria vazio, já ligado à página; a 2C preenche |
| Os outros arquivos de `landing/` (página, painel, faixa, cabeçalho, cartão, botão, medidas) | Onda 1; depois, onda 3. As ondas 2 só leem |
| `lib/shared/showcase/`, `lib/app/landing.dart`, `lib/widgetbook/` | Onda 2B |
| `lib/core/theme/` (`CntAurora`), `openspec/contracts/design-tokens.json` | Onda 1: contrato gerado não muda no trecho paralelo |
| `openspec/contracts/analytics-events.json`, `tool/analytics/coverage.json` | Onda 1 (entradas) e onda 3 (ligação) |

## Onda 0 · Pré-requisito

- [x] 0.1 Aplicar os deltas de `entrada-paisagem` em `openspec/specs/` e arquivá-la (tarefa 9 de lá). Registrar em `tasks.md` de lá que a tarefa 8 foi substituída por esta mudança.

## Onda 1 · Esqueleto (sozinha)

A página rola, o caminhante ainda é um ponto, os painéis só têm texto, e o acesso funciona.

- [x] 1.1 `CntPinStory.stops` e `CntTrek` (`design.md`, D1): posição pelo progresso, mundo, câmera, parada ativa e opacidade do painel. Testes de unidade: as sete paradas; a pausa de 18% em cada ponta do trecho; a câmera nunca sai do mundo; a parada ativa em `t` = 0; 2,49; 2,5; 6.
- [x] 1.2 `landing_content.dart`: `LandingStop`, `LandingFeature` (16 valores, com o `AppDestination` quando há) e o contrato `LandingShowcase`. `cnt_landing.dart` com os textos de D5.
- [x] 1.3 `landing/landing_page.dart`: rolagem, palco preso e índice vazio (D1). Teste de widget: o palco fica preso durante o percurso e sai com ele; o progresso vai de 0 a 6; a página não é reconstruída ao rolar (contador de `build`).
- [x] 1.4 `landing/landing_panel.dart`, `landing_strip.dart` e `landing_header.dart`: painéis com sobrelinha, título, texto e recursos; faixa de paradas; cabeçalho com "Entrar".
- [x] 1.5 `landing/landing_access_card.dart` a partir de `_AccessPanel`. Regra de abertura na Chegada e "Conhecer o app" (D8), com a chave `landing.returning`.
- [x] 1.6 `auth_login_gate.dart`: trocar `_SignInGateScreen` por `LandingPage`; remover o que D9 lista; `AuthLoginGate(showcase:)`. `lib/app/app.dart` passa uma vitrine vazia.
- [x] 1.7 Cena provisória: a linha inteira e um ponto na posição do caminhante, para a onda poder ser conferida.
- [x] 1.7a `CntAurora` em `lib/core/theme` com os valores de D2.1; regenerar `design-tokens.json` e conferir `widget_tokens.cjs` e `palette_check_test.dart`.
- [x] 1.8 Medição: entradas dos eventos da proposta no catálogo e em `coverage.json`, como `planned`, se os arquivos existirem. **Os arquivos não existem em 01/01/2027** (a onda 1 de `medicao-de-produto` não foi entregue): nada foi criado. As entradas da proposta ficam para quando o catálogo for criado, e a ligação, para a 3.5. `LandingStop.id` e `LandingFeature.id` já trazem os valores de `stop` e `feature`.
- [x] 1.9 Reescrever `test/features/auth/presentation/widgets/auth_login_gate_and_avatar_test.dart` no que toca a entrada: "Entrar" visível em todas as paradas; cartão na Chegada; erro de acesso leva à Chegada; acesso restrito e boas-vindas inalterados.

**Aceite:** em 1440 × 900, 1024 × 768 e 390 × 844, rolar do começo ao fim troca os sete painéis e leva o ponto pela linha; "Entrar" inicia o acesso de qualquer parada.

## Onda 2A · Cena e caminhante (paralela)

- [x] 2A.1 `CntTrekScene` com as onze camadas de D2, na ordem.
- [x] 2A.1a Fundo Aurora (D2.1): céu, estrelas, clarão da euforia, sol, três cadeias, paralaxe da rolagem e do ponteiro, véus de leitura. Testes: o mesmo progresso e o mesmo ponteiro pintam a mesma imagem; a cadeia da frente anda mais que a do fundo; contraste AA do título e do texto nas sete paradas.
- [x] 2A.2 `CntHiker` com as poses de D3, inclusive a feliz, e as faíscas da chegada. Teste: a mesma posição desenha a mesma pose (nenhuma dependência de tempo).
- [x] 2A.3 Histórias no catálogo: "CntHiker" (as seis poses) e "CntTrekScene" (as sete paradas e três posições de meio de trecho).
- [x] 2A.4 Imagens de referência em `test/golden/marca/cnt_trek_scene` e `cnt_hiker`, nos dois temas, geradas no CI Linux. Geradas pelo CI no PR 221, revisadas e versionadas.
- [x] 2A.5 `docs/design-system/componentes.md`: os dois componentes.

**Aceite:** comparar com o protótipo (direção Aurora) nas sete paradas; nenhuma cor fora do tema; o pintor não repinta com a rolagem parada.

## Onda 2B · Miniaturas e carteira de exemplo (paralela)

- [x] 2B.1 Criar `lib/shared/showcase/` com a carteira de exemplo e os Blocs de mentira, movidos de `lib/widgetbook/`. Trocar os ativos pelos códigos inventados de D6. O catálogo importa de lá.
- [x] 2B.2 `lib/app/landing.dart`: `AppLandingShowcase`, com a miniatura de cada recurso nos dois tamanhos, conforme D6. Ligar em `lib/app/app.dart` é da onda 3 (o arquivo é da onda 1): até lá, testar pela história do catálogo.
- [x] 2B.3 Selo "Carteira de exemplo" em toda miniatura.
- [x] 2B.4 Teste: montar cada miniatura com um `Dio` e um Firestore que falham ao primeiro uso, e nenhum falha. Teste: nenhuma miniatura mostra código de ativo real (lista dos códigos de `catalog_fixtures.dart` de antes da troca).
- [x] 2B.5 Imagens de referência do catálogo que mudarem por causa dos códigos novos: regenerar no CI Linux. Mudaram duas, geradas pelo CI no PR 221 e revisadas: `cnt_arranged_journey_claro.png` e `cnt_arranged_journey_escuro.png`, em `test/golden/superficie/cnt_arranged_journey/`.

**Aceite:** as cinco miniaturas de parada e a de cada área com bloco pronto aparecem na história do catálogo, nos dois temas, em 440 px e em 720 px de largura.

## Onda 2C · Índice e painel de detalhe (paralela)

- [x] 2C.1 Conferir os textos das 16 áreas (objeto `FEATURES` do protótipo) com a spec de cada área e gravar em `cnt_landing.dart`. Registrar em `design.md`, numa tabela no fim, cada afirmação cortada e o motivo.
- [x] 2C.2 `landing/landing_index.dart`: grupos, itens e rodapé (D7).
- [x] 2C.3 `landing/landing_feature_panel.dart` com `showCntRightDrawer` e `surface: landing_feature`. A miniatura vem do contrato; sem miniatura, só o texto. O parâmetro `surface` ainda não existe (`medicao-de-produto`): a ligação fica na 3.5.
- [x] 2C.4 Testes: todo item do índice com destino usa `AppDestination.label` e `subtitle`; abrir e fechar pelo teclado devolve o foco ao item; nenhum texto contém "garantido", "lucro certo" nem percentual.

**Aceite:** os 16 itens abrem o painel no desktop e a folha no celular.

## Onda 3 · Fechamento (sozinha)

- [x] 3.1 Ligar `AppLandingShowcase` em `lib/app/app.dart`. Tocar na miniatura e no recurso da parada abre o painel. Faltava um `Navigator` acima do roteador: `LandingRoute` (D7). Teste no portão montado como no app, com o "voltar" do Android.
- [x] 3.2 Teclado e leitor de tela (D4): atalhos, ordem do foco, "Pular para o acesso", semântica só do painel ativo. Teste de semântica nas sete paradas. Testes em `landing_controls_test.dart`.
- [x] 3.3 Movimento reduzido (D4). Teste: com a preferência, o passo não muda, o painel não se desloca, o ponteiro não move o fundo e a faixa e as teclas saltam. As poses do vale, do acampamento e da Chegada ficam, como a 2A fez.
- [x] 3.4 Janela baixa, escala de texto 1,3 e 2,0, tablet em pé e deitado (D1 e Riscos). Testes de 1440 × 900 a 844 × 390: nada estoura, a miniatura cabe inteira no palco, sai acima de 1,3, e o painel rola por dentro até o recurso em foco.
- [x] 3.5 Medição: tradutor em `lib/features/auth/presentation/analytics/` e teste com `RecordingAnalytics`; tirar o `planned`. Se a onda 1 de `medicao-de-produto` não estiver entregue, deixar a tarefa aberta e anotar aqui. **Aberta:** `analytics-events.json` e `tool/analytics/` ainda não existem na `main`, e nada foi criado. Os cinco pontos já chegam a um lugar só, `LandingPage(onAction:)`, como `LandingAction` (`landing_action.dart`), com teste. Falta traduzir cada um, ligar no portão e dar `surface` ao painel. **Em 02/01/2027** o catálogo chegou com a onda 1 de `medicao-de-produto`, e os eventos desta proposta estão nele como `planned`: `landing_stop_view`, `landing_stop_jump`, `landing_sign_in_start`, `landing_tour_start` e a camada `landing_feature`, com `feature` e `source` em `surface_open`. `landing_catalog_test.dart` prende paradas, áreas e origens às listas do catálogo. **Feita em 02/01/2027:** `landing_measures.dart` traduz cada `LandingAction`, `AuthLoginGate(onLandingAction:)` leva as ações ao app, que envia, e `landing_measures_test.dart` cobre os cinco pontos com `RecordingAnalytics`. Os quatro eventos `landing_*` estão `active`. O painel envia `surface_open` pelo tradutor; o evento continua `planned` até a onda 2 de `medicao-de-produto` ligar as outras camadas.
- [x] 3.6 História "Entrada" do catálogo com as sete paradas, o celular na Chegada e o acesso ocupado e com erro.
- [x] 3.7 `web/index.html`: `meta description` e imagem de compartilhamento (a cena na Partida, 1200 × 630). A imagem é `web/share.png`, desenhada e conferida por `test/golden/share_image_test.dart` na fila "Reference Images", que agora também a publica no artefato. Gerada no PR 221.
- [ ] 3.8 Desempenho: tempo até o primeiro quadro na Web antes e depois; rolagem a 60 quadros por segundo em perfil no Chrome e em um Android intermediário, com o fundo Aurora; se cair, aplicar a imagem guardada de D4. Anotar os números aqui. **Aberta só pelo Android intermediário, que não foi medido.** Na Web, em 01/01/2027, num PC com RTX 4080 SUPER, 1440 × 900, servidor local, sem cache de arquivos:

  | Medida | Antes (`main`, `f82a4dd9`) | Depois |
  |---|---|---|
  | Primeiro quadro, build de release, mediana de 6 | 1.300 ms | 1.254 ms |
  | Tela pronta (`cnt-app-ready`), mediana de 6 | 1.155 ms | 924 ms |
  | `main.dart.js`, sem compressão | 8,91 MB | 9,04 MB (+1,4%) |

  A variação entre execuções é maior que a diferença: a conclusão é que não piorou, bem abaixo do limite de 300 ms, e não que melhorou. Uma rodada anterior, com mais ruído, deu o mesmo sinal.

  Rolagem em perfil no Chrome, da Partida à Chegada em cerca de 4 s: mediana de 16,7 ms por quadro. Na primeira passada, 19 de 254 quadros passaram de 20 ms, com máximo de 100 ms (em outra rodada, 24 de 248 e 117 ms). Na volta e na segunda ida, 5 e 7 quadros passaram, com máximo de 33,5 ms. O fundo é o mesmo nas três passadas, então ele sustenta os 60 quadros e a imagem guardada não foi aplicada. Os engasgos são só da primeira vez; a causa provável é a montagem das miniaturas, e isso não foi isolado.
- [x] 3.9 `docs/design-system/padroes.md`, seção 5: a entrada como o lugar em que o movimento é guiado pela rolagem.
- [ ] 3.10 Conferir em aparelho: celular baixo, tablet, Web em 1366 × 650, e o app instalado abrindo na Chegada. **Aberta:** é do dono do projeto.
- [ ] 3.11 Depois de publicado: aplicar os deltas em `openspec/specs/` e arquivar.
