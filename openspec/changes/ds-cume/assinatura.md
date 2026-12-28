# Assinatura: o que só este produto tem

[tokens.md](tokens.md), [componentes.md](componentes.md) e [graficos.md](graficos.md) deixam o sistema correto e coerente. Este documento define o que o torna reconhecível e premium: sete decisões, cada uma com medida exata, dado de origem e técnica em Flutter. Onde um valor daqui divergir dos outros documentos, vale o daqui, e o executor registra em "Desvios".

Todas as técnicas citadas estão em [viabilidade-flutter.md](viabilidade-flutter.md) e as marcadas com "provado" aparecem em [prova/prova.png](prova/prova.png).

## Princípio

O nome do produto é uma confissão: comprei no topo. A assinatura transforma a confissão em instrumento. O produto mede o topo, mostra a distância até ele e trata o investidor como adulto: número exato, origem à vista, uma frase que responde antes do desenho.

Três regras de gosto valem para tudo que vem abaixo.

1. **Um gesto por região.** Cada região da tela tem no máximo um elemento de assinatura (o alfinete, a hachura, o display). Dois juntos viram enfeite.
2. **Precisão antes de efeito.** Nenhum brilho, degradê ou movimento existe sem carregar um dado.
3. **Luz de cima.** A única fonte de luz está no topo: realce de 1 px na borda superior das camadas flutuantes, degradê que morre na base das áreas. Nunca sombra para cima, nunca brilho lateral.

## 1. A linha e o alfinete

A identidade já existe e está no ar: `CntPinChart` conta a história do nome na tela de entrada. A linha sobe, a compra é marcada no topo por um alfinete ("Você comprou aqui"), a linha cai e, com paciência, supera o topo antigo. A assinatura do produto é levar essa mesma gramática da ilustração para os dados reais do investidor. Ninguém mais tem esse desenho, e ele sai do nome.

Não há curvas de nível, relevo nem montanha em nenhuma tela. Essa direção foi abandonada.

### 1.1 A gramática, medida em `cnt_pin_chart.dart`

| Elemento | Medida | Cor |
|---|---|---|
| Linha | 2,4 px na ilustração, 2 px nos gráficos de dado. Pontas e junções redondas | `chartPortfolioLine` (violeta). Em alto contraste, `textPrimary` |
| Área | Degradê vertical de 20% a 0% da cor da linha | |
| Alfinete | Círculo de raio 5, halo de raio 11 a 18%. Cai 22 px com `easeOutBack` | `pin` |
| Etiqueta do alfinete | Caixa de raio `control`, 9 px de respiro lateral e 6 vertical, 12 px acima do ponto; vira de lado antes de sair do gráfico | Fundo `surfaceElevated`, borda `borderStrong` |
| Nível do topo | Tracejado de 4 px, vão de 5, 1 px, começando 10 px depois do máximo | `textPrimary` a 24% |
| Ponto de chegada | Raio 4,5. Onda única de 5 a 35 px, traço de 1,5 px | Cor da linha |
| Réguas de tempo | Cinco verticais de 1 px | `textPrimary` a 5%. Só na ilustração |
| Cursor | Vertical de 1 px a 22%, ponto de raio 3,5 com halo de 6,5 a 28% | `textPrimary` e a cor da linha |
| Momentos | Euforia, Topo, Arrependimento, Paciência, Novo topo | Etiqueta centrada sobre o cursor |

A ilustração e os gráficos reais desenham com as mesmas funções (`cnt_pin_marks.dart`, tarefa 3.20). Se a medida muda num, muda no outro.

### 1.2 Da ilustração para o dado: CntSummitChart

Toda série de valor que pertence ao investidor (patrimônio, posição, classe) é desenhada com a gramática acima.

| Marca | No dado real |
|---|---|
| Nível do topo | Do maior valor da série até a borda direita. Rótulo "TOPO" em `overline` com o valor, alinhado à direita, 16 px acima do nível |
| Distância do topo | O vão entre o nível e a série, depois do máximo, hachurado: linhas a 45°, passo de 5 px, 1,2 px, `negative` a 50%. Some quando a série está no topo |
| Alfinetes | Um por compra, no gráfico de posição ([1.3](#13-o-alfinete-é-uma-compra)). No gráfico do patrimônio inteiro não há alfinetes: seriam dezenas |
| Ponto de chegada | No último ponto. Faz a onda uma vez quando o último ponto é um novo topo |

**Leitura em frase**, acima do desenho, sempre uma destas:

| Estado | Frase | Selo |
|---|---|---|
| No topo (último ponto é o máximo) | "No topo desde 12 de dezembro." | `CntBadge` `brand` "Novo topo" |
| Abaixo | "2,7% abaixo do topo de R$ 189,4 mil, há 61 dias." | nenhum |
| Série com um ponto | "Ainda sem histórico para medir o topo." | nenhum |

**Momentos no cursor.** Com a preferência "Tom descontraído" ligada ([7](#7-voz)), o cursor do `CntSummitChart` nomeia a fase do ponto, como na ilustração, ao lado da data e do valor. A fase sai de regra fixa, em `cnt_high_water.dart`:

| Fase | Regra |
|---|---|
| Novo topo | O ponto é o máximo acumulado e é o último máximo da série |
| Topo | O ponto é um máximo acumulado que foi superado depois |
| Euforia | Terceiro ponto seguido, ou mais, renovando o máximo |
| Arrependimento | Abaixo do máximo acumulado e caindo em relação ao ponto anterior |
| Paciência | Abaixo do máximo acumulado e subindo ou parado |

Com a preferência desligada, o cursor mostra só data, valor e distância do topo.

**Componente.** `CntSummitChart` substitui `CntWealthEvolutionChart` na Visão geral e entra no Raio-X (valor da posição) e no card de cada classe. Variante `compact` (altura 120, sem eixo) para cards. A distância do topo também vira métrica avulsa: `CntMetric` "Distância do topo" na faixa de indicadores da Visão geral, de Meus ativos e do Raio-X.

**Cálculo.** `lib/core/utils/cnt_high_water.dart`, função pura: recebe a série já usada pelo gráfico e devolve o máximo, o índice do máximo, a distância percentual atual, a maior distância, a duração em dias da distância atual e a fase de cada ponto. Nenhuma rota nova. Testes: série plana, máximo no último ponto, máximo no primeiro, série com lacuna, um ponto.

**Flutter.** `CustomPainter` com `repaint:` ligado ao `ValueNotifier` do cursor, como `CntPinChart` já faz. Hachura por `clipPath` do vão seguido de linhas. Provado em [prova/prova.png](prova/prova.png).

**Momento.** Ao abrir o app num novo topo, o ponto de chegada faz a onda uma vez e o selo aparece. `CntMoment` garante uma vez por topo. Com movimento reduzido, só o selo.

### 1.3 O alfinete é uma compra

No login, o alfinete diz "Você comprou aqui". No produto, ele diz a mesma coisa, com as compras de verdade.

| Onde | Desenho | Origem |
|---|---|---|
| `CntSummitChart` da posição | Alfinete sobre a linha, na data de cada compra | Movimentações do ativo |
| Velas, no Mercado e no Raio-X | Marcador circular abaixo da vela da compra. Venda: círculo vazado acima da vela. Provento: ponto de 4 px na base, `positive` | Movimentações e eventos |
| Preço médio | Linha horizontal tracejada com etiqueta no eixo "PM 9,38" | `avgPrice` |

**Cor do alfinete.** `pin` (o tom de perda, como na ilustração) quando a compra caiu no terço de cima da faixa de 52 semanas anterior à data. `textPrimary` nas demais. É o único uso de cor de perda que não é um número: o alfinete rosa é, literalmente, "comprei no topo".

**Ao passar sobre um alfinete:** a etiqueta com data, quantidade, preço e a variação desde então em `CntDelta`. No alfinete rosa, com o tom descontraído ligado, a primeira linha é "Você comprou aqui".

**Mais de 24 compras no período visível:** os alfinetes vizinhos se agrupam num só, com a contagem na etiqueta.

**Leitura de compras**, abaixo do gráfico, em `CntStatStrip`:

- **Preço médio contra a faixa de 52 semanas**, em `CntRangeBar` com a marca do preço de hoje.
- **Compras perto da máxima**: "3 de 11 compras perto da máxima". Sem cor de erro no texto: é dado, não bronca.
- **Resultado por compra**: melhor e pior compra, em `CntDelta`.

**Cálculo.** `features/assets/domain/services/purchase_reading.dart`, função pura sobre as movimentações e as velas diárias já carregadas (`/api/market/candles`, até 5 anos). Compra anterior ao início das velas fica fora da contagem e a frase diz "8 de 11 avaliadas". A regra do terço é nova e está escrita em [specs/assets-and-custom-curves/spec.md](specs/assets-and-custom-curves/spec.md) para aprovação do responsável; nada entra sem esse aceite (tarefa 10.9).

**Flutter.** No `CntSummitChart`, `paintPin` no pintor. Nas velas, a biblioteca local já traz `createSeriesMarkers` (forma `circle`) e `createPriceLine`, conferidos no arquivo em `assets/charts`. Entram duas ações na ponte: `setMarkers` e `setPriceLines` ([graficos.md](graficos.md) 6.2). O marcador da biblioteca não desenha halo; nas velas o alfinete é só o círculo. A etiqueta é do Flutter, posicionada pelas coordenadas da mensagem `marker`. Venda e provento são de um desenho próprio da página: a biblioteca não tem círculo vazado nem ponto na base.

### 1.4 Recortes da história: CntPinArt

Vazio, falha, espera e sucesso usam um pedaço da mesma linha, nunca um desenho novo.

| Variante | Trecho da série | Desenho | Usa em |
|---|---|---|---|
| `inicio` | 0 a 30% | A linha começa a subir e termina no ponto de chegada | Carteira vazia, primeiro uso de uma área |
| `queda` | 18% a 56% | Alfinete no topo, nível tracejado, queda; os últimos 22% do traço tracejados e sem ponto | Falha ao carregar |
| `paciencia` | 40% a 80% | O vale e a retomada, com o nível do topo acima | Sem conexão, nada encontrado, dado ainda indisponível |
| `novoTopo` | 50% a 100% | A linha cruza o nível e o ponto de chegada faz a onda | Importação concluída, meta atingida, novo topo |

Tamanhos: 96 por 48, 160 por 80 e 240 por 120. Sem eixo, sem número. Provado nas quatro variantes.

## 2. Numerais de precisão

O número é o produto. Dez regras, todas em `CntAmount`, `CntDelta` e `cnt_format.dart`.

| # | Regra | Medida |
|---|---|---|
| 1 | Valor principal em Bricolage com algarismos tabulares e alinhados | `FontFeature.tabularFigures()` e `liningFigures()`. Conferido: com `tnum` os dez dígitos têm a mesma largura |
| 2 | Símbolo da moeda e centavos menores, na mesma linha de base | 62% do corpo, cor `textSecondary`. Um só `Text.rich` |
| 3 | Largura por tamanho óptico | `opsz` igual ao corpo; `wdth` 96 em `hero`, 100 abaixo de 26 |
| 4 | Sinal de menos verdadeiro | U+2212, nunca hífen. Sinal de mais sempre presente em variação |
| 5 | Setas desenhadas, não digitadas | A IBM Plex Sans não tem ▲ nem ▼ (provado: saem como caixa vazia). `CntDelta` desenha o triângulo com `Path`, 8 px |
| 6 | Magnitude por extenso em tamanho de rótulo | "R$ 184,2 mil", "1,2 mi", "3,4 bi": o sufixo em 85% e `textSecondary` |
| 7 | Percentual com o sinal de porcento menor | 85% do corpo |
| 8 | Coluna alinhada pela vírgula | Casas decimais fixas por coluna e algarismos tabulares, alinhamento à direita. Cripto: até 8 casas, zeros finais em `textTertiary` |
| 9 | Zero é neutro | "0,00%" em `textSecondary`, sem seta |
| 10 | Só os dígitos que mudam se movem | `CntRollingNumber` desliza por coluna de dígito, 220 ms, e só quando o valor muda por dado novo, nunca ao entrar na tela |

Valores ocultos: o símbolo fica e o número vira cinco "•" de largura tabular, sempre cinco, para não revelar a ordem de grandeza. A largura é fixa por papel tipográfico, então a tela não pula ao alternar.

## 3. Matéria

| Decisão | Medida | Flutter |
|---|---|---|
| Canto superelíptico | Cartões 16, camadas 24, controles 10 | `RoundedSuperellipseBorder` em `ShapeDecoration`. Provado. Onde o motor não suporta, cai em canto circular sem erro |
| Fio de 1 px | Borda `borderSubtle`; divisor `borderFaint` | `BorderSide`, sempre 1 px lógico |
| Realce de topo | Só em camada flutuante e no cartão principal da tela, no tema escuro: traço de 1 px, branco de 0 a 14% e de volta a 0 ao longo da largura | O Flutter não tem sombra interna. `CustomPaint` com `foregroundPainter` e `ui.Gradient.linear`. Provado |
| Sombra | Só em camada flutuante, duas camadas de `BoxShadow` | [tokens.md](tokens.md) 10 |
| Sem desfoque de fundo | O véu é cor sólida com opacidade | `BackdropFilter` custa quadros na Web e está proibido |
| Poço | Campo e trilho mais escuros que o cartão | `surfaceWell` |
| Um violeta cheio por região | Botão `primary` | Verificado por `material_check.cjs` no inventário |
| Degradê só sob série | De 20% a 0%, de cima para baixo | `ui.Gradient.linear` no pintor |

## 4. Resposta em frase

Cada gráfico e cada card analítico abre com uma frase de uma linha que responde à pergunta do título. O desenho vem depois, como evidência.

- Texto em `body`, com o dado principal em `bodyStrong` e `textPrimary`. Nos gráficos principais, em `display` ("Você chega lá em 2040").
- Gerada por modelos fixos, sem IA: `lib/core/utils/cnt_readouts.dart`, uma função pura por gráfico, que recebe os mesmos dados do desenho e devolve a frase e o resumo para leitor de tela.
- Três formas por gráfico: normal, dados insuficientes ("Faltam 3 meses de histórico para medir a oscilação.") e valores ocultos (saem dinheiro e quantidade, e o percentual fica: "2,7% abaixo do topo, há 61 dias.").
- Nunca aconselha. Descreve: "FIIs e Ações BR andam juntos", não "diversifique".

Tabela de frases por gráfico: [lentes.md](lentes.md) 6.

## 5. Origem à vista

O fundamentalista não confia em número sem fonte, e a API já devolve origem e defasagem em cada indicador (`Indicator.status`, `source`, `period`, `published`).

- Todo indicador de fundamento tem um ponto de 6 px à direita do rótulo: `positive` (atual), `warning` (defasado), `textTertiary` (estimado ou de referência).
- Ao tocar ou focar: `CntPopover` com fonte, período de referência, data de publicação, fórmula e o link do documento da CVM quando houver.
- Indicador indisponível mostra "—" e o motivo no popover, nunca zero.
- Rodapé de cada bloco: `CntFreshness` com a data da coleta.

Componente: `CntProvenance` (ponto e popover) e a variante `CntMetric.withProvenance`.

## 6. Duas lentes e a bancada

O mesmo dado serve a duas cabeças. O produto não esconde nada de ninguém: muda a ordem e a densidade.

- **Lente Preço**: abre pelo gráfico, pelo risco e pela estatística.
- **Lente Negócio**: abre pelo valor, pela renda e pelos resultados da empresa.
- **Bancada**: modo de tabela densa com teclado, para quem trabalha em planilha.

Especificação completa em [lentes.md](lentes.md).

## 7. Voz

O humor do nome aparece em seis lugares exatos e em nenhum outro. Fora deles, o tom é seco e preciso.

| Lugar | Texto |
|---|---|
| Carteira vazia, com `CntPinArt` `inicio` | "Sua carteira começa aqui. O topo vem depois." |
| Novo topo | "Novo topo. Desta vez ele é seu." |
| Etiqueta do alfinete rosa | "Você comprou aqui" e, na leitura de compras, "Perto da máxima de 52 semanas. Acontece nas melhores carteiras." |
| Cursor do gráfico do topo | Os cinco momentos: Euforia, Topo, Arrependimento, Paciência, Novo topo |
| Nota de versão das cores de classe, na Visão geral | "As classes trocaram de cor. O topo continua onde estava." |
| Página não encontrada | "Nada por aqui. Nem topo, nem fundo." |

Todos, menos o da página não encontrada, podem ser desligados em Conta, na preferência "Tom descontraído", ligada por padrão. Desligada, os textos viram "Sua carteira começa aqui.", "Novo topo.", "Perto da máxima de 52 semanas." e "As cores das classes mudaram."; a etiqueta do alfinete rosa mostra só os dados da compra e o cursor não nomeia momentos.

## Onde cada assinatura aparece

| Tela | Topo | Alfinetes | Numerais | Frase | Origem | Lentes |
|---|---|---|---|---|---|---|
| Visão geral | Gráfico principal e métrica | | hero | sim | | ordem dos blocos |
| Meus ativos | Métrica e coluna "Do topo" | | tabela | | | colunas e bancada |
| Raio-X | Gráfico da posição | sim | kpi | sim | sim | ordem das abas |
| Mercado | | sim | hero 36 | | | |
| Proventos | | | kpi | sim | sim | |
| Risco e metas | Pior queda | | | sim | | |
| Explorar | | | tabela | | sim | colunas |
| Independência | | | display | sim | | |
