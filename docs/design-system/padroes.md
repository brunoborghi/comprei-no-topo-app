# Padrões e governança

Regras que atravessam componentes e telas: como a página se organiza, como o produto se comporta enquanto carrega, falha ou esconde valores, como escreve números, como se move, como responde ao toque, e como o sistema é mantido depois de pronto.

## 1. Página

### 1.1 Grade

| Largura | Colunas | Margem | Calha | Moldura |
|---|---|---|---|---|
| Abaixo de 600 | 4 | 16 | 16 | Barra inferior de 64, cabeçalho de 56 |
| 600 a 767 | 8 | 16 (24 a partir de 680) | 16 | Idem |
| 768 a 1199 | 8 | 24 | 24 | Trilho de 76, cabeçalho de 64 |
| 1200 a 1439 | 12 | 24 | 24 | Barra lateral de 252 (ou trilho), cabeçalho de 64 |
| A partir de 1440 | 12 | 32 | 24 | Idem. Conteúdo de margem a margem |

Divisões permitidas num `CntEqualHeightRow`: 12, 8 + 4, 7 + 5, 6 + 6, 4 + 4 + 4 e 3 + 3 + 3 + 3. Abaixo de 768 tudo empilha. As divisões 5:7 e 4:7 e a largura "29% entre 302 e 392" que existem hoje migram para 8 + 4 ou 7 + 5.

**Largura total e refluxo.** O conteúdo ocupa a área entre as margens em qualquer largura. O que cresce é o número de colunas, e não a folga:

- Blocos entram em `CntFlowGrid`, com a largura mínima em que cada um ainda se lê. A conta usa a área, e não a janela: acerta com a barra recolhida ou um painel aberto.
- Indicadores param em 392 cada (`CntStatStrip.itemMax`) e ficam à esquerda. Na primeira dobra, dividem a linha com o valor principal quando cabem.
- Texto corrido para em 680 (`readingMax`), com `CntReadingWidth`.
- Mudar de coluna não perde o que foi escrito, aberto ou rolado.

Enquanto a mudança `cume-todas-as-telas` anda, a tela que ainda não refluiu para em 1680. Ela passa à largura total com `CntPageScaffold(fill: true)`, e o parâmetro sai quando todas passarem. Cada tela é conferida em 390, 768, 1200, 1440, 1920 e 2560 com `test/support/cume_widths.dart`.

### 1.2 Hierarquia da primeira dobra

1. Aviso que pede ação, se houver (`CntBanner`).
2. Valor principal, sem card (`hero`).
3. Indicadores de apoio (`CntStatStrip`).
4. O gráfico ou a lista que explica o valor.

Só o item 2 usa a fonte de display em número. Só um elemento da dobra é violeta cheio.

### 1.3 Cabeçalho da página

O título da tela fica no cabeçalho da moldura, em `pageTitle`, com o subtítulo em `caption` só no computador. Abas da página (`CntUnderlineTabs`) ficam logo abaixo, presas ao topo ao rolar, sobre `canvas`, com divisor que aparece quando há conteúdo por baixo. Controles da página (período, ano) ficam à direita das abas no computador e abaixo delas no celular.

### 1.4 Densidade

Confortável é o padrão. Compacta reduz preenchimento e altura de linha (tokens, seção 6) e não muda tamanho de título nem de valor. Toda história do catálogo é conferida nas duas.

## 2. Estados

Toda região com dado remoto tem cinco estados desenhados. Nenhum é deixado como texto solto.

| Estado | O que o usuário vê | Componente | Regra |
|---|---|---|---|
| Carregando pela primeira vez | A forma do que vem | Esqueleto | Depois de 300 ms, por no mínimo 400 ms |
| Atualizando | O dado anterior e um sinal discreto | `CntRefreshMark`, `CntTopProgress` | O conteúdo não some |
| Vazio | Por que está vazio e o que fazer | `CntEmptyState` | Tipo certo: primeiro uso, filtro, concluído, indisponível |
| Falha | O que não deu certo e como tentar | `CntLoadFailure` | Sempre com "Tentar de novo" |
| Dado antigo | O dado e de quando ele é | `CntNotice` de aviso, `CntFreshness` | O valor nunca aparece como atual |
| Parcial | O que falta | `CntBanner` ou `CntBadge` "Parcial" | Com o caminho para ver o que falta |
| Valores ocultos | A estrutura sem os números | Máscara | A tela não muda de tamanho |
| Sem conexão | Que está sem conexão e o que continua valendo | `CntOfflineNotice`, em `notice` de `CntPageScaffold` | Os dados em cache continuam visíveis. O aviso entra e sai sem mover o que está à vista |

**Valores ocultos.** Somem valores em dinheiro, quantidades e saldos. Continuam os percentuais, inclusive peso na carteira, resultado, desvio da meta e correlação, e também as barras de peso, os nomes, as datas e a forma dos gráficos de linha. A máscara protege o tamanho da posição, em dinheiro e quantidade. O resultado em percentual, junto com a cotação pública, permite calcular o preço médio: é uma decisão do responsável. O preço médio fica coberto onde aparece escrito e no trilho de `CntRangeBar`. A proporção que revela uma quantidade, como a do Magic Number, também some. Ocultar e mostrar não desloca nada: a máscara tem a largura do valor. Telas que hoje trocam tudo por uma frase ("Pendências ocultas", "Consulta indisponível") passam a mostrar a estrutura com máscaras, a não ser onde o texto em si é o dado sensível.

**Sem conexão.** O app não sonda a rede: `ConnectionMonitor` lê o resultado das consultas que já existem. Falha de rede liga o aviso, e a primeira resposta do servidor, mesmo de erro, desliga. Demora não conta. A tela que não usa `CntPageScaffold` põe o aviso num `CntNoticeSliver`.

**Ação em andamento.** O botão entra em espera e mantém a largura. O formulário fica bloqueado. Se a ação passa de 4 s, aparece uma linha em `caption` dizendo o que está acontecendo ("Consultando cotações…"): passe a frase em `busyMessage` de `CntActionBar`. Ao terminar, aviso flutuante com o resultado e, quando possível, "Desfazer".

**Ação destrutiva.** Apagar um registro: aviso flutuante com "Desfazer" por 8 s, sem diálogo. Apagar em massa ou sem volta: diálogo com botão `danger` e o nome do que será apagado. Apagar a carteira: palavra digitada.

## 3. Formulários

| Regra | Detalhe |
|---|---|
| Uma coluna | Campos empilhados. Dois lado a lado só quando formam um par (quantidade e preço, de e até) |
| Rótulo acima | Sempre visível. O exemplo dentro do campo não substitui o rótulo |
| Opcional é marcado | "(opcional)" em `textTertiary` no rótulo. O obrigatório não leva asterisco |
| Validação | Ao sair do campo e ao enviar. Nunca enquanto se digita, a não ser para liberar um campo já marcado com erro |
| Erro | Abaixo do campo, com ícone, dizendo como corrigir. Ao enviar com erro, o foco vai ao primeiro campo inválido (`focusInvalidField`) |
| Ordem dos botões | Principal à direita no computador, no topo da pilha no celular. Cancelar é `quiet` |
| Teclado | Tipo certo por campo (decimal, número, e-mail). "Próximo" avança, "Concluído" envia no último campo. A ação principal fica presa acima do teclado |
| Valores padrão | Data de hoje, preço atual, última corretora. Reduzem toques sem esconder o que foi preenchido |
| Alteração não salva | Fechar o painel pergunta: "Descartar alterações?" |
| Salvamento automático | Onde existe (preferências, notas), `CntBadge` "Salvando…" e depois "Salvo" ao lado do título |

## 4. Números e texto

### 4.1 Formato

| Dado | Formato | Exemplo |
|---|---|---|
| Dinheiro | Símbolo, espaço fino, milhar com ponto, duas casas | R$ 184.213,56 |
| Dinheiro curto | Uma casa e a unidade por extenso | R$ 184,2 mil · R$ 1,24 mi · R$ 2,1 bi |
| Dinheiro em dólar | "US$" | US$ 1.240,00 |
| Percentual | Duas casas em variação e rentabilidade, uma em peso e alocação | +2,14% · 18,5% |
| Pontos percentuais | "p.p.", com sinal | +5,8 p.p. |
| Quantidade | Sem casas para ações e cotas. Até oito para cripto, sem zeros à direita | 100 · 0,0425 |
| Múltiplo | Uma ou duas casas e "x" | 8,4x |
| Data curta | dd/mm ou "12 mar" | 12 mar |
| Data completa | dd/mm/aaaa | 12/03/2026 |
| Mês | Três letras minúsculas, ano com dois dígitos quando muda | mar · jan 26 |
| Hora | 24 horas | 14:02 |
| Tempo relativo | Até 59 min "Há 12 min". Até 23 h "Há 3 h". Depois, a data | Há 12 min |
| Sinal negativo | Sinal de menos tipográfico (−), não hífen | −0,82% |
| Sem dado | Travessão | — |
| Não se aplica | "n/a" em `textTertiary` | n/a |
| Zero | "0,00", sem cor de ganho ou perda | 0,00% |

Todo número usa algarismos tabulares. Colunas de número alinham à direita e pela vírgula. `CntFormat` é o único lugar que formata. `CntAmount` e `CntDelta` chamam `CntFormat`.

### 4.2 Texto da interface

O vocabulário é o de `lib/core/copy/cnt_terms.dart`: o rótulo é o termo ou a sigla de mercado (DY, YoC, P/L, Volatilidade, Beta, VaR), e a descrição leiga fica na ajuda e na busca. Se o termo de mercado não corresponde ao cálculo, fica o descritivo. Regras de forma:

- Título é substantivo curto ("Valuation", "Compras", "Risco"), sem pergunta nem frase. Subtítulo só quando traz período, base ou fonte.
- A frase de leitura do gráfico fica sempre no rótulo do leitor de tela. Na tela, só com "Mostrar leitura dos gráficos" (`CntReadings`, desligada por padrão), e sem espaço reservado. O aviso de dado que falta aparece sempre.
- O tom descontraído (`CntVoice`) vem desligado.

- Só a primeira palavra em maiúscula em títulos, botões e rótulos. Sem maiúsculas forçadas em rótulos de grupo e de coluna. A única exceção é a marca "TOPO" no gráfico.
- Botão começa com verbo e diz o que acontece: "Registrar compra", "Salvar metas". O mesmo verbo no aviso de resultado: "Metas salvas".
- Sem ponto final em título, rótulo, botão e item de lista curto.
- Erro: o que aconteceu e o que fazer, sem código técnico e sem culpa do usuário.
- Vazio: o estado no título e o próximo passo na frase.
- Sem reticências em rótulo de botão, a não ser no estado de espera.
- Sigla de mercado com ajuda de termo na primeira ocorrência da tela.

## 5. Movimento

### 5.1 Princípios

1. O movimento explica uma mudança: de onde veio, para onde foi, o que mudou. Se não explica nada, não existe.
2. O que o usuário provocou responde em até 140 ms. O que entra sozinho pode levar até 320 ms.
3. Dado não dança. Valor que muda rola uma vez. Gráfico se desenha uma vez.
4. Nada em laço, a não ser o esqueleto e o indicador de espera.
5. Com movimento reduzido tudo vira troca direta, e nada de função se perde.

### 5.2 Coreografia

| Situação | Movimento | Duração e curva |
|---|---|---|
| Hover | Cor | `instant` |
| Pressionar | Cor. Escala 0,985 só em card e linha | `fast` |
| Foco | Anel aparece | `instant` |
| Trocar de aba | Indicador desliza. Conteúdo troca direto | `base`, `standard` |
| Abrir menu, tooltip, popover | Esmaece e cresce de 0,96, a partir do gatilho | `base`, `enter`. Sai em `fast` |
| Abrir painel lateral | Desliza da direita, véu esmaece | `slow`, `enter`. Sai em `base`, `exit` |
| Abrir folha inferior | Sobe. Acompanha o dedo ao arrastar | `slow`, `enter` |
| Abrir diálogo | Esmaece e cresce de 0,96 | `base`, `enter` |
| Abrir sanfona | Altura e opacidade | `base`, `standard` |
| Recolher a barra lateral | Largura. Rótulos esmaecem antes de a largura fechar | `slow`, `standard` |
| Trocar de seção no menu | Barra do item ativo desliza. A página troca direto | `base` |
| Aviso flutuante | Sobe 8 px e esmaece | `base`. Sai em `fast` |
| Valor muda | Algarismos rolam | `base`, `expressive` |
| Gráfico monta | Revelação única | `deliberate`, `enter` |
| Barra de progresso | Cresce do zero na montagem | `deliberate` |
| Lista carrega | Sem escalonamento. As linhas aparecem juntas |
| Página pushed (Raio-X no celular) | Transição padrão da plataforma |
| Momento de destaque | Onda única do ponto de chegada | `ripple` |

Entre páginas do menu não há transição: a troca é imediata, como hoje, e o esqueleto cobre a espera.

### 5.3 Toque e vibração

`CntHaptics` continua sem efeito na Web. O uso é padronizado:

| Vibração | Quando |
|---|---|
| `selection` | Tocar uma linha ou um card. Trocar de aba, de chip, de ponto no gráfico, de passo no deslizante |
| `light` | Tocar um botão |
| `medium` | Concluir uma ação (registrar, salvar) |
| `heavy` | Erro que bloqueia e confirmação destrutiva |

O nível vem do componente: aviso de sucesso em `medium`; aviso de erro, campo recusado e botão de perigo em `heavy`.

## 6. Acessibilidade

Mantém tudo o que `ux-phase-5-accessibility-quality` entregou. Esta mudança acrescenta:

| Item | Requisito |
|---|---|
| Contraste de texto | 4,5:1 em todo par, conferido pelo verificador de paleta. Sobre `elevated`, `caption` e textos em `textTertiary` usam `textSecondary` ([tokens.md](tokens.md) 5) |
| Contraste de marca | 3:1 para borda de controle, ícone com função, marca de gráfico e anel de foco |
| Cor nunca sozinha | Variação com seta e sinal. Estado com texto. Série com traço. Estimado com hachura |
| Daltonismo | Cores de dados conferidas em simulação de protanopia e deuteranopia |
| Foco | Um só desenho, visível em toda superfície, nunca cortado por recorte do pai |
| Ordem de foco | A da leitura. Camada prende o foco e o devolve ao fechar |
| Alvo | 44 por 44 |
| Texto a 200% | Nada cortado. Linhas empilham. Valor principal com teto de 130% |
| Leitor de tela | Valor monetário num só nó. Gráfico com resumo e tabela. Ícone decorativo fora da árvore. Região viva para aviso, erro e espera |
| Movimento reduzido | Preferência do sistema ou do app. Chega também ao TradingView |
| Teclado | Tudo o que o mouse faz. Atalhos: `⌘K` ou `Ctrl K` busca, `Esc` fecha, setas em abas, menus, gráficos e listas de sugestão |
| Idioma | `pt-BR` declarado, para a leitura de números e datas |

Roteiro de conferência por tela ([acessibilidade.md](acessibilidade.md)): teclado do início ao fim sem mouse, TalkBack, VoiceOver, alto contraste, 200%, movimento reduzido, valores ocultos, 320 px de largura.

## 7. Catálogo (Widgetbook)

Hoje há nove grupos numerados e 14 componentes compartilhados sem história própria (`CntMetric`, `CntCardSurface`, `CntDataRow`, `CntTableHeader`, `CntSortHeading`, `CntRecord`, `CntMetricGrid`, `CntFilterMenu`, `CntPending`, `CntTopProgress`, `CntLoadFailure`, `CntMetricChange`, `CntUserAvatar`, `CntTermHelp`).

Estrutura nova:

| Grupo | Conteúdo |
|---|---|
| **Fundamentos** | Cor (semânticas com contraste, rampas, dados com simulação de daltonismo), Tipografia (os 21 papéis, com texto real), Espaço, Raio e traço, Profundidade, Movimento (cada duração e curva em ação), Ícones (o vocabulário), Marca (linha, alfinete, nível do topo, ponto de chegada e os quatro recortes) |
| **Componentes** | Uma página por componente de [componentes.md](componentes.md), nas mesmas oito famílias. Cada página: a matriz de variantes por estados, os controles e as regras de uso em duas linhas |
| **Gráficos** | Uma página por gráfico, com os conjuntos de dados de teste: normal, um ponto, com lacuna, plano, com negativo, 250 pontos, com valores ocultos, vazio, carregando |
| **Padrões** | Primeira dobra, estados de página, formulário, tabela que vira lista, painel com rodapé, filtros aplicados |
| **Telas** | As composições de [telas.md](../../openspec/changes/archive/2026-12-28-ds-cume/telas.md) com dados de `catalog_fixtures.dart`, em 390, 768, 1200, 1440, 1920 e 2560. Cada área escreve no próprio arquivo de `lib/widgetbook/stories/screens/` |

As páginas de Fundamentos leem o tema. Nenhuma tabela é copiada à mão. O grupo antigo atrás de `CATALOG_LEGACY` é removido.

Controles globais: tema (escuro, claro, e os dois em alto contraste), densidade, escala de texto (100, 130, 200%), valores ocultos, movimento reduzido, largura.

## 8. Teste de imagem

| | |
|---|---|
| Ferramenta | `alchemist`, que separa imagens de CI (texto em blocos, estáveis entre sistemas) das de plataforma (texto real, locais). O CI compara só as de CI |
| Cobertura | Cada história de Componentes e de Gráficos, nos dois temas e na densidade confortável. Alto contraste, densidade compacta, valores ocultos e texto a 200% têm teste de renderização, sem imagem |
| Pasta | `test/golden/<família>/<componente>/` |
| Atualização | `flutter test --update-goldens --tags golden`. O PR mostra as imagens alteradas e a revisão as aprova uma a uma |
| CI | Fila própria em `tool/ci/test-shards.cjs`, para não atrasar os testes de unidade |
| Tolerância | Zero. Diferença de um pixel falha |
| Fontes | As do produto, carregadas no `flutter_test_config.dart`, para o teste de plataforma mostrar o texto real |

O roteiro `test/widgetbook/phase2_capture.dart`, que grava numa pasta arquivada, é removido.

## 9. Verificadores

| Verificador | Regra | Começa na onda |
|---|---|---|
| `tool/design/palette_check.dart` | Contraste de texto e de marca, distância entre cores de dados com simulação de daltonismo, texto sobre cada passo das escalas | 1 |
| `tool/design/literals_check.cjs` | Fora de `lib/core/theme`, não entra novo `fontSize:`, `Radius.circular(`, `Duration(milliseconds:`, `Color(0x`, `EdgeInsets` nem `SizedBox` com número fora da escala, `Icon(` com `size:` numérico, `withValues(alpha:` | 1 |
| `tool/design/material_check.cjs` | Em `lib/features`, não entra novo `FilledButton`, `OutlinedButton`, `TextButton`, `IconButton`, `TextField`, `TextFormField`, `PopupMenuButton`, `ExpansionTile`, `LinearProgressIndicator`, `Divider`, `showDialog`, `showModalBottomSheet`, `Tooltip`, `ListTile` | 3 |
| `tool/design/publish_tokens.dart` | `design-tokens.json` igual ao tema | 1 |
| `tool/design/catalog_check.cjs` | Todo `Cnt*` público de `lib/core/widgets` tem história e imagem de referência | 2 |

Os três primeiros funcionam por inventário que só pode diminuir, como `tool/architecture/check.cjs`. Inventário inicial medido: 139 `fontSize:`, 13 durações distintas, 191 botões do Material, 45 campos de texto soltos, 80 `Divider`, 8 `LinearProgressIndicator`, 277 `Icon(` com 16 tamanhos. Todos terminam em zero na onda 9.

## 10. Como o sistema evolui depois

| Tema | Regra |
|---|---|
| Componente novo | Entra em `core` quando duas telas precisam dele. Antes disso, vive na feature. A proposta traz anatomia, estados, tokens e a história do catálogo |
| Variante nova | Só com uso real em tela. Variante sem uso por duas versões é removida |
| Token novo | Só quando nenhum existente descreve o papel. Um valor usado uma vez não vira token: vira constante do componente, com nome |
| Mudança de valor de token | PR próprio, com as imagens alteradas e o verificador de paleta verde |
| Retirada | Marca-se `@Deprecated` com o substituto, mantém-se por uma onda e remove-se |
| Nome | `Cnt` mais o substantivo em inglês, como hoje. Variante é enumeração, não construtor com outro nome, a não ser os atalhos de `CntButton` |
| Documento | `docs/arquitetura-e-design.md` aponta para [tokens.md](tokens.md), [componentes.md](componentes.md) e [graficos.md](graficos.md), com cópia em `docs/design-system/`, que passa a ser a única quando esta mudança for arquivada |
| Quem decide | Mudança de direção (cor, fonte, forma) é do responsável. Mudança dentro da direção é de quem implementa, com imagem de referência |

## 11. Como saber que deu certo

Medidas antes da onda 1 e depois da onda 9.

| Medida | Antes | Alvo |
|---|---|---|
| Valores escritos à mão em `features` (fonte, raio, duração, espaço fora da escala) | 139 + ~40 + 13 + ~60 | 0 |
| Widgets do Material chamados direto em `features` | cerca de 330 | 0 |
| Padrões repetidos feitos à mão | cerca de 40 | 0 |
| Componentes compartilhados com história e imagem | 0 com imagem | todos |
| Pares de cor abaixo do contraste | não medido | 0 |
| Pares de cores de classe abaixo do limite de distinção (normal ou daltonismo) | 5 no escuro, 4 no claro | 0 |
| Quadros por segundo nas cinco telas principais, Web | medir | sem queda |
| Tamanho do pacote Web, medido com gzip | medir | até +150 KB com gzip |
| Tempo para montar uma tela nova com os componentes | — | sem nenhum widget de apresentação local |
| Reconhecimento | — | Em teste com cinco pessoas, a captura sem logotipo é atribuída ao produto por quatro |
