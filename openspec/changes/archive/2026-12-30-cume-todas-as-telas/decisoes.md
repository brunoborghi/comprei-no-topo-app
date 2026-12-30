# Decisões do responsável

Tudo o que o levantamento não pôde decidir sozinho: medida que nenhuma referência define, mudança em override de Categoria A e especificação que contradiz o código. Cada inventário traz as opções completas. Aqui estão reunidas, com a recomendação e as tarefas que ficam paradas sem a resposta.

O responsável respondeu a todas as decisões das seções 1 a 4 em 29/12/2026, e a coluna "Resposta" registra a escolha. Em 34 das 35 a resposta é a recomendação; a exceção é M-13. Nenhuma tarefa fica parada por decisão destas seções.

## 1. Gerais (valem para todas as telas)

| # | Pergunta | Opções | Recomendação | Trava | Resposta |
|---|---|---|---|---|---|
| G-01 | Como as telas refluem em telas grandes? | a) Pela largura da área, com largura mínima por item. b) Faixa nova em `CntBreakpoint`, com um número seu | a. Não pede número novo e acerta com painel aberto ou barra recolhida | Nada: o plano segue a | a |
| G-02 | Faixa de indicadores em tela larga: quatro itens ficam com 561 px cada em 2560 | a) Dividir a largura toda, como hoje. b) Máximo por item, alinhados à esquerda: qual número? c) Valor principal e indicadores na mesma linha, como na prancha da Visão geral, e b dentro dos cards | c. Para b, a sugestão é reusar 392, o máximo da coluna lateral, em vez de criar medida | 1.4, e o uso nas ondas 2, 3, 6, 7, 11 e 12 | c, com máximo de 392 por item nos cards |
| G-03 | Gráfico em área muito larga | a) Altura de hoje (320), e o gráfico nunca fica sozinho: divide a linha com o vizinho. b) Degrau novo de altura, com largura e altura dadas por você | a. b só para o gráfico principal da tela, depois de ver a história em 2560 | Nada: o plano segue a | a |
| G-04 | Valores ocultos: mostrar a estrutura com máscaras onde hoje há uma frase ou o bloco some? Vale para Pendências, Raio-X (checklist, nota, IA e movimentações), conferência e stocks em Proventos, Independência e Imposto. A máscara é Categoria A | a) Sim, como `padroes.md` 2. b) Manter como está. c) Manter e só acrescentar "Mostrar valores" onde falta | a. Nenhum desses blocos escreve dinheiro sem máscara | 2.6, 4.3, 6.4, 11.4, 12.5 | a |
| G-05 | Telas inteiras ganham imagem de referência? | a) Não: teste de montagem nas seis larguras. b) Sim, em 390 e 2560 | a. A imagem de tela muda a cada ajuste, e o CI não tolera um pixel | Nada: o plano segue a | a |
| G-06 | Como o app sabe que está sem conexão? | a) Pelas falhas de rede que já recebe. b) Pacote novo de conectividade. c) Não fazer agora | a. Sem dependência nova. Só percebe a queda na consulta seguinte | 1.7 | a |
| G-07 | O "Registrar" do cabeçalho conta como o único violeta cheio da dobra? | a) Conta: nenhuma tela tem outro botão sólido. b) Não conta: a página pode ter um | b. O cabeçalho é moldura | Critério de revisão de todas as ondas | b |
| G-08 | Token `contentMax` | a) Remover do tema e do contrato. b) Manter publicado, sem uso | a, com versão maior do contrato | 16.2 | a |
| G-09 | PDF do imposto e dois tempos que não são movimento | a) Isentar no verificador, com o motivo. b) Levar para o tema | a | 1.10 | a |
| G-10 | Busca do mercado: 350 ou 300 ms | a) 300, como `CntMotion.debounce`. b) Manter e isentar | a. Pode aumentar um pouco as consultas | 1.10 | a (300 ms) |
| G-11 | Barra de comandos no catálogo, e o verificador lê `lib/app` | a) Sim. b) Só a história. c) Fica fora | a | 1.9 | a |
| G-12 | Remover o protótipo da direção (`direcao_cume*.dart`), refazendo a página "Primeira dobra" com os componentes do produto | a) Sim. b) Manter | a. Zera 40 dos 67 literais | 1.10 | a |
| G-13 | Remover as duas telas técnicas sem rota (`foundation_overview_page.dart`, `section_placeholder_page.dart`) | a) Remover. b) Manter | a | 15.6 | a |

## 2. Vocabulário (um nome por coisa)

| # | Pergunta | Opções | Recomendação | Trava | Resposta |
|---|---|---|---|---|---|
| V-01 | Dinheiro ainda não pago aparece como "A receber", "Anunciado" e "Previsto" | a) "A receber". b) "Previsto". c) Manter os três | a, que é o termo de `CntTerm`. Pede `MODIFIED` em `dividends-and-ledger` | 6.6 | a ("A receber") |
| V-02 | Distância até a meta: "desvio", "diferença" e "distância" | a) "Desvio da meta". b) "Diferença da meta". c) "Distância da meta" | a, o nome da prancha e de `telas.md` | 7.5 | a ("Desvio da meta") |
| V-03 | Esconder valores | a) "Ocultar valores". b) "Modo de privacidade" | a. "Privacidade" continua na busca | 1.6, 14.3, 15.4 | a ("Ocultar valores") |
| V-04 | Queda | "Do topo" ou "Do pico". "Queda máxima" ou "Drawdown máximo" | "Do topo" e "Queda máxima", com ajuda própria para a conta mensal | 1.6, 3.5 | "Do topo" e "Queda máxima" |
| V-05 | Nome da tela `/fire` | a) "Independência financeira" na moldura e na navegação. b) "Simulador FIRE" | a | 11.5 | a |
| V-06 | Título da tela de imposto | a) A moldura mostra "Imposto de 2026". b) Os dois, como hoje. c) O da página vira título de seção | c | 12.6 | c |
| V-07 | Botão "Escolher período" abre "Histórico da carteira" | a) Botão "Histórico e exportação". b) O painel vira "Escolher período". c) Manter | a | 6.6 | a |
| V-08 | Nomes das fontes técnicas (`dump`, `dadosdemercado_api`, `bcb_public`) | Texto seu | "Cópia local", "Dados de Mercado" e "Banco Central e Tesouro Nacional", se correspondem à origem real | 9.4 | Os três nomes recomendados |
| V-09 | Campo ausente: a especificação e `padroes.md` 4.1 pedem travessão, e o código escreve "N/D" | a) Travessão em todo lugar. b) Manter "N/D" e mudar a regra | a | 1.5, 4.5, 10.3 | a (travessão) |

## 3. Categoria A (override protegido: sem resposta, não se mexe)

| # | Superfície | Pergunta | Opções | Recomendação | Trava | Resposta |
|---|---|---|---|---|---|---|
| M-01 | Moldura (`app_shell*`) | Corrigir a margem do cabeçalho, que difere da página em parte das larguras até 1439 (TM-21), e trocar o divisor pelo componente (TM-22). Não muda o desenho | a) Corrigir. b) Não tocar | a | 15.1 | a |
| M-02 | Tabela de Meus ativos | Os três cards ficam acima da Tabela, e a prancha vai direto à barra | a) Manter. b) Reduzir a uma linha com o valor. c) Omitir | b | 3.6 | b |
| M-03 | Painel ao lado da Tabela | 480 fixo acima de 1440 | a) Manter, como `lentes.md`. b) Crescer com a janela: qual medida? | a. A Tabela fica com a sobra | 3.6 | a |
| M-04 | Mercado, primeira dobra no computador | A cotação vem depois das referências | a) Manter. b) Cotação, velas e carteira primeiro. c) Só "Brasil no exterior" desce | c. Sobe o gráfico cerca de 170 px e preserva a faixa de índices | 8.5 | c |
| M-05 | Velas | Altura em telas grandes (hoje 460 e 540) | a) Manter. b) Acompanhar a altura da janela, com mínimo de 460: qual o máximo? | b | 8.5 | b, sem máximo em px: a altura é o que sobra da janela, com mínimo de 460 |
| M-06 | Velas | Roda do mouse | a) Amplia, como hoje. b) Rola a página, e Ctrl com a roda amplia. c) Amplia só em tela cheia | b, no Mercado e no Raio-X | 8.6 | b |
| M-07 | Mercado | O que é "tela cheia" | a) O miolo da página. b) Cobre também a moldura | b | 8.6 | b |
| M-08 | Independência financeira | Trocar o andaime próprio por `CntPageScaffold` (EX-19). A tela "abre com a resposta" | a) Trocar, mantendo a ordem dos blocos. b) Só acertar a margem e refluir | b. Menor risco, mesmo resultado em largura | 11.2 | b |
| M-09 | Travessia | Crescer além dos limites em tela larga | a) Só esticar. b) Mais colunas em Topos, com o mínimo de 300 que já existe. c) Redesenhar gráfico e palco | b | 13.2 | b |
| M-10 | Travessia | Abas presas ao topo, com o cabeçalho do número abaixo delas | a) Prender. b) Manter e registrar a exceção em `padroes.md` 1.3 | a | 13.4 | a |
| M-11 | Entrada | Nome do produto em `display` e proporção das colunas em 2560 | a) Manter. b) Trocar os papéis do nome e da frase. c) Mudar também a proporção | a, registrando a exceção: o logotipo já faz o papel do nome | 14.2 | a |
| M-12 | Visão geral | Blocos em pares em tela grande. A ordem por visão é protegida | a) Uma coluna. b) Pares entre gráficos vizinhos, na ordem de hoje, quando cada card tem 720 de área. c) Grade livre | b. 720 é o limiar que `CntChartTheme` já usa | 2.3 | b |
| M-13 | Meus ativos, "Por classe" | Fechadas hoje, abertas na prancha | a) Fechadas. b) Todas abertas. c) Só a maior | a | 3.6 | b (todas abertas; difere da recomendação) |

## 4. Especificação que contradiz o código

O código segue uma decisão posterior. A recomendação é sempre corrigir a especificação. Com o "sim", o delta `MODIFIED` entra nesta mudança antes do arquivamento (tarefa 16.6).

| # | Capacidade | Requisito | Divergência |
|---|---|---|---|
| E-01 | `risk-and-cerrado` | "Selic de referência e aporte mascarado" | Manda mostrar Selic ou CDI. A tela não mostra, e um teste confere que não aparece |
| E-02 | `risk-and-cerrado` | "Leitura em palavras sob privacidade" | Manda esconder "Diversificada" com valores ocultos. O código e `flutter-overrides.md` mantêm à vista |
| E-03 | `live-market-and-news-focus` | "Carteira filtrável no Mercado ao Vivo" | Pede só código e variação. A lista mostra o preço |
| E-04 | `assets-and-custom-curves` | Requisitos do painel do Raio-X | Painel de 460 px, percentuais mascarados e abas antigas |
| E-05 | `portfolio-overview` | "Indicadores com sinais opostos" e "Evolução Patrimonial sem o botão Recalcular" | Percentuais ocultos e abas Patrimônio e Retorno, que não existem mais |

**Resposta (29/12/2026):** corrigir a especificação nos cinco, E-01 a E-05. Os deltas `MODIFIED` entram na tarefa 16.6.

### Ordem com as mudanças abertas

A onda 2 divide arquivos com `patrimonio-diario` e `pendencias-da-carteira`. **Resposta (29/12/2026):** as duas mudanças abertas entram na `main` primeiro, e a onda 2 começa depois.

## 5. Por área

Decisões que só afetam uma tela. A numeração é a do inventário da área.

| Área | Decisões | Onde |
|---|---|---|
| Visão geral e Pendências | Coluna lateral até 392, cartões de Pendências um por linha, vazio centralizado | [visao-geral.md](inventario/visao-geral.md), 2, 5 e 7 |
| Meus ativos e Raio-X | Teto de 960 do Raio-X, papel `hero` do valor, colunas do detalhe em tela larga | [ativos-e-raio-x.md](inventario/ativos-e-raio-x.md), D3, D4 e D8 |
| Proventos e Extrato | Valor principal no Extrato, colunas novas da tabela, lugar da conferência, lista de Situação e Origem, mês preso | [proventos-e-extrato.md](inventario/proventos-e-extrato.md), D2 a D4, D6 e D9 |
| Risco e metas | O que abre a aba Risco, par da Correlação, soma das metas presa, revisão técnica, texto "Metas salvas", escala do medidor, indicadores sem dado | [risco-e-metas.md](inventario/risco-e-metas.md), D1, D2, D4, D6, D7, D9 e D10 |
| Mercado e Panorama | Teto de OHLCV e referências, 8 + 4 no Panorama, Resumo do dia que some | [mercado-e-panorama.md](inventario/mercado-e-panorama.md), D3, D6 e D8 |
| Explorar, Independência e Imposto | Formulário de alerta, resposta visível no celular, larguras mínimas de refluxo, campo de hora, vazio do comparador | [explorar-fire-e-ir.md](inventario/explorar-fire-e-ir.md), D4, D5, D7, D9 e D10 |
| Travessia, entrada e moldura | Painel em 960, diálogo de Arquivos como token | [travessia-entrada-e-moldura.md](inventario/travessia-entrada-e-moldura.md), D-02 e D-04 |
| Design system | Coluna lateral, painel acima de 960, "Importação concluída" | [design-system.md](inventario/design-system.md), 3, 7 e 11 |

**Resposta (29/12/2026):** as decisões por área seguem a recomendação escrita em cada inventário. Onde a decisão pede um número que nenhuma referência define, a tarefa fica de fora e a onda anota a pergunta.

## 6. Respostas de 30/12/2026 (depois das ondas 1 a 15)

As ondas 1 a 15 entraram na `main` pelo PR 110 em 30/12/2026. As perguntas abaixo saíram de `achados/README.md`. O responsável respondeu por questionário.

| # | Pergunta | Resposta |
|---|---|---|
| R-01 | O que vem depois das ondas | PR de fundamentos (onda 15b) só com o que fecha tarefa aberta, mais o travessão no lugar de "N/D" e a hora do dado antigo. Depois a onda 16 |
| R-02 | Defeitos antigos a corrigir na onda 15b, cada um com teste | "Salvando…" preso em Produtos sem código; projeção e Magic Number fora do `build`; um aviso só quando falta conexão e a leitura falha; gráfico da Independência sem ano e sem meta com valores ocultos |
| R-03 | Textos | "Metas salvas"; "neste aparelho"; "Ativo" no menu Ordenar; "Data-com" no filtro do calendário |
| R-04 | Boas-vindas com movimento reduzido | Não mostrar, como era antes da onda 14 |
| R-05 | "Distância do topo" em Meus ativos, 1440 | Fica abaixo do saldo. É exceção a G-02, a registrar em `padroes.md` (16.4) |
| R-06 | Casas de DY e valor de mercado no Explorar | Duas em tudo: lista, fundos, filtros e comparador. A pergunta dizia "como antes", mas antes da onda 10 só o comparador usava duas. Refeita com o fato certo, a resposta foi manter duas nos quatro lugares |
| R-07 | Largura mínima das colunas do detalhe da posição (D8) | 392 (`CntStatStrip.itemMax`) no painel de Meus ativos e no Raio-X |
| R-08 | Campo da barra de comandos | Volta ao campo liso, pela variante sem borda de `CntSearchField` (TM-25) |
| R-09 | Altura mínima das velas no Mercado | 540 com RSI ou MACD, 460 sem (M-05) |
| R-10 | Imposto de Renda com valores ocultos | Fica como a onda 12 deixou: detalhe e avisos ocultos, copiar desligado |
| R-11 | Metas por classe em Risco e metas | Barra e legenda param em 392. O espaço que sobra em 1440 vai para `pendencias.md` (16.4) |

| R-12 | Aviso sem conexão na Independência | Igual às outras telas: aviso único com a hora da carteira. A frase própria sai |
| R-13 | Projeção da Independência com valores ocultos | Usa `CntFireProjectionChart` com `isMasked`, com a escala partindo do zero. O desenho próprio da tela sai |
| R-14 | Frase de leitura da Correlação com célula em foco | Quadro flutuante ao lado da célula, como a onda 15b fez |
| R-15 | Escala da projeção com valores ocultos | Não parte do zero. Do zero, a altura da curva e a porcentagem alcançada, que segue visível, permitiam estimar o ano da chegada. Corrige R-13 nesse ponto |
| R-16 | Quadros da Visão geral em 2560, cerca do dobro do trabalho | Investigar agora, antes de fechar a onda 16 |
| R-17 | Textos que ainda contrariam decisões | Corrigir antes de arquivar: "A receber" em tudo (V-01), "Desvio" no gráfico (V-02) e "neste aparelho" em Arquivos |
| R-18 | Comportamentos que não cumprem decisão | Corrigir antes de arquivar: preço longo na lista do Mercado (ME-09), histórico de rentabilidade visível em Pendências com valores ocultos, ações das notas no rodapé preso (RI-18) |
| R-19 | Sobras de espaço em 2560 vistas nas capturas | Tratar agora, antes de arquivar, com uma pergunta por decisão |
| R-20 | Visão geral em 2560: "Renda passiva" e "Risco" pela metade | Lado a lado em 2560. Em Fundamentos, "Risco" sobe para depois de "Renda passiva", também em 1440 |
| R-21 | Cards mais baixos que o vizinho | Versão mínima: só Volatilidade (empilha, como em 1440) e "Proventos por classe". Nenhum número novo |
| R-22 | Vazio ao lado da composição | Imposto: itens em uma coluna e o gráfico já aberto. Independência: "Renda da carteira" embaixo de "Resultado", também em 1440 |
| R-23 | Nome longe do valor em listas | Imposto em duas colunas de registros; Explorar com todas as colunas crescendo juntas; Travessia com a linha até 680 e a data perto do título |
| R-24 | Mensagem de falha da tela | No meio, com título grande, quando a falha é tudo o que há na tela. Travessia e Imposto seguem no alto |
| R-25 | Cartões de índice do Mercado em 2560 | Ocupam a linha toda com cinco ou mais. Exceção a G-02 |
| R-26 | Último item sozinho na linha | Só o Magic Number, de 4 + 1 para 3 + 2. O Raio-X fica |
| R-27 | Título do Focus e formulário de alerta | Só o título do Focus, com a frase de instrução como subtítulo. Alertas, textos da IA e Administração ficam |
| R-28 | Par "Renda passiva" e "Risco" em 1920, com cards estreitos | Lado a lado só quando os dois cabem inteiros, com os nomes completos e a ação na linha do título. A medida sai do conteúdo |
| R-29 | Proventos em 2560 depois de R-21: vazio maior sob "Proventos mensais" e meses sem nome | Desfazer em Proventos. A tela volta ao arranjo anterior |
| R-30 | Título grande nas falhas de Proventos, Extrato e Risco | Extrato e Risco sim. Proventos fica, porque as abas continuam à vista |
| R-31 | Redundâncias de "A receber" | Sai a legenda repetida da Visão geral e sai a variante duplicada do selo |
| R-32 | Desperdícios de pintura no núcleo (seta da linha de tabela; camada por seção com coluna lateral) | Tratar na mudança `cume-movimento`. Aqui ficam em `pendencias.md` |
| R-33 | Escolhas na edição das notas (dois grupos no rodapé; "Redefinir" e "Salvo" no cabeçalho; "Cancelar edição" desabilitado no envio) | Aceitas como estão |
| R-34 | Par "Renda passiva" e "Risco": um mínimo por visão (840 em Fundamentos, 1.072 na Técnica), escolhido na frente 16-l | Mantido. Respondido em 30/12/2026, depois do arquivamento |

O que `achados/README.md` lista e não está aqui continua sem resposta e não muda.
