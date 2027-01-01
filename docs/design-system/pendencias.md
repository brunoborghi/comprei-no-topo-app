# Pendências do design system

As primeiras seções trazem o que a mudança `ds-cume` deixou aberto em 28/12/2026, com o que já fechou marcado. O que a mudança `cume-todas-as-telas` fechou e abriu está na [última seção](#cume-em-todas-as-telas-30122026). O motivo de cada decisão está em [tasks.md](../../openspec/changes/archive/2026-12-28-ds-cume/tasks.md), na seção "Desvios". Os números estão em [medidas.md](../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/medidas.md).

## Tarefas abertas

| Tarefa | O que falta | Por quê |
|---|---|---|
| 0.1 | Ver a Bricolage em Android e iOS reais | Nenhum aparelho disponível |
| 9.5 | Executar o [roteiro de acessibilidade](acessibilidade.md) com TalkBack e VoiceOver | O roteiro está pronto. Falta aparelho e pessoa |
| 9.6 | Medir quadros num Android intermediário | A parte da Web está medida |
| 9.7 | Áreas seguras, folhas, teclado aberto, gestos e vibração em Android e iOS | Nenhum aparelho disponível |
| 9.9 | Teste de reconhecimento com cinco pessoas ([padroes.md](padroes.md) 11) | Precisa de pessoas |
| 9.10 | Arquivar a mudança | Só depois do merge |

## Ao arquivar

- `ux-experiencia-clara` e `ds-cume` faziam a mesma troca de temas. A `ds-cume` foi arquivada antes, e a `ux-experiencia-clara` perdeu essa parte do delta ao ser arquivada em 29/12/2026.
- Os originais de `tokens.md`, `componentes.md`, `graficos.md`, `padroes.md` e `acessibilidade.md` continuam na pasta da mudança. Até o arquivamento, uma correção vale nos dois lugares.
- Os endereços desta pasta para `openspec/changes/archive/2026-12-28-ds-cume/` mudam com o arquivamento.

## Defeitos e alvos não atingidos

| Item | Situação |
|---|---|
| Peso do pacote Web | +255 KB com gzip, contra o alvo de +150 KB. A fonte soma 134 KB e o código, 112 KB. Decidir se o alvo muda ou o que sai |
| Velas com leitor de tela ligado, na Web | O ponteiro não chega ao gráfico: cursor e etiquetas dos alfinetes não respondem ao mouse. Visto no Chrome |
| Roda do mouse sobre as velas, no painel | Fechado (M-06): a roda rola a página, e Ctrl ou Cmd com a roda amplia, no Mercado e no Raio-X |
| Velas na entrada do painel da Tabela | A área do gráfico fica vazia enquanto o painel desliza e só aparece perto do fim, em cerca de 320 ms |
| Abertura do Raio-X | O maior quadro foi de 61 a 65 ms para 109 a 150 ms |
| Proventos | Um quadro de 40 a 46 ms por passada, quando um bloco entra na tela pela primeira vez |
| Lista de Meus ativos por classe | Fechado (onda 3): "% da carteira" é uma coluna própria |
| Resultados em 10 anos | Fechado (15b.2): os seis quadros usam uma casa |
| Carteira do Mercado | Fechado (ME-09): a coluna vai de 320 a 392, e o preço longo sai do tamanho dos vizinhos. O nome cede o espaço (`achados/onda-16-g.md`) |
| Título do Mercado | Fechado no código (onda 8): o título usa o nome, e não o símbolo da fonte. Falta conferir com a API real |
| Raio-X de ação dos EUA | Fechado no cabeçalho (4.5). `PortfolioAssetEntity.pricingLabel` ainda termina sempre em "BRL" |
| Proventos com valores ocultos | Fechado (onda 6): "Proventos de stocks" fica na tela, com os valores mascarados |

## Backend e contrato

**Campos que a API tem e o app não lê**

- ~~Fundamentos por posição (`/api/v1/portfolio/fundamentals`) na Tabela~~: fechado na onda 5 de `brapi-fundamentos`, com P/L, P/VP, DY e ROE. Continuam fora: os mesmos números em Maiores posições, e a marca de divergente nas colunas, que essa rota ainda não manda.
- ~~EV/EBITDA e vacância no Raio-X~~: fechado na onda 5 de `brapi-fundamentos`, com o ROIC, por `/api/v1/market/fundamentals/{ticker}`. O FFO Yield só aparece quando a API o manda, e a fonte principal não o tem.
- O checklist do Raio-X ainda usa o DY da posição ou do perfil, e não o da leitura do ativo.
- Situação, período e publicação de cada indicador (`OfficialIndicators`). `CntProvenance` espera por eles. O único valor visto em `status` é "calculated": falta a lista da API.

**Campos que a API não entrega**

- Zero no lugar de ausente: receita, lucro e fluxos dos demonstrativos são declarados como não anuláveis. O app já distingue os dois quando o campo vem nulo.
- Os anos de `annualDps5y` e a separação do que é previsto.
- O período do lucro por ação. Sem ele, `CntPayoutBar` não entra.
- O período da minissérie do perfil.
- Vencimento, valor na curva e valor a mercado de renda fixa e Tesouro.
- Variação do dia da carteira, diferença pronta para o CDI e variação por posição no mês e em 12 meses.
- Volatilidade do CDI e do Ibovespa, e tempo de recuperação da drawdown máximo.
- Curvas de juros de uma semana e de um mês atrás, e a meta de inflação.
- Sinal de entrada e saída e intervalo de datas no Extrato.
- Resultado da venda antes de registrar.
- Fórmula dos indicadores que chegam prontos, para o "Como calculamos".
- Campos de perfil para visão, Tabela, leitura dos gráficos e "Tom descontraído", hoje guardados só no aparelho. Tema "Sistema" e idade do investidor também não existem.

## Decisões do planejador que o responsável ainda não reviu

**Leitura e visões**

- Raio-X: preço-teto com um método só; drawdown máximo sobre o retorno acumulado, e não sobre o saldo; saída das barras de cinco anos e da telha de crescimento; "Ver no Mercado"; nome "Checklist fundamentalista".
- Visão geral: patrimônio e rentabilidade em blocos separados; metas ao lado da alocação; mercado na coluna lateral a partir de 1200 px; o indicador vira "retorno do mês" em Fundamentos com "Tudo".
- Volatilidade anual, de 12 a 36 meses, no gráfico de risco e retorno.
- Frase da contribuição sobre a soma dos ganhos, e não sobre o saldo.
- Nem todo gráfico tem frase, mesmo com a leitura ligada: barras, rosca, cascata, mapa e faixas têm só o resumo para leitor de tela.
- Mapa de posições como segunda visão a partir de 1040 px, sem o teste de compreensão.

**Tabela**

- Lista única, sem "Por classe". Coluna "Recente" no lugar de "30 dias".
- O painel não segue as setas: Enter troca o ativo. Com a barra lateral aberta em 1440 px, sobram três colunas.
- Rodapé com média ponderada só em hoje, DY e YoC. P/L, P/VP e ROE não têm total.
- Os títulos que ordenam são paradas de teclado à parte.

**Telas**

- Registro em diálogo, com o resumo ao lado a partir de 936 px.
- Imposto de Renda: cascata até a base de cálculo, uma por modalidade; selos extras dos meses; critérios de "feito". Valores ocultos: decidido em R-10 ([padroes.md](padroes.md) 1.5).
- Explorar: sem mapa de calor; barra do alerta pela faixa de 52 semanas; excluir alerta pede confirmação.
- Extrato: total só quando os registros são do mesmo tipo; subtotal do mês inteiro no cabeçalho.
- Risco: medidor de concentração de 0 a 10.000, nas faixas 1.500 e 2.500.
- Independência: a projeção roda ao soltar o deslizante; o momento só vale com meta confirmada.
- Mercado: tela cheia só na faixa de controles; preço em reais sem "R$" no cabeçalho.
- Meus ativos: maior alta e maior queda em duas linhas no cartão do pregão.

**Componentes e gráficos**

- Tooltip dos gráficos só com ponteiro. Alerta da barra lateral como ponto, com o número no texto de ajuda.
- Sem crescimento no ano em andamento. Média mensal dividida por doze.
- Padrão de área por classe só em alto contraste.
- Imagem de referência só nos dois temas, na densidade confortável.
- Cards dentro do painel ficam mais escuros que ele, no escuro. Visto na conferência e mantido.
- `CntChartItems` e `ChartCellBoard` seguem separados: uma é lista, a outra é grade.
- O cartão principal da tela não tem o realce de topo que a assinatura previa.
- Prazos, datas da Independência e notas do extrato continuam cobertos com valores ocultos. As pendências da carteira passaram a mostrar a estrutura e, desde a onda 16, o histórico de rentabilidade, que só traz percentuais, datas e contagens.
- Textos novos de ajuda para EV/EBITDA, valor de mercado e rendimento do FFO.
- A origem dos fundamentos é dita por bloco, e não por indicador. O requisito da mudança foi ajustado a isso. Desde a onda 5 de `brapi-fundamentos`, o indicador divergente ou retido traz a própria origem.

## Integração contínua

- O job `integration` com o Chrome foi exercitado só no Windows. Conferir no primeiro PR.
- As imagens de referência são as do Linux do CI, que saem no artefato `golden-diff`.

## Depois do arquivamento (28/12/2026)

- A mudança `ds-cume` foi arquivada em `openspec/changes/archive/2026-12-28-ds-cume/` com cinco tarefas abertas: 0.1 e 9.7 (aparelho Android e iOS), a parte de Android da 9.6, 9.9 (teste com cinco pessoas) e 9.10 (concluída por este arquivamento).
- A mudança `ux-experiencia-clara`, hoje arquivada, perdeu o bloco `MODIFIED "Chrome grafite no tema claro"`: ele repunha a moldura grafite no tema claro, que a `ds-cume` trocou pela moldura clara por decisão do responsável, e passou a reprovar a validação. Ela ainda traz `ADDED "Temas grafite sóbrio e claro neutro"`, requisito que agora já existe na especificação: o arquivamento dela vai recusar esse delta até ele ser retirado ou virar `MODIFIED`.
- `openspec validate --all --strict` reprova 21 itens que já reprovavam em `main` antes do arquivamento (especificações antigas sem o formato estrito). Nenhum vem desta mudança.
- As imagens de referência em `test/golden` são as do Linux do CI. Em Windows, 83 delas diferem na suavização de borda.

## Marca Travessia (29/12/2026)

A mudança `marca-travessia` foi arquivada em `openspec/changes/archive/2026-12-29-marca-travessia/` com três tarefas abertas:

- 9: conferir a marca nas molduras grafite do catálogo. Perdeu o objeto: o protótipo saiu do catálogo na onda 1 de `cume-todas-as-telas`.
- 11: ícone adaptativo do Android. Feito na mudança `marca-travessia-android`, encerrada em `openspec/changes/archive/2026-12-29-marca-travessia-android/`: o ícone existia e ainda desenhava o logotipo antigo. A conferência em aparelho passou para `acessibilidade-em-aparelho`, tarefas 1.5 a 1.7.
- 12: assinatura com o nome alinhada pela tipografia (`design.md` da mudança). O encaixe está descrito em `marca/README.md`, seção 4, e vale hoje só para os arquivos de fora do app.

Fora das tarefas, por decisão:

- Ícone alternativo violeta. O arquivo existe em `marca/icone-violeta.svg`. Trocar de ícone no iOS pede `CFBundleAlternateIcons` e uma tela.
- Abertura no iOS. `LaunchImage` continua vazia, com o fundo `#0E0E12`. A marca só aparece quando o Flutter assume.

## Cume em todas as telas (30/12/2026)

A mudança `cume-todas-as-telas` levou o sistema a todas as telas, com largura total e refluxo. Entrou na `main` pelos PRs 110 (ondas 1 a 15) e 112 (onda 15b). O detalhe de cada linha está em [achados](../../openspec/changes/archive/2026-12-30-cume-todas-as-telas/achados/README.md), e os códigos são os do [inventário](../../openspec/changes/archive/2026-12-30-cume-todas-as-telas/inventario/) e de [decisoes.md](../../openspec/changes/archive/2026-12-30-cume-todas-as-telas/decisoes.md).

### O que fechou

- Largura total em todas as telas, com mais colunas em tela larga. Não há mais máximo de página.
- Travessão no lugar de "N/D" e "s/d" nos componentes (V-09).
- Um aviso só para falta de conexão e leitura que falhou, com a hora da carteira.
- Rodapé preso no andaime, em uso na edição das metas.
- Frase da Correlação só com a leitura ligada ou com uma célula em foco.
- Busca sem borda na barra de comandos.
- "Salvando…" preso em Produtos sem código. Projeção e Magic Number da Independência fora do `build`. Projeção com valores ocultos sem ano e sem meta.
- Sobra em 2560 na Visão geral: "Renda passiva" e "Risco" lado a lado, com "Risco" logo depois da renda em Fundamentos (R-20). O par só se forma quando os dois cards mostram os nomes completos e a ação na linha do título (R-28).
- Sobras em 2560 no Imposto de Renda: registros em duas colunas (R-23) e a conta aberta ao lado do gráfico (R-22).
- Sobras em 2560 na Independência: "Renda da carteira" embaixo de "Resultado" (R-22), Magic Number em 3 + 2 (R-26) e falha no meio da tela (R-24).
- Sobras de 2560 (R-23 a R-27): colunas do Explorar que crescem juntas, marco da Travessia até 680, cartões de índice na linha toda, títulos do Focus na mesma altura e falha de Meus ativos no meio da tela.
- Falha do Extrato e de Risco e metas com título de página (R-30). Em Proventos o título segue o de seção, porque as abas continuam à vista.
- Legenda "A receber" repetida na Visão geral e estado `CntStatus.announced`, igual a `expected` (R-31).
- Os defeitos marcados como fechados na tabela "Defeitos e alvos não atingidos".

### 1. Pedidos ao núcleo não atendidos

O número é o da seção 1 de [achados](../../openspec/changes/archive/2026-12-30-cume-todas-as-telas/achados/README.md). As telas funcionam sem isso, com o contorno indicado.

| # | Peça | O que falta | Hoje |
|---|---|---|---|
| 3 | Valor principal com indicadores ao lado | Um componente | Cada tela monta a composição |
| 4 | `CntFormat` | Volume compacto, formato de índice e lista pública de meses | `NumberFormat` no Mercado |
| 5 | `CntDateField`, `CntSelectField` | `focusNode` | O campo vai dentro de um `Focus` |
| 6 | `CntNotice` | Limite de leitura de 680 | A tela usa `CntReadingWidth` em volta |
| 7 | Cabeçalho de camada em página cheia | Um componente | Dois locais: fechamento do mês e barra de comandos |
| 8 | `CntTerm` | "Distância do topo", LPA, VPA, margem EBITDA e CAGR. Volatilidade e Beta de um ativo | Sem ajuda, ou com texto que fala da carteira. Falta texto aprovado |
| 10 | `CntFlowGrid` | Par sem igualar a altura | Sobra espaço sob o card mais baixo |
| 12 | `CntPageScaffold` | coluna lateral antes da principal ao empilhar | O Panorama faz a regra na tela |
| 13 | `CntCorrelationMatrix` | Largura da grade como função pública | Risco e metas repete a conta |
| 16 | `CntInvestorFlowChart` | Os mesmos nomes e casas dos totais, e cores públicas (ME-31) | Gráfico e totais divergem |
| 17 | `CntSectionCard.subtitle` | Limite de leitura | O Panorama usa `MarketSourceLine` |
| 18 | `CntDialog` | Cabeçalho e ações presos, e largura que muda (AT-34) | O registro e a moldura de Arquivos usam `Dialog` |
| 19 | `CntNumberField` | Ação dentro do campo (AT-35) | "Usar preço atual" fica abaixo |
| 20 | `CntQuoteTile.row` | Preço sem redução (ME-09) | **Fechado na onda 16** (`achados/onda-16-g.md`) |
| 21 | `CntChartTheme` | Alturas das velas: 380, 460 e 540 (ME-11) | Escritas na tela |
| 22 | `CntPagedList` | Grupos (D9) | O mês do Extrato não fica preso |
| 23 | `CntFilterBar` | Constante do limite de 460 da busca | O Extrato repete o número |
| 24 | `CntQueryPanel` | Causa da falha (EX-09) | "Buscar ativos" não diz a causa |
| 27 | `CntSliderField` | Forma com valores ocultos | A Independência usa `_MaskedSlider` |
| 28 | `CntPreferenceSwitch` | Estado de erro | Imposto |
| 29 | Opção de seleção | Ícone de estado (EX-50) | O "✓" está no rótulo |
| 32 | `CntDivider` | Forma para a moldura | `_ChromeDivider` na barra lateral |
| 34 | `CntSelectField` | Tamanho `sm` | A revisão da importação usa o comum |
| 35 | `CntLoadFailure` | Mais de uma ação secundária | "Cancelar importação" fica abaixo |
| 36 | `CntEmptyPortfolioState` | `CntLinkCard` nas opções (VG-21) | `CntPressable` |
| 37 | `CntReturnsTable` | Largura máxima da faixa interna | Pendências |
| 38 | `CntVoice.newSummit` | Título e apoio separados | Um texto só |
| 39 | `CntAllocationBar` | Esqueleto do modo `compact` | Meus ativos desenha o próprio |
| — | `CntDataRow` | Seta sempre montada, só com a opacidade mudando | **Fechado** em `cume-movimento`, tarefa 1.8 (R-32) |
| — | `CntPageScaffold` com coluna lateral | Uma camada de pintura por seção | **Fechado** em `cume-movimento`, tarefa 3.7 (R-32) |
| — | `CntFormat.brlCompact` | Duas casas | `exploreMarketCap` cobre a falta no Explorar |

Os pedidos 1, 2, 11, 26, 30 e 33 foram atendidos na onda 15b, e o 9 e o 31, na 16. O 14 ("Desvio", V-02) e o 15 ("A receber", V-01) foram fechados na onda 16 ([16-f](../../openspec/changes/archive/2026-12-30-cume-todas-as-telas/achados/onda-16-f.md)). O 25 perdeu o objeto: o DY do Explorar usa duas casas (R-06).

Fora do núcleo, também abertos:

- `tool/charts/tv_chart_check.cjs` sem os casos de roda, Ctrl com a roda, Esc e mudança de largura.
- `lib/app/position_chart.dart` não passa `name` nem `onEscape` às velas do Raio-X.
- Espaços escritos à mão em `lib/shared/portfolio/portfolio_filters.dart` (VG-28).
- Causa da falha em Fundos (EX-09) e erro de salvar, excluir e carregar alertas separados (EX-05).
- Hora da leitura da agenda no calendário do Panorama.
- Contrato da API sem os valores de Origem e Situação (D6) e sem as classes aceitas no filtro do histórico.
- `test/support/cume_widths.dart` só enxerga cards, grades e tabelas: Mercado, Registro e Entrada têm conferência própria.

### 2. Escolhas sem resposta do responsável

Estão no app e valem até resposta em contrário. A lista completa, com a alternativa de cada uma, é a seção 2 de [achados](../../openspec/changes/archive/2026-12-30-cume-todas-as-telas/achados/README.md).

| Área | Escolha |
|---|---|
| Página | Coluna lateral desce com texto acima de 130%. Rodapé preso até 40% da altura, com rolagem interna |
| Visão geral | O primeiro bloco de cada visão fica ao lado da coluna lateral, e os outros, abaixo. Em Técnica a atribuição fica sozinha. Rótulos curtos dos indicadores em 1440. Pendências de posição em `CntRecord` |
| Meus ativos | "% da carteira" numa coluna de 96. Cotação, custo e resultado em branco na linha da classe. Sem fundo na classe aberta. Tabela com no mínimo 60% da altura ou 12 linhas |
| Raio-X | "Queda máxima" com a ressalva mensal. Uma só nova tentativa por falha do perfil. Falha de rede aparece como falha, e não como "Análise indisponível". Uma casa nos seis quadros de resultados |
| Registro e Produtos | Campo vazio cobrado só ao enviar. Pares de campos desfeitos, menos quantidade e preço, curva e taxa. Ação no fim do formulário. Sem aviso próprio de conexão. Salvar com a lista sem ler não é bloqueado |
| Proventos e Extrato | Lado a lado a partir de 960 e, no Extrato, de 1200. "Frequência e média" aberta ao lado da grade. Rosca com a lista da tela. Valor unitário com as mesmas casas em todas as linhas. `CntDelta` só no valor principal |
| Risco e metas | Par da Correlação com as amostras em 1440 e 1920, três blocos em 2560. Volatilidade em cima de Retorno ajustado ao risco sempre que o card fica ao lado do medidor (fechado na onda 16, R-21). "Maiores exposições" segue com cinco posições, e a sobra embaixo dela fica. Amostras abertas ao lado da Correlação. Soma das metas no rodapé só durante a edição; sem edição, no fim do card. Ações das notas no rodapé durante a edição (fechado na onda 16, RI-18). Com metas e notas em edição, as duas ações no rodapé, a da aba aberta primeiro. "Redefinir notas para 5" e "Salvo" no cabeçalho. "Cancelar edição" desabilitado durante o envio (as três aceitas em 30/12/2026, R-33). Um título para as duas falhas das notas |
| Mercado | "Brasil no exterior" com quantas colunas couberem, o que aumenta as consultas. Tela cheia sem acionar a do navegador |
| Panorama | Divisão por seção. Títulos do Focus fora de `CntSectionCard`. Tabela do Tesouro com páginas |
| Explorar | Larguras mínimas 299, 216, 269 e 520. Tabela com texto grande quando a área comporta. Liquidez com uma casa. Valor de mercado com a unidade automática |
| Independência | Mínimos de 320 e 720. A frase do leitor de tela também some com valores ocultos |
| Imposto de Renda | Mínimos de 320, 720, 680 e 136. Durante a atualização, o relatório anterior só serve para ler. A falha tira o relatório da tela. A falha da primeira consulta não mostra o ano. A hora aceita segundos |
| Travessia | Duas colunas de topos em 1200 com a barra aberta. Mais de quatro colunas só com mais de quatro peças. Trocar de aba leva ao começo. Sequências em coluna lateral. Card da bola de neve até 392. Curvas da escada pelas mais próximas de `CntMotion` |
| Entrada e conta | O foco depois de pular as boas-vindas vai ao primeiro controle da moldura. A tela por baixo não é remontada. Apoio da entrada até 680. A forma parada das boas-vindas ficou só no catálogo |
| Importação | `CntSelectField` no tamanho comum, até 392 |
| Avisos | Hora no formato "28/12/2026 14:02". O aviso de dado antigo sai do conteúdo e vai para o topo. O leitor de tela diz "sem dado" no travessão |
| Catálogo e testes | Inventário do Material regravado com os controles de `lib/app` e do catálogo. Uma prancha por componente, com as variantes nela |

**Pergunta que a R-11 deixou.** A barra e a legenda das metas param em 392. Em 1440 a tabela não chega a 860, a legenda fica em cima, com o aporte ao lado, e sobra espaço à direita. O que entra ali, se algo entrar, está por decidir.

**Sobra aberta em Proventos.** Em 2560, "Proventos por classe" divide a linha com "Maiores pagadores", bem mais alto, e sobram cerca de 270 px embaixo dele. O arranjo com mensais, anuais e classes lado a lado foi feito e desfeito (R-29): tirava o nome de parte dos meses do gráfico mensal e aumentava o vazio embaixo dele. Falta outra saída.

### 3. Possíveis defeitos antigos não corrigidos

Vistos na leitura do código, a maioria sem teste que os reproduza.

| Onde | Defeito |
|---|---|
| Produtos sem código | Com a lista sem ler, a conferência de código repetido usa uma lista vazia |
| Produtos sem código | As taxas "CDI (13,15%) e IPCA (4,50%)" são texto fixo e podem estar vencidas |
| Raio-X | `pricingLabel` termina sempre em "BRL". Só o cabeçalho corrige |
| Raio-X | O 404 das velas chega como falha de rede. "Sem velas" só aparece com resposta sem preços |
| Meus ativos | O esqueleto de `CntAllocationBar` no modo `compact` é mais alto que a legenda |
| Risco e metas | O estado das notas não separa falha de leitura e de gravação |
| Mercado | A dica da telha mostra o símbolo da fonte ("^BR20") |
| Mercado, na Web | Com leitor de tela, o ponteiro não chega às velas (ME-20). Ver [acessibilidade.md](acessibilidade.md) |
| Panorama | Nomes e casas do fluxo diferem entre o gráfico e os totais |
| Explorar | O erro de gravação de um alerta aparece com "Tentar de novo", que só recarrega |
| Explorar | A ajuda de Volatilidade e Beta fala da carteira, e não do ativo |
| Imposto de Renda | O "✓" dos informes faz parte do rótulo |
| Independência | A página soma o saldo dos ativos no `build` quando a carteira não traz o resumo |
| Pendências | **Fechado na onda 16.** O histórico de rentabilidade continua à vista com valores ocultos (`achados/onda-16-g.md`) |

Lacunas do inventário ainda abertas nas telas: AT-17, AT-25, AT-26, AT-28 e AT-33 no Raio-X (AT-27 fechou em `cume-movimento`, tarefa 4.1), ME-17 e ME-28 no Mercado e no Panorama, TM-05 e TM-24 na Travessia e na moldura, e EX-49, EX-51, EX-58 e EX-59 no Imposto.

### Nunca verificado

- **Aparelho real.** Nenhuma tela foi vista em Android ou iOS. As tarefas estão na mudança `acessibilidade-em-aparelho`.
- **Leitor de tela.** TalkBack e VoiceOver não foram usados. O que existe é teste da árvore de semântica.
- **Safari e Firefox.** Nenhuma onda registrou conferência neles.
- **Quadros por segundo** em 1440, em 2560 fora de Proventos e Extrato, e o tempo de abertura.
- **Servidor** diante de código repetido de produto.
- **Histórias do catálogo** que não abrem o destino: Raio-X e Registro em Meus ativos, "Registrar" no Raio-X, "Ver gráfico" e o toque no alerta no Explorar, painéis do Imposto e o botão da IA no Panorama.

## Telas que conversam (30/12/2026)

A mudança `telas-que-conversam` deu a cada tela uma frase de abertura e até três caminhos. As perguntas Q-02 a Q-25 foram respondidas e aplicadas (T-07 a T-30 de [decisoes.md](../../openspec/changes/archive/2026-12-30-telas-que-conversam/decisoes.md)). Ela foi arquivada em `openspec/changes/archive/2026-12-30-telas-que-conversam/` com duas tarefas abertas, 6.2 e 6.3, transferidas para a mudança da Brapi: a máxima de 52 semanas na frase do Mercado.

### Para a mudança da Brapi

A mudança [`brapi-fundamentos`](../../openspec/changes/brapi-fundamentos/) ainda não tem tarefa para nada disto. O registro fica aqui até ela ser revista.

| Tela | O que a frase precisa |
|---|---|
| Mercado | A máxima de 52 semanas na cotação (`LiveQuoteEntity`). Hoje só o perfil do ativo a traz, e a frase mostra só o peso na carteira. O requisito diz isso até lá, e `marketLead` já aceita a máxima (T-12). Com o campo na cotação, ligar em `MarketAssetLead` e devolver ao requisito os cenários da máxima |
| Panorama | Nenhum campo novo. No Focus, a frase some quando a fonte é ilustrativa |
| Explorar | O buscador no servidor (onda 3 dela) muda a contagem, a ordem e as páginas. Rever "encontrados" e "carregados" em Buscar e Fundos, e o maior DY no Comparador |

A onda 4 dela acrescenta um bloco em Risco e metas: conferir a ordem com "Queda máxima" e os caminhos.

### Quadros em 2560 (tarefa 8.4)

30/12/2026, 2560 por 900, tema escuro, Chrome sem janela, simulador em `--release`. Antes é `4ad125bf`, logo antes da onda 1. Depois é `6c4a9a45`. O servidor fictício foi alterado fora do repositório para trazer uma queda máxima. Duas passadas alternadas de três rolagens.

| Tela | Trabalho p95, antes | Trabalho p95, depois |
|---|---|---|
| Visão geral | 5,6 a 7,0 ms | 5,4 a 7,3 ms |
| Risco e metas | 6,4 a 8,1 ms | 7,3 a 8,2 ms |

- **O trabalho por quadro ficou praticamente igual.**
- **Sinal a investigar em Risco e metas:** com a máquina calma, a versão nova perdeu de 6 a 8 batidas por rolagem em seis de seis execuções, e a antiga, de 0 a 5. O trabalho no processador não explica. A hipótese era a pintura do gráfico da queda, e ela não se confirmou: num teste de widget em 1440 e 2560, rolar não refaz nem repinta o gráfico, só a lista e o cabeçalho preso (22 objetos por quadro). Sobra a composição na placa de vídeo, que só se mede no navegador. O corpo de Risco e metas é um item só da lista, para a edição das metas não se perder, e por isso é uma camada só, desenhada inteira a cada quadro. A causa continua sem apurar.
- Nas outras passadas, as duas versões perderam mais de 20 batidas por rolagem, em todas as telas. É a irregularidade da máquina que a onda 16 já tinha registrado.

### Abertos

- Máxima de 52 semanas na frase do Mercado, pela Brapi (T-12). Ver "Para a mudança da Brapi".
- Rolagem de Risco e metas em 2560: a causa das batidas perdidas continua sem apurar. Ver "Quadros em 2560".
- Tabela em 1440 por 900: o nono ativo fica cortado pela linha do total (capturas de 31/12/2026).
- Imposto de Renda: o cartão do mês aberto não tem destaque. Já era assim antes da mudança.
- Mercado em 1440 por 900: a altura visível do gráfico caiu de 286 para 146 px. Aceito pelo responsável.
- Capturas no tema claro: em 1440 e 390, `cume_telas_capture.dart` só gera o tema escuro. Falta olhar as doze telas no claro.
- Conferência com conta real: as frases e os caminhos foram vistos só com dados fictícios, no catálogo e no simulador.
- Independência no celular: a frase não se repete junto dos parâmetros (T-29). Rever com o uso.
- Pendências, abaixo de 1200 px: um bloco aberto fecha quando a leitura se recupera de uma falha. Em Proventos acontece o mesmo com o aviso de falha dos eventos e o de carteira parcial. Visto na leitura do código, sem teste.
- `CntPathTarget.receivables` e o endereço `/extrato?tab=a-receber` continuam, mas nenhum caminho os usa mais (T-15 e T-16).
- As histórias de Visão geral e Pendências mostram um nome real no rodapé da barra lateral. Trocar por um fictício.

## Movimento e respiro do Cume (30/12/2026)

A mudança [cume-movimento](../../openspec/changes/archive/2026-12-31-cume-movimento/tasks.md) alinhou as 18 situações de [padroes.md](padroes.md) 5.2. O estado de cada uma está na [auditoria](../../openspec/changes/archive/2026-12-31-cume-movimento/auditoria.md#9-estado-final). Falta a conferência do responsável e o arquivamento (tarefa 5.6).

Não há pergunta em aberto. P-24 e P-25 foram decididas por quem coordena, com autorização do responsável, que ainda vai rever ([decisoes.md](../../openspec/changes/archive/2026-12-31-cume-movimento/decisoes.md)).

**Vistos e não corrigidos**

| Onde | O que acontece | A decidir |
|---|---|---|
| Raio-X, troca de visão | O bloco fica vazio no primeiro quadro. É do `CntLensFade`, que troca o conteúdo e recomeça da opacidade zero. As velas são outro atraso: a área delas só se preenche depois, quando o gráfico carrega | Se a troca parte de uma opacidade maior que zero |
| "Caminhos" e indicadores | Os realces têm cantos quase retos | Se o raio acompanha o dos cards |
| Ajuda no cabeçalho de coluna (`CntSortHeading` e a tabela de Explorar) | O realce encosta no próprio nome. Afastá-lo tira 8 px do nome, em coluna de largura fixa | Rever junto com a largura das colunas |
| Barra lateral, com texto acima de 130% | O nome de uma página pode ocupar duas linhas. Aos 200 px ele some, e a altura do item muda de uma vez | Se o nome fica numa linha durante o movimento |
| Barra lateral, ao alargar a janela de tablet para computador | O botão de recolher surge de uma vez, e os ícones descem 44 px no primeiro quadro. Lido no código, não filmado | Se vale animar |

**Aceito, sem prazo**

- Dois movimentos de 200 ms do calendário e o tooltip dos botões internos dele não respeitam o movimento reduzido (P-17, P-25). Um calendário próprio é proposta separada.
- Os gráficos fora da lista de [graficos.md](graficos.md) aparecem prontos (P-03).

**Nunca verificado**

- O movimento em Android, iOS, Safari e Firefox, e num Chrome com janela.
- A folha e a volta por arrasto no aparelho. Só há teste.
- A passagem do pedido de movimento reduzido do Windows para o Chrome. Do Chrome para o Flutter, foi conferida.
