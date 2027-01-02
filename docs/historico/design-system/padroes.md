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

**Largura escolhida pela pessoa.** No modo Organizar um bloco ocupa terço (4), meia (6), dois terços (8) ou a largura inteira (12), entre as que ele aceita. Terço e dois terços valem a partir de 1200; de 768 a 1199 viram meia e inteira. Abaixo de 768 tudo é inteiro. A largura escolhida vale exatamente, e a sobra da linha fica vazia. Só os blocos na largura padrão crescem para fechar 12, e um bloco que não cabe na menor largura dele desce. As divisões acima continuam sendo as do padrão.

**Largura total e refluxo.** O conteúdo ocupa a área entre as margens em qualquer largura. O que cresce é o número de colunas, e não a folga:

- Blocos entram em `CntFlowGrid`, com a largura mínima em que cada um ainda se lê. A conta usa a área, e não a janela: acerta com a barra recolhida ou um painel aberto.
- Indicadores param em 392 cada (`CntStatStrip.itemMax`) e ficam à esquerda. Na primeira dobra, dividem a linha com o valor principal quando cabem.
- Aviso, ajuda, nota e frase de abertura usam a largura toda da área. Não envolva `CntNotice` nem texto de apoio em `CntReadingWidth`.
- Leitura longa, de vários parágrafos, para em 680 (`readingMax`), com `CntReadingWidth`: análise da IA, carta, tese e resumo de notícia. Lista de caminhos, linha de marco e formulário de coluna única também.
- Mudar de coluna não perde o que foi escrito, aberto ou rolado.

Não há largura máxima de página nem outro modo: a largura total é o único comportamento de `CntPageScaffold`. Cada tela é conferida em 390, 768, 1200, 1440, 1920 e 2560 com `test/support/cume_widths.dart`.

### 1.2 Hierarquia da primeira dobra

1. Aviso que pede ação, se houver (`CntBanner`), e as abas da página.
2. A frase de abertura (`CntLeadLine`), quando há o que dizer.
3. Valor principal, sem card (`hero`).
4. Indicadores de apoio (`CntStatStrip`) e, logo depois, os caminhos (`CntPathList`), quando há.
5. Busca e filtros.
6. O gráfico ou a lista que explica o valor.

Só o item 3 usa a fonte de display em número. Só um elemento da dobra é violeta cheio.

### 1.3 Cabeçalho da página

O título da tela fica no cabeçalho da moldura, em `pageTitle`, com o subtítulo em `caption` só no computador. Abas da página (`CntUnderlineTabs`) ficam logo abaixo, presas ao topo ao rolar, sobre `canvas`, com divisor que aparece quando há conteúdo por baixo. Controles da página (período, ano) ficam à direita das abas no computador e abaixo delas no celular.

O que se confere e confirma durante uma edição longa pode ficar preso ao pé da página, em `footer` de `CntPageScaffold`. Hoje só a edição das metas usa.

### 1.4 Densidade

Confortável é o padrão. Compacta reduz preenchimento e altura de linha (tokens, seção 6) e não muda tamanho de título nem de valor. Toda história do catálogo é conferida nas duas.

### 1.5 Exceções aprovadas

Desvios das regras deste documento ou da prancha, aprovados pelo responsável na mudança `cume-todas-as-telas`. Os códigos são os de [decisoes.md](../../../openspec/changes/archive/2026-12-30-cume-todas-as-telas/decisoes.md). Uma tela nova segue a regra, e não a exceção.

| Tela | Exceção | Por quê | Decisão |
|---|---|---|---|
| Meus ativos | Em 1440, "Distância do topo" fica abaixo do saldo. Em 1200, 1920 e 2560 fica ao lado | Exceção a G-02 (indicadores ao lado do valor principal). Vem dos mínimos de cada bloco: 480 e 340 | R-05 |
| Entrada | O nome do produto fica em `sectionTitle`, e a frase, em `display`. As colunas mantêm a proporção em 2560 | A prancha pede o nome em `display`. O logotipo já faz o papel do nome | M-11 |
| Detalhe da posição | Colunas de 392 no mínimo (`CntStatStrip.itemMax`), no painel de Meus ativos e no Raio-X. No resto do sistema, 392 é o máximo de um indicador | A mesma posição se lê igual nos dois lugares | R-07 |
| Mercado | As velas têm no mínimo 540 com RSI ou MACD e 460 sem. Não há máximo: crescem com a janela | Os painéis dos indicadores abrem abaixo das velas e dividem a altura | R-09, M-05 |
| Risco e metas | A barra e a legenda das metas param em 392. Onde a tabela não chega a 860, como em 1440, sobra espaço à direita | Em coluna larga, o valor fica longe do nome da classe | R-11 |
| Independência | Com valores ocultos, a escala da projeção não parte do zero | Do zero, a altura da curva e a porcentagem alcançada permitem estimar o ano da chegada | R-15 |
| Imposto de Renda | Com valores ocultos, somem também o detalhe de cada registro e os avisos do mês, e copiar fica desligado | São textos livres da API e podem trazer valores | R-10 |
| Mercado | Com cinco ou mais, os cartões de índice ocupam a linha toda: cerca de 442 cada em 2560, acima dos 392 de G-02. Com menos de cinco, valem os 392 | Os cartões têm fundo próprio, e a falha à direita parecia um cartão faltando | R-25 |
| Mercado e Raio-X | A roda do mouse sobre as velas rola a página. Com Ctrl ou Cmd, amplia | A página não fica presa no gráfico | M-06 |

## 2. Estados

Toda região com dado remoto tem cinco estados desenhados. Nenhum é deixado como texto solto.

| Estado | O que o usuário vê | Componente | Regra |
|---|---|---|---|
| Carregando pela primeira vez | A forma do que vem | Esqueleto | Depois de 300 ms, por no mínimo 400 ms |
| Atualizando | O dado anterior e um sinal discreto | `CntRefreshMark`, `CntTopProgress` | O conteúdo não some |
| Vazio | Por que está vazio e o que fazer | `CntEmptyState` | Tipo certo: primeiro uso, filtro, concluído, indisponível |
| Falha | O que não deu certo e como tentar | `CntLoadFailure` | Sempre com "Tentar de novo" |
| Dado antigo | O dado e de quando ele é | `CntNotice` de aviso, `CntFreshness`. Na carteira, `PortfolioReadNotice` | O valor nunca aparece como atual |
| Parcial | O que falta | `CntBanner` ou `CntBadge` "Parcial". Falhou só uma parte, `CntLoadFailure` com `stale`, `title` e `staleNote` | Com o caminho para ver o que falta. O aviso cita a parte e não diz que o resto está desatualizado |
| Valores ocultos | A estrutura sem os números | Máscara | A tela não muda de tamanho |
| Sem conexão | Que está sem conexão e o que continua valendo | `CntOfflineNotice`, em `notice` de `CntPageScaffold` | Os dados em cache continuam visíveis. O aviso entra e sai sem mover o que está à vista |

**Valores ocultos.** Somem valores em dinheiro, quantidades e saldos. Continuam os percentuais, inclusive peso na carteira, resultado, desvio da meta e correlação, e também as barras de peso, os nomes, as datas e a forma dos gráficos de linha. A máscara protege o tamanho da posição, em dinheiro e quantidade. O resultado em percentual, junto com a cotação pública, permite calcular o preço médio: é uma decisão do responsável. O preço médio fica coberto onde aparece escrito e no trilho de `CntRangeBar`. A proporção que revela uma quantidade, como a do Magic Number, também some. Ocultar e mostrar não desloca nada: a máscara tem a largura do valor. A tela mostra a estrutura com máscaras, e não uma frase no lugar de tudo, a não ser onde o texto em si é o dado sensível ou onde se edita um valor.

Dois casos vão além de dinheiro e quantidade:

- **Texto livre da API que pode citar valores.** Some inteiro. No Imposto de Renda, o registro diz "Detalhes ocultos", os avisos do mês viram a contagem ("2 avisos neste mês. Mostre os valores para ler."), e copiar, editar e gerar arquivos ficam desligados até mostrar os valores.
- **Desenho que permite deduzir um valor ou um prazo.** A projeção da Independência mostra só a forma das curvas: sem meta, sem ano da chegada, sem frase do leitor de tela e com a escala fora do zero ([graficos.md](graficos.md) 3.8).

**Sem conexão.** O app não sonda a rede: `ConnectionMonitor` lê o resultado das consultas que já existem. Falha de rede liga o aviso, e a primeira resposta do servidor, mesmo de erro, desliga. Demora não conta. A tela que não usa `CntPageScaffold` põe o aviso num `CntNoticeSliver`.

**Um aviso só.** A tela da carteira usa `PortfolioReadNotice`. Sem conexão e com leitura falha, aparece um aviso, com uma nova tentativa: "Você está sem conexão" e "Exibindo os dados de 28/12/2026 14:02.". A hora é a da última leitura da carteira neste aparelho, e não a das cotações. Sem leitura falha, o aviso não traz a hora. Sem dado na tela, o aviso do topo sai, e a falha diz a causa.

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
| Percentual | Duas casas em variação, rentabilidade e, no Explorar, DY. Uma em peso e alocação | +2,14% · 18,5% |
| Pontos percentuais | "p.p.", com sinal | +5,8 p.p. |
| Quantidade | Sem casas para ações e cotas. Até oito para cripto, sem zeros à direita | 100 · 0,0425 |
| Múltiplo | Uma ou duas casas e "x" | 8,4x |
| Data curta | dd/mm ou "12 mar" | 12 mar |
| Data completa | dd/mm/aaaa | 12/03/2026 |
| Mês | Três letras minúsculas, ano com dois dígitos quando muda | mar · jan 26 |
| Hora | 24 horas | 14:02 |
| Tempo relativo | Até 59 min "Há 12 min". Até 23 h "Há 3 h". Depois, a data | Há 12 min |
| Sinal negativo | Sinal de menos tipográfico (−), não hífen | −0,82% |
| Sem dado | Travessão, nunca "N/D" nem "s/d". O leitor de tela diz "sem dado" | — |
| Não se aplica | "n/a" em `textTertiary` | n/a |
| Zero | "0,00", sem cor de ganho ou perda | 0,00% |

Todo número usa algarismos tabulares. Colunas de número alinham à direita e pela vírgula. `CntFormat` é o único lugar que formata. `CntAmount` e `CntDelta` chamam `CntFormat`.

### 4.2 Texto da interface

O vocabulário é o de `lib/core/copy/cnt_terms.dart`: o rótulo é o termo ou a sigla de mercado (DY, YoC, P/L, Volatilidade, Beta, VaR), e a descrição leiga fica na ajuda e na busca. Se o termo de mercado não corresponde ao cálculo, fica o descritivo. Regras de forma:

- Título é substantivo curto ("Valuation", "Compras", "Risco"), sem pergunta nem frase. Subtítulo só quando traz período, base ou fonte.
- A frase de abertura é da página, uma por tela, e aparece sempre: `CntLeadLine`, primeiro item de `lead`, com o texto de `lib/core/utils/cnt_leads.dart`. Sai dos dados que a tela já tem, descreve e nunca aconselha. Termina com ponto. Sem dado, a tela fica sem frase. Na carga, `CntLeadLine.waiting()` guarda a altura de uma linha. Em falha e carteira vazia, vale o estado da tela. Com valores ocultos, sai só o que é dinheiro ou quantidade, ou o que os revela. Título de bloco continua substantivo curto.
- Os caminhos (`CntPathList`) são até três, tirados dos dados da tela, com o texto de `lib/core/utils/cnt_paths.dart`. O texto só traz percentual, data, contagem e código. Sem dado, sem como abrir ou com o destino já à vista, o caminho não aparece. O bloco fica logo depois dos indicadores, em `CntReadingWidth`, em todas as telas. A exceção é o Mercado a partir de 1200 px: um `CntActionLink` ao lado da busca, para não tirar altura do gráfico. O que vem depois dele tem chave, para não perder o estado quando ele entra ou sai. Os próximos passos são só da Travessia.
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

**Exceções da Travessia.** Aprovadas em [direcao-visual.md, seção 6](../../../openspec/changes/archive/2026-12-29-travessia-1-motor-e-retrospectiva/direcao-visual.md), da mudança `travessia-1-motor-e-retrospectiva`, e mantidas pela decisão P-04 de `cume-movimento`. Com movimento reduzido, nenhuma anima.

| Exceção | Foge de | Onde |
|---|---|---|
| O ponto de hoje da Linha solta uma onda em laço | Princípio 4 | `CntJourneyChart` |
| O halo do ponto de hoje da escada da renda pulsa em laço | Princípio 4 | `CntIncomeStairs` |
| Ao trocar de aba, o conteúdo sobe `x3` e esmaece, em `slow` | "Conteúdo troca direto" (5.2) | `journey_content.dart` |
| Na Linha, os alfinetes caem em sequência, uma vez | "Sem escalonamento" (5.2). Só os alfinetes: as linhas aparecem juntas | `CntJourneyTimeline` |

A Travessia também tem cor própria: fundo violeta na página e no cabeçalho, e um palco em gradiente por aba. Ver [tokens, 3.5](tokens.md#35-travessia). Nenhuma outra tela usa fundo violeta nem gradiente.

Laço novo, ou conteúdo de aba que entra com movimento, só com decisão e uma linha nesta tabela.

**A entrada é guiada pela rolagem.** É o único lugar em que o movimento segue a rolagem da pessoa, por decisão de `entrada-travessia`. Nenhuma outra tela prende o conteúdo nem conta uma história ao rolar.

- Cada quadro é função da posição da rolagem e do ponteiro. Com os dois parados, nada se move e nenhum quadro é pedido: não há laço, revelação na abertura nem tempo próprio.
- Os painéis não têm transição. A opacidade e o deslocamento saem da mesma posição, e voltar a rolagem volta a cena.
- A faixa de paradas e as teclas levam a rolagem até a parada em `deliberate`, `standard`. Com movimento reduzido, saltam.
- Com movimento reduzido, o passo para, o painel troca sem deslocamento e o ponteiro não move o fundo. O caminhante ainda muda de pose com a parada: senta no vale e no acampamento, e comemora na Chegada. A cena segue a rolagem, porque é a pessoa que a move.
- O acesso não espera a história: "Entrar" fica no cabeçalho em toda a rolagem.

### 5.2 Coreografia

| Situação | Movimento | Duração e curva |
|---|---|---|
| Hover | Cor, em todo alvo | `instant` |
| Pressionar | Cor na hora. Escala 0,985 só em card e linha de lista; linha de tabela densa e botão só mudam de cor ([regra](componentes.md#quem-encolhe-ao-pressionar)) | Escala em `fast` |
| Foco | Anel aparece | `instant` |
| Trocar de aba | Indicador desliza. Conteúdo troca direto | `base`, `standard` |
| Abrir menu, tooltip, popover | Esmaece e cresce de 0,96, a partir do gatilho | `base`, `enter`. Sai em `fast` |
| Abrir painel lateral | Desliza da direita, véu esmaece | `slow`, `enter`. Sai em `base`, `exit` |
| Abrir folha inferior | Sobe. Acompanha o dedo ao arrastar | `slow`, `enter` |
| Abrir diálogo | Esmaece e cresce de 0,96 | `base`, `enter` |
| Passar de mês no calendário | A grade desliza de lado e acompanha o dedo ao arrastar | `base`, `standard` |
| Abrir sanfona | Altura e opacidade | `base`, `standard` |
| Recolher a barra lateral | Largura. Rótulos esmaecem antes de a largura fechar | `slow`, `standard` |
| Trocar de seção no menu | Barra do item ativo desliza. A página troca direto | `base` |
| Arrastar um bloco no modo Organizar | O bloco segue o ponteiro, com sombra. Os vizinhos abrem espaço e o destino tem contorno tracejado. Sem tremor nem laço. Com movimento reduzido, trocam direto | Vizinhos em `fast` |
| Aviso flutuante | Sobe 8 px e esmaece | `base`. Sai em `fast` |
| Valor muda | Algarismos rolam | `base`, `expressive` |
| Gráfico monta | Revelação única | `deliberate`, `enter` |
| Barra de progresso | Cresce do zero na montagem | `deliberate` |
| Lista carrega | Sem escalonamento. As linhas aparecem juntas |
| Página pushed (Raio-X no celular) | Transição padrão da plataforma, por `CntPageRoute`. Solta no meio do gesto de voltar do iPhone, segue o tempo da plataforma. Com movimento reduzido, vai direto para o lugar |
| Momento de destaque | Onda única do ponto de chegada | `ripple` |

Entre páginas do menu não há transição: a troca é imediata, como hoje, e o esqueleto cobre a espera.

### 5.3 Toque e vibração

`CntHaptics` continua sem efeito na Web. O uso é padronizado:

| Vibração | Quando |
|---|---|
| `selection` | Tocar uma linha ou um card. Trocar de aba, de chip, de ponto no gráfico, de passo no deslizante |
| `light` | Tocar um botão |
| `medium` | Concluir uma ação (registrar, salvar). Erguer um bloco no modo Organizar |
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
| Sair de uma camada para outra tela | `leaveTo` fecha painel, folha e página por cima antes de navegar. `context.go` sozinho deixa a camada sobre a tela nova |
| Alvo | 44 por 44 |
| Texto a 200% | Nada cortado. Linhas empilham. Valor principal com teto de 130% |
| Leitor de tela | Valor monetário num só nó. Gráfico com resumo e tabela. Ícone decorativo fora da árvore. Região viva para aviso, erro e espera |
| Movimento reduzido | Preferência do sistema ou do app. Chega também ao TradingView |
| Teclado | Tudo o que o mouse faz. Atalhos: `⌘K` ou `Ctrl K` busca, `Esc` fecha, setas em abas, menus, gráficos e listas de sugestão |
| Alternativa ao arraste | Tudo o que se arrasta também se faz no menu do bloco, com um toque por ação, e pelo teclado: Espaço ergue e solta, setas movem, `Esc` devolve. O leitor anuncia nome, posição e total a cada mudança (WCAG 2.5.7) |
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
| **Telas** | As composições de [telas.md](../../../openspec/changes/archive/2026-12-28-ds-cume/telas.md) com dados de `lib/shared/showcase/`, em 390, 768, 1200, 1440, 1920 e 2560. Cada área escreve no próprio arquivo de `lib/widgetbook/stories/screens/` |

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
| `tool/design/material_check.cjs` | Em `lib/features`, não entra novo `FilledButton`, `OutlinedButton`, `TextButton`, `IconButton`, `TextField`, `TextFormField`, `PopupMenuButton`, `ExpansionTile`, `LinearProgressIndicator`, `Divider`, `showDialog`, `showModalBottomSheet`, `Tooltip`, `ListTile`. Em todo o `lib`, não entra novo `MaterialPageRoute`: use `CntPageRoute`. Nem `DatePickerDialog`, `showDatePicker`, `CalendarDatePicker` e `showDateRangePicker`: use `showCntCalendar` | 3 |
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
| Documento | `docs/arquitetura/limites-e-dependencias.md` aponta para [tokens.md](tokens.md), [componentes.md](componentes.md) e [graficos.md](graficos.md), com cópia em `docs/design-system/`, que passa a ser a única quando esta mudança for arquivada |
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
