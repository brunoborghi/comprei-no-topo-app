# Pendências

Para quem vai mexer no Design System e quer saber o que já se sabe que falta. Ao fim, você acha o que está aberto na área que vai tocar.

Cada linha é um item só. Resolveu? Apague a linha no mesmo PR. Achou um problema que fica para depois? Acrescente uma.

A lista parte das [pendências anteriores](../historico/design-system/pendencias.md), conferidas contra o código em 2 de janeiro de 2027. O motivo e os códigos de cada item estão lá.

## Defeitos

| Onde | O que acontece |
|---|---|
| Web | O pacote passou do alvo de peso em cerca de 100 KB comprimidos. Falta decidir se o alvo muda ou o que sai |
| Velas, na Web | Com leitor de tela ligado, o mouse não chega ao gráfico |
| Velas | A área fica vazia enquanto o painel do Raio-X desliza |
| Raio-X | O maior quadro da abertura dobrou de duração no redesenho |
| Proventos | Um quadro longo quando um bloco entra na tela pela primeira vez |
| OpenSpec | `openspec validate --all --strict` reprova 6 itens, entre eles especificações antigas |
| Produtos sem código | Com a lista sem ler, a conferência de código repetido não encontra nada |
| Raio-X | O texto interno do preço termina sempre em "BRL" |
| Raio-X | Ativo sem velas aparece como falha de rede |
| Risco e metas | O estado das notas não separa falha de leitura e de gravação |
| Mercado | A dica do cartão mostra o símbolo da fonte, como "^BR20" |
| Independência financeira | A página soma o saldo no desenho quando falta o resumo |
| Risco e metas, em 2560 px | A rolagem perde quadros, e a causa não foi achada |
| Pendências e Proventos | Abaixo de 1200 px, um bloco aberto fecha quando a leitura se recupera de uma falha |
| Raio-X | Ao trocar de visão, o bloco fica vazio no primeiro quadro |

## Ajustes nas telas

| Onde | O que acontece |
|---|---|
| Marca | A assinatura alinhada pela tipografia só vale nos arquivos de fora do app |
| Abertura no iOS | A imagem de abertura está vazia. A marca só aparece quando o Flutter assume |
| Teste das velas | `tv_chart_check.cjs` não cobre roda, Ctrl com roda, Esc nem mudança de largura |
| Raio-X, velas | O gráfico não recebe o nome do ativo nem a ação de Esc |
| Filtros da carteira | Espaços escritos à mão em `portfolio_filters.dart` |
| Panorama, calendário | Falta a hora da leitura da agenda |
| Teste de larguras | `cume_widths.dart` só enxerga cards, grades e tabelas |
| Proventos, em 2560 px | Sobra espaço embaixo de "Proventos por classe" |
| Raio-X | O cabeçalho ainda fica dentro de um card |
| Raio-X, velas | Altura fixa, sem acompanhar a largura nem o texto |
| Raio-X longo | Abas e "Registrar" saem da tela ao rolar |
| Raio-X, Movimentações | A contagem está no título e também na aba |
| Raio-X, preço-teto | Falta dizer que é uma conta de referência, e não recomendação |
| Mercado e Panorama | Parte dos números e datas não passa por `CntFormat` |
| Panorama, Focus | Títulos dos gráficos montados à mão |
| Imposto de Renda | O envio de arquivo é só um botão, sem `CntFileDrop` |
| Imposto de Renda | A ajuda de importação cita palavras do arquivo, como "grant" e "document:código" |
| Imposto de Renda | Remover um movimento não oferece "Desfazer" |
| Imposto de Renda | Copiar só troca o ícone e a dica: não há anúncio ao leitor de tela |
| Tabela, em 1440 por 900 | A linha do total corta o nono ativo |
| Independência financeira, no celular | A frase não se repete junto dos parâmetros. Rever com o uso |
| Caminhos | `CntPathTarget.receivables` não é usado por nenhum caminho |
| Catálogo | As histórias com a moldura mostram um nome real no menu. Trocar por um fictício |
| Caminhos e indicadores | O realce tem cantos quase retos, diferentes dos do card |
| Cabeçalho de coluna | O realce da ajuda encosta no nome |
| Menu lateral | Com texto acima de 130%, o nome em duas linhas some de uma vez ao recolher |
| Menu lateral | Ao alargar a janela, o botão de recolher surge de uma vez |

## Componentes

As telas funcionam sem isto, com um contorno próprio.

| Componente | O que falta |
|---|---|
| Valor principal | Um componente para o valor com indicadores ao lado. Cada tela monta o seu |
| `CntFormat` | Volume compacto, formato de índice e lista pública de meses |
| `CntDateField`, `CntSelectField` | Receber o foco de fora (`focusNode`) |
| Camada em página cheia | Um cabeçalho comum. O fechamento do mês desenha o próprio |
| `CntTerm` | Ajuda de CAGR, e de volatilidade e beta de um ativo. A atual fala da carteira |
| `CntFlowGrid` | Par de blocos sem igualar a altura |
| `CntPageScaffold` | Coluna lateral antes da principal ao empilhar |
| `CntCorrelationMatrix` | Largura da grade como função pública |
| `CntInvestorFlowChart` | Os mesmos nomes e casas dos totais ao lado dele |
| `CntSectionCard` | Limite de leitura no subtítulo |
| `CntDialog` | Cabeçalho e ações presos, e largura que muda. O Registro usa `Dialog` do Material |
| `CntNumberField` | Ação dentro do campo, como "Usar preço atual" |
| `CntChartTheme` | Alturas das velas, hoje escritas na tela |
| `CntPagedList` | Grupos, para o mês do Extrato ficar preso |
| `CntFilterBar` | Limite da largura da busca como constante. O Extrato repete o número |
| `CntQueryPanel` | Causa da falha |
| `CntSliderField` | Forma com valores ocultos |
| `CntPreferenceSwitch` | Estado de erro |
| Opção de seleção | Ícone de estado. O "✓" dos informes do Imposto está no rótulo |
| `CntDivider` | Forma para a moldura |
| `CntSelectField` | Tamanho pequeno |
| `CntLoadFailure` | Mais de uma ação secundária |
| `CntEmptyPortfolioState` | `CntLinkCard` nas opções |
| `CntReturnsTable` | Largura máxima da faixa interna |
| `CntVoiceCopy` | Título e apoio separados no texto de novo topo |
| `CntAllocationBar` | Esqueleto do modo `compact`. O atual é mais alto que a legenda |
| `CntFormat.brlCompact` | Duas casas. O Explorar formata por conta própria |

## Dependem da API

| Onde | O que falta |
|---|---|
| Maiores posições | P/L, P/VP e ROE só aparecem na Tabela. As colunas não marcam o indicador divergente |
| Raio-X, checklist | Usa o DY da posição ou do perfil, e não o da leitura do ativo |
| Demonstrativos | Receita, lucro e fluxos podem chegar como zero quando faltam |
| Proventos por ano | Faltam os anos da série de cinco e a separação do que é previsto |
| Raio-X, minissérie | O perfil não diz o período dela |
| Renda fixa | Faltam vencimento, valor na curva e valor a mercado na posição |
| Carteira | Faltam a variação do dia, a diferença pronta para o CDI e a variação por posição no mês e em 12 meses |
| Risco | Faltam a volatilidade do CDI e do Ibovespa e o tempo de recuperação da queda máxima |
| Curva de juros | Faltam as de uma semana e de um mês atrás, e a meta de inflação |
| Extrato | A movimentação não diz se é entrada ou saída. O intervalo de datas já existe |
| Registro | Não há como mostrar o resultado da venda antes de registrar |
| Como calculamos | Falta a fórmula dos indicadores que chegam prontos |
| Conta | Visão, Tabela, leitura dos gráficos e tom ficam só no aparelho. Não há tema "Sistema" nem idade do investidor |
| Filtros | O contrato não lista os valores de Origem e Situação nem as classes aceitas |
| Mercado, frase | Falta a máxima de 52 semanas na cotação |

## Dependem de aparelho ou de pessoas

A execução está na mudança [acessibilidade-em-aparelho](../../openspec/changes/acessibilidade-em-aparelho/tasks.md).

| Tema | O que falta |
|---|---|
| Fontes | Ver a Bricolage Grotesque em Android e iOS reais |
| Leitor de tela | Executar o [roteiro](acessibilidade.md#roteiro-oito-passadas) com TalkBack, VoiceOver e NVDA |
| Desempenho | Medir quadros por segundo num Android intermediário |
| Sistema | Áreas seguras, folhas, teclado aberto, gestos e vibração em Android e iOS |
| Reconhecimento | Teste com cinco pessoas: reconhecer a marca e entender os nomes |

## Nunca verificado

| Tema | O que falta |
|---|---|
| Aparelho | Nenhuma tela foi conferida em Android ou iOS reais |
| Navegadores | Nenhuma tela foi conferida em Safari nem Firefox |
| Desempenho | Quadros em 1440 px, em 2560 px na maioria das telas, e tempo de abertura |
| Produtos sem código | O que o servidor faz com código repetido |
| Catálogo | Histórias cujo botão não abre o destino, como Raio-X e Registro em Meus ativos |
| Frases e caminhos | Só foram vistos com dados fictícios |
| Movimento | Não visto em Android, iOS, Safari e Firefox, nem num Chrome com janela |
| Folha e volta por arrasto | Só há teste. Não visto em aparelho |
| Movimento reduzido | Se o pedido do Windows chega ao Chrome |

## Escolhas que o responsável ainda não reviu

Estão no app e valem até resposta em contrário. Foram tomadas por quem implementou.

| Área | O que foi escolhido |
|---|---|
| Raio-X | Preço-teto com um método só, queda máxima sobre o retorno, "Ver no Mercado" e "Checklist fundamentalista" |
| Visão geral | Patrimônio e rentabilidade separados, metas ao lado da alocação, mercado na coluna lateral |
| Risco e retorno | Volatilidade anual, com 12 a 36 meses de histórico |
| Contribuição | A frase usa a soma dos ganhos, e não o saldo |
| Gráficos | Barras, rosca, cascata, mapa e faixas não têm frase na tela, só no leitor de tela |
| Mapa de posições | É a segunda visão em área larga, sem teste de compreensão |
| Tabela | Lista única, sem agrupar por classe |
| Tabela | Enter troca o ativo do painel. As setas não |
| Tabela | Média ponderada só em hoje, DY e YoC |
| Tabela | Os títulos são paradas do Tab à parte do corpo |
| Registro | Diálogo com o resumo ao lado quando há largura |
| Imposto de Renda | Cascata até a base de cálculo, uma por modalidade, selos dos meses e critérios de "feito" |
| Explorar ativos | Sem mapa de calor. Barra do alerta pela faixa de 52 semanas. Excluir alerta pede confirmação |
| Extrato | Total só com registros do mesmo tipo. Subtotal do mês inteiro no cabeçalho |
| Risco e metas | Concentração de 0 a 10.000, com faixas em 1.500 e 2.500 |
| Independência financeira | A projeção recalcula ao soltar o controle. O momento de chegada só vale com meta confirmada |
| Mercado | Tela cheia só na faixa de controles. Preço sem "R$" no cabeçalho |
| Meus ativos | Maior alta e maior queda em duas linhas no cartão do pregão |
| Componentes | Dica dos gráficos só com ponteiro. Alerta do menu como ponto, com o número na ajuda |
| Proventos | Sem crescimento no ano em andamento. Média mensal dividida por doze |
| Gráficos | Padrão de área por classe só em alto contraste |
| Catálogo | Imagem só nos dois temas comuns e na densidade confortável |
| Painel | No tema escuro, o card fica mais escuro que o painel |
| Gráficos | Lista e grade de itens seguem em componentes separados |
| Assinatura | O cartão principal não tem o realce de topo previsto |
| Vocabulário | Textos de ajuda de EV/EBITDA, valor de mercado e rendimento do FFO |
| Fundamentos | A origem é dita por bloco, e por indicador só quando diverge |
| Ícone | Oferecer o ícone alternativo violeta pede uma tela e ajuste no iOS |
| Página | A coluna lateral desce com texto acima de 130%. Rodapé preso até 40% da altura |
| Visão geral | O primeiro bloco de cada visão fica ao lado da coluna lateral. Rótulos curtos em 1440 px |
| Meus ativos | "% da carteira" em coluna própria. Linha da classe sem cotação, custo nem resultado. Altura mínima da Tabela |
| Raio-X | Queda máxima com a ressalva mensal. Uma só nova tentativa por falha do perfil |
| Registro e Produtos | Campo vazio cobrado só ao enviar. Ação no fim do formulário de Produtos. Sem aviso próprio de conexão |
| Proventos e Extrato | Larguras em que os blocos ficam lado a lado. Casas iguais no valor unitário |
| Risco e metas | Arranjo da Correlação com as amostras. "Maiores exposições" com cinco. Um título para as duas falhas das notas |
| Mercado | "Brasil no exterior" com quantas colunas couberem. Tela cheia sem acionar a do navegador |
| Panorama de mercado | Divisão por seção, títulos do Focus fora do card e tabela do Tesouro com páginas |
| Explorar ativos | Larguras mínimas dos blocos. Liquidez com uma casa |
| Independência financeira | Larguras mínimas dos blocos |
| Imposto de Renda | Durante a atualização o relatório anterior só serve para ler. A falha o tira da tela |
| Travessia | Colunas dos topos, sequências na coluna lateral e volta ao começo ao trocar de aba |
| Entrada | Depois das boas-vindas, o foco vai ao primeiro controle da moldura |
| Importação | Campo de seleção no tamanho comum |
| Avisos | Hora completa no aviso. Dado antigo avisado no topo |
| Catálogo | Uma prancha por componente, com as variantes nela |
| Risco e metas | O que entra à direita das metas em 1440 px, se algo entrar |
| Movimento | Curva dos seis esmaecimentos, decidida por quem coordenou a mudança |
| Gráficos | Os que não são de assinatura aparecem prontos, sem revelação |

Conferido em 2027-01-02.
