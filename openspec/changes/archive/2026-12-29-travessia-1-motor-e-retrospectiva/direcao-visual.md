# Direção visual da Travessia

Vale para as cinco mudanças `travessia-*`. Foi aprovada pelo responsável em 28/12/2026 a partir de um protótipo navegável com dados fictícios. Onde este documento e o `design.md` de uma mudança divergirem sobre aparência, vale este; sobre regra de negócio, vale o `design.md`.

## 1. Referência

- Código do protótipo: pasta `prototipo/` desta mudança (`Main.dc.html`, `Compartilhar.dc.html`, `Lembranca.dc.html`). É HTML de um editor de design, **não** é código do app e não roda no repositório. Use como referência de composição, proporção, geometria dos grafismos e textos. A geometria (curvas, escada, anéis) está calculada no `renderVals()` de `Main.dc.html`.
- O protótipo vivo é um artefato privado do responsável. Peça as capturas a ele se precisar ver rodando.
- O protótipo aproxima o design system. No app, cor, tipografia, raio, espaço, sombra e duração vêm de `lib/core/theme`. Nenhum valor do HTML é copiado como literal.

## 2. Princípios

1. **A linha e o alfinete são o assunto.** Cada aba tem um grafismo próprio derivado da marca (linha, alfinete, nível tracejado, ponto de chegada). Cartão com um número e lista simples são o último recurso, não o padrão.
2. **Um número por vez, em tamanho de cartaz.** O dado principal de cada bloco usa a voz de display em tamanho grande; o resto é legenda em `IBM Plex Sans`.
3. **Sóbrio.** Sem gradiente (ele é do logotipo), sem confete, sem brilho, sem ilustração. A sofisticação vem de proporção, tipografia e do desenho dos grafismos.
4. **Movimento só de entrada.** Nada comemora e nada fica em laço, com uma exceção: o ponto de hoje pulsa devagar.
5. **Tudo continua legível sem o grafismo.** Cada visualização tem rótulo de acessibilidade com a leitura completa, e cada dado dela existe em texto na tela ou no rótulo.

## 3. Componentes novos

Substitui a regra anterior de "nenhum componente novo em `lib/core/widgets`". Cada componente abaixo entra em `lib/core/widgets/` (os de gráfico em `lib/core/widgets/charts/`), recebe só dados prontos (zero cálculo de negócio), ganha história no Widgetbook e imagens de referência, e passa em `node tool/design/catalog_check.cjs`.

| Componente | Mudança | O que desenha |
|---|---|---|
| `CntJourneyPin` | 1 | Alfinete: cabeça circular, haste e ponto de apoio. O glifo da cabeça muda por grupo: triângulo (topos), círculo (marcos), losango (hábitos). Com mais de um marco, a cabeça mostra a contagem. Selecionado: cabeça maior e anel. |
| `CntJourneyTimeline` | 1 | Linha do tempo agrupada por ano: o ano em display grande à esquerda; à direita, cada marco com o glifo do grupo, título em display, complemento e a data. Lista preguiçosa. |
| `CntStoryStage` | 1 | Palco da retrospectiva: barra de progresso segmentada, rótulo, valor em tamanho de cartaz, frase, um grafismo opcional e os botões de voltar e avançar. O ano aparece como marca d'água atrás. |
| `CntMonthDots` | 1 | Doze pontos, um por mês, cheios ou vazios, com a inicial do mês. |
| `CntMiniBars` | 1 | Doze barras mensais, com a maior destacada. |
| `CntCrossingFrame` | 2 | Peça do museu: curva do preço desde a compra, nível tracejado no preço pago, alfinete no dia da compra, ponto no último preço. A área entre a curva e o nível é preenchida: abaixo do nível, o vale; acima, o ganho. |
| `CntIncomeStairs` | 3 | Escada da renda: um patamar por degrau, o trecho coberto em linha cheia com a área preenchida, o restante tracejado, e o ponto "Você está aqui" na subida para o próximo degrau. |
| `CntProgressRing` | 3 | Anel de progresso com o percentual no centro. |
| `CntYearRings` | 4 | Anéis de aporte: um anel por ano, no máximo os 4 mais recentes, o mais antigo no centro, doze segmentos por anel, três estados (aporte, folga, sem aporte), iniciais dos meses por fora e a sequência atual no centro. |
| `CntStepRail` | 4 | Trilho de passos numerados ligados por uma linha (o roteiro do fechamento). |

`CntSummitChart` é estendido na mudança 2 (seção 5). Se um componente equivalente já existir em `lib/core/widgets`, estenda-o em vez de criar outro, e registre em Desvios.

## 4. Tipografia, cor e forma

- **Display**: título da página, valor principal de cada bloco, anos, títulos dos marcos e a nota do topo usam `Bricolage Grotesque` por `context.cntText`. Se faltar tamanho na escala para o cartaz (título da página, valor do palco, sequência da constância), acrescente o estilo em `CntTextStyles` e republique o contrato (`flutter test tool/design/publish_tokens.dart`). Nunca escreva o tamanho na tela.
- **Legendas**: rótulos curtos acima dos números, em `IBM Plex Sans`, com o estilo de legenda que já existe. Números sempre tabulares.
- **Cor por grupo**, só com papéis já publicados: topos no acento, marcos na cor de texto, hábitos na cor positiva. A cor nunca é o único sinal: o glifo também muda. Nenhuma cor nova.
- **Superfícies**: flat com borda de 1 px, cantos superelípticos por `CntRadius`. Sem sombra em cartão.
- **Fundo dos gráficos grandes**: malha de pontos discreta e faixas alternadas por ano, com papéis de superfície já publicados.

## 5. Tela por tela

### Cabeçalho da página (mudança 1; a nota e os passos entram na 5)

Título "Travessia" em display de cartaz. Ao lado, números de resumo com legenda: tempo de travessia, marcos, topos superados (a partir da 2) e constância (a partir da 4). Abaixo, à esquerda, a nota em display médio com um filete de acento à esquerda e o selo "Gerado por IA" com a data; à direita, "Próximos passos" como linhas com seta. As abas ficam abaixo, em display, com sublinhado de acento na ativa (`CntSegmentedTabs`, com variante sublinhada se for preciso).

### Linha (mudança 2)

- Bloco único com borda. No alto, à esquerda: legenda, o patrimônio em cartaz e a distância do topo. À direita, o filtro por grupo, cada opção com o glifo do grupo.
- Gráfico com cerca de 440 px de altura a partir de 1200 px e 280 px abaixo de 768 px. Linha no acento, área abaixo dela com o acento em baixa opacidade, nível do topo tracejado com a legenda "Topo" e o mês, ponto de hoje na cor de texto.
- **Um alfinete por mês com marco**, com `CntJourneyPin`. Hastes de duas alturas, alternadas, para alfinetes de meses vizinhos não se cobrirem.
- **Leitura mês a mês**: com o ponteiro sobre o gráfico (ou arrastando o dedo), uma linha vertical e um ponto marcam o mês, e o bloco do alto passa a mostrar o mês, o patrimônio daquele mês e a distância para o topo. Ao sair, volta ao valor de hoje. O estado do ponteiro fica em `ValueNotifier` ou `BlocSelector` próprio: o gráfico e a lista não são reconstruídos a cada movimento.
- Faixa inferior do bloco, em superfície elevada: o mês do alfinete selecionado e os marcos dele. O alfinete mais recente vem selecionado.
- Abaixo, `CntJourneyTimeline` com toda a história, respeitando o filtro.
- Nesta mudança o gráfico é o da série mensal; não é o `fl_chart` reativo de outras telas.

### Topos (mudança 2)

- Abertura: a frase "n superados, n em travessia." em cartaz, com a maior travessia e as compras não avaliadas ao lado.
- Duas seções com título e filete: "Em travessia" e "Superados". Grade de `CntCrossingFrame`, 1 coluna abaixo de 768 px, 2 até 1199 px, 3 ou 4 a partir de 1200 px.
- Cada peça: número de ordem ("Nº 01"), variação em percentual, ticker em display, o grafismo, a duração em cartaz, a frase da situação e "Compra em … · pago …". A curva usa as velas que a página já carregou, reduzidas a no máximo 60 pontos.
- Em travessia: curva e ponto na cor de apoio. Superado: curva no acento e percentual na cor positiva.

### Renda (mudança 3)

- Abertura: a renda mensal média em cartaz, com a frase do próximo degrau e "Editar degraus" ao lado.
- `CntIncomeStairs` em um bloco com borda, com rolagem horizontal abaixo de 900 px. Sobre cada patamar: a situação ("Coberto · mar 2024" ou o percentual), o rótulo em display e o valor por mês.
- **A altura dos patamares usa escala logarítmica do valor**, para caber do menor degrau à meta. A altura é ordem, não proporção: o valor está sempre escrito. Diga isso na ajuda do bloco.
- "Bola de neve": uma grade de `CntProgressRing`, um por ativo, com o ticker e a frase "Proventos já somam n% da posição". Com valores ocultos, o percentual do anel fica mascarado, porque revela a quantidade de cotas; o da frase continua visível.

### Hábitos (mudança 4)

- Primeiro bloco: `CntYearRings` à esquerda e, à direita, "n meses seguidos com aporte" em cartaz, a frase da folga, a explicação dos anéis e a legenda dos três estados.
- **Acessibilidade dos anéis**: o grafismo tem um rótulo com o resumo, e cada segmento é alcançável pelo leitor de tela com "Março de 2026: aporte". Abaixo de 480 px de largura, ou com escala de texto de 200%, o bloco oferece "Ver como lista", que mostra os mesmos meses em linhas por ano.
- Segundo bloco: fechamento mensal, com o título, `CntStepRail` dos quatro passos e o botão "Fechar <mês>". Fechado, os passos ficam preenchidos e o botão some.
- Terceiro bloco: três números (meses fechados, dentro da meta, imposto em dia), cada um com doze traços que enchem conforme a contagem e a frase de apoio.

### Retrospectiva (mudança 1)

- **O seletor é o próprio ano**: os anos em display, o selecionado em tamanho de cartaz e os outros menores, na cor de apoio.
- `CntStoryStage`, um número por tela, na ordem dos cartões de `design.md` 4. Telas com grafismo: aportes e topos do ano (`CntMonthDots`), proventos do ano (`CntMiniBars`), maior pagador (barra da parte dele).
- Abaixo do palco, a grade dos mesmos números em cartões pequenos, que servem de índice: tocar um leva o palco àquela tela. O cartão da tela atual tem a borda no acento.
- Trocar de ano volta à primeira tela. O palco não avança sozinho.
- Abaixo, "Marcos de <ano>" com `CntJourneyTimeline`.

### Cartão de compartilhar (mudança 1)

1080 × 1350, grafite nos dois temas. No alto, a marca e "Travessia". O ano em display gigante. A linha do ano atravessa o cartão, com o nível do topo tracejado, um `CntJourneyPin` em cada mês com marco e o ponto do fim do ano. Embaixo, quatro números em grade 2 × 2. Sem reais, sem quantidades e sem tickers.

### Lembrança na Visão geral e cartão em Proventos (mudanças 2 e 3)

- Lembrança: uma linha com o glifo do grupo em uma cabeça de alfinete, o texto, "Ver na Travessia" e o botão de dispensar.
- Próximo degrau: legenda, o percentual em display, a frase e uma linha fina de progresso com o ponto atual e o ponto do degrau.

## 6. Movimento

- Durações e curvas só de `CntMotion`.
- Ao abrir a aba Linha pela primeira vez na visita: a linha se revela da esquerda para a direita e os alfinetes entram em sequência, cada um com um pequeno atraso. A escada e os anéis fazem a mesma revelação. Trocar de aba faz o conteúdo subir levemente ao entrar.
- **Uma vez por visita.** Atualização de dados, filtro, ponteiro e troca de tema não repetem a entrada.
- O ponto de hoje (na Linha e na escada) pulsa devagar. É a única animação em laço.
- Com movimento reduzido no sistema, nada anima: tudo aparece no estado final e o ponto não pulsa.
- Cada grafismo grande fica em `RepaintBoundary`. A regra de `AGENTS.md` sobre gráficos reativos sem animação adicional continua valendo para `fl_chart`; a entrada única destes componentes próprios é a exceção, e fica registrada em `openspec/flutter-overrides.md`.

## 7. Aprovação visual antes do motor

Cada mudança começa pela etapa 0 de `tasks.md`: os componentes novos dela são montados no Widgetbook, e as telas são montadas com dados fictícios fixos (os do protótipo), nos dois temas, em 390, 768 e 1440 px, com e sem valores ocultos, nas duas vozes. O executor entrega as capturas e **para**. O motor, o estado e a ligação com a carteira só começam depois que o responsável aprovar as capturas. Ajuste pedido na aprovação é feito antes de seguir.

## 8. Decisões da aprovação da etapa 0 (28/12/2026)

O responsável aprovou a etapa 0 da mudança 1 e os componentes das mudanças 2, 3 e 4, com estas decisões:

- **Título.** Na rota da Travessia, o cabeçalho do app não repete "Travessia": o título é o de cartaz, na página (tarefa 3.1).
- **Barras com valores ocultos.** `CntMiniBars` continua mostrando a proporção entre os meses; só os reais são mascarados.
- **Palco.** O conteúdo sobe levemente a cada troca de tela; com movimento reduzido, não.
- **Peça do museu.** O alfinete do dia da compra usa `cnt.pin`, a cor de compra perto da máxima no resto do app. Datas no padrão do app (10/07/2025).
- **Bola de neve.** Com valores ocultos, o percentual do Magic Number fica mascarado.
- **Anéis de aporte.** No máximo os 4 anos mais recentes; a folga é um tracejado grosso.

## 9. Decisões da aprovação da etapa 0 das mudanças 2 a 5 (29/12/2026)

O responsável aprovou a etapa 0 das mudanças 2, 3, 4 e 5, com estas decisões:

- **Linha.** `CntJourneyChart` é um componente irmão de `CntSummitChart`, que não muda. No celular o gráfico cabe na largura e o arraste do dedo é a leitura do mês. A leitura de um mês passado diz "n% abaixo do topo de hoje".
- **Museu.** A grade mantém 4 colunas em 1440 px sem a barra lateral.
- **Linha do tempo.** `CntJourneyTimeline` ganha mais espaço entre um ano com um só marco e o divisor seguinte.
- **Renda.** A renda média usa `poster`, e não `posterSm`. O último degrau chama "Independência". Com todos os degraus cobertos, o texto é "Todos os degraus cobertos" nas duas vozes. Nos degraus derivados da meta ("10% da meta", "25% da meta", "Independência"), o texto é o seco mesmo com o tom descontraído. A ordem da bola de neve pelo percentual do Magic Number vale também com valores ocultos.
- **Malha de pontos.** O palco da retrospectiva usa a mesma cor da escada (`borderStrong`).
- **Hábitos.** O título do fechamento é "<Mês> está disponível". O desenho de cada passo do roteiro é revisto pelo responsável quando houver dados reais.
- **Nota.** No boletim, só a seção "Sua travessia" leva "Gerado por IA". Sem nota, os próximos passos ocupam a esquerda.
- **Cartão de compartilhar.** Com o ano em aberto, o rótulo é "proventos sobre o mesmo período de <ano anterior>".

Decisões da revisão das telas ligadas aos motores:

- **Recorde de proventos.** O marco só existe quando o mês supera o maior mês anterior em pelo menos 20%. Com qualquer alta, a carteira que cresce tinha um recorde quase todo mês, e marco que acontece todo mês deixa de ser marco.
- **Reavaliar.** Fica no rodapé da aba Topos, ao lado de "n compras não avaliadas", como botão de texto pequeno. Sozinho acima do título, competia com ele.
- **Compras no Raio-X.** A lista de compras perto da máxima não tem título visível, porque o indicador logo acima já tem esse nome. O leitor de tela continua com o nome da lista.
