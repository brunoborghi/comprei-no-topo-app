# Fase 2 · Homologação web

Base f13e7c0 com as alterações locais da fase 2. Flutter web release, navegador integrado, localhost:51939, sessão autenticada. As 20 combinações precederam os ajustes de escala. A revisão posterior se concentrou nas áreas alteradas. A rodada usou os controles existentes sem criar operações financeiras. Nenhum dado da carteira ou captura privada faz parte deste relatório.

## Matriz de busca

Critério por célula — com filtro ativo, digitar uma sequência inexistente, verificar o vazio, limpar uma vez e observar o retorno da busca sem o termo, preservando o filtro. Houve repetição com rolagem parcial, Enter e verificações com foco no campo. Em Explorar, a busca assíncrona exigiu aguardar o resultado em uma rodada separada. P indica a sequência funcional observada, R indica sucesso após repetição. As colunas usam largura em dp.

| Tela e filtro | 390 Papel | 390 Grafite | 1200 Papel | 1200 Grafite |
|---|---|---|---|---|
| Explorar · Ações BR | R | P | R | P |
| Meus Ativos · Ações BR | P | P | P | P |
| Extrato · Renda | P | P | P | R |
| Notícias · Somente minha carteira | P | R | P | P |
| Calendário · Datas-Com | P | P | P | P |

- Explorar. Confirmados 302 ativos após o filtro em um universo de 506. A página 2 abriu, a ordenação por preço voltou à página 1. A seta ficou dentro do foco de Preço e Ações centralizou o grupo de comandos. No mobile, indicadores e ações passaram para linhas próprias. FIIs retornou vazio no recorte inicial. O ensaio de recuperação usou Ações BR.
- Meus Ativos. A seleção de classe permaneceu junto ao campo após limpar. Não há paginação numérica equivalente à do screener neste fluxo.
- Extrato. O contador de filtros oscilou entre dois e um durante uma passagem. A seleção Renda permaneceu. Na repetição, a paginação voltou à primeira página do conjunto de Renda. A seleção de mês do gráfico também pode alterar o recorte. A causa da variação não foi isolada.
- Notícias. Uma passagem no mobile escuro terminou sem o indicador de cobertura esperado. Repetições com a aba de manchetes confirmada antes da consulta preservaram o indicador. Uma tentativa com o campo fora da região visível abriu outra área pela barra inferior e foi descartada. Não houve reprodução consistente de perda do filtro.
- Calendário. O recorte Datas-Com reduziu a lista de 21 para 11 eventos e manteve paginação e seleção após a limpeza.

## Alcance da evidência

O navegador comprova a sequência funcional. O intervalo de 80 e 315 ms e o deslocamento inferior a 1 dp são medidos em testes Flutter controlados por rapid_search_checks.dart. A inspeção visual de cabeçalhos, foco e ações foi amostral. Não há medição temporal por célula em dispositivo físico.

- Suíte final com 1.204 testes aprovados via `flutter test --no-pub --dart-define=PHASE2_LIMITS=true`, incluindo a matriz ampliada. Flutter analyze sem apontamentos. Widgetbook recompilado e 156 capturas regeneradas.
- Matriz ampliada com 703 testes aprovados, incluindo 39 exemplos × 9 larguras × 2 temas e uma checagem do inventário. A rodada inclui 320 dp a 200%, 360, 390, 679, 680, 1039, 1040, 1200 e 1440 dp. Não somar com a suíte padrão por haver sobreposição.
- Reproduzir com `flutter test --no-pub --dart-define=PHASE2_LIMITS=true test/widgetbook/carbon_matrix_test.dart`.
- Estados raros de erro e interrupção de rede não foram induzidos no serviço autenticado. A cobertura de falhas com dados sintéticos é distinta da sessão real.

## Texto a 200% na aplicação autenticada

Build de ensaio isolado em build/ux-review/escala com cópias locais do ponto de entrada e do widget raiz. A única alteração funcional do ensaio define systemScale como 2.0 em effectiveTextScale. As preferências de acessibilidade da conta não foram gravadas. Sessão web em 390 × 844.

Os cinco campos de busca e comandos de filtro ficaram disponíveis. Observados skeletons na primeira carga de Explorar e Notícias. Em Meus Ativos, saldos da classe e rentabilidade terminavam em reticências. Os títulos do shell e os rótulos da barra inferior também eram truncados. O ajuste empilha o cabeçalho e os valores conforme espaço e escala e reparte os cinco destinos em duas linhas. Regressões de toque em 320 e 390 dp em test/core/widgets/mobile_foundation_test.dart.

Na nova inspeção do mobile em 390 dp, os rótulos dos cinco destinos, o título, o saldo por classe e a identificação de cada ativo ficaram legíveis. Em largura reduzida a identificação ocupa uma linha própria antes das métricas. A lista é rolável. Em 1280 dp, o título também disputava espaço com as ações de busca e cotações. Os limiares para mostrar texto nessas ações passaram a considerar a escala, ocultando o subtítulo secundário acima de 130%. A lista lateral permite quebra de linha. Na repetição em 1200 dp a 200%, o título de Meus Ativos e ações ficaram legíveis. A marca no topo da barra lateral ainda abrevia o nome do produto.

Para repetir o ensaio local no mesmo servidor, abrir [Meus Ativos a 200%](http://localhost:51939/escala/index.html#/ativos). A pasta é temporária e não é distribuída como alteração da escala padrão.

## Diagnóstico anterior à correção

A matriz funcional de consultas foi executada. Na revisão inicial, a homologação de skeletons precisava de uma sessão com falhas controladas de rede e atraso de resposta por superfície para demonstrar primeira carga, atualização preservando o conteúdo, erro e recuperação. Não induzir indisponibilidade no backend de produção.

### Achados de revisão de código para 3.7

| Prioridade | Superfície e evidência | Ensaio de aceite |
|---|---|---|
| Alta | Calendário. Em news_focus_bloc.dart, calendarResult.dataOrNull recorre à lista vazia. A página decide pelo vazio a partir de events.isEmpty. | Falhar apenas o calendário com notícias disponíveis. Exibir falha identificável e permitir nova tentativa, preservando eventos anteriores quando houver. |
| Alta | Notícias. O bloc preserva visibleNews após falha, mas news_focus_page.dart exibe a mensagem de falha antes da lista. | Carregar o feed, atualizar com falha e verificar que os itens permanecem visíveis sob o aviso. |
| Alta | Extrato. O ramo summary == null em dividends_ledger_page.dart não testa falha terminal. | Simular falha da carteira sem resumo e confirmar que a interface sai do skeleton. Verificar também falha com dados preservados. |
| Alta | Meus Ativos. O critério de loading descarta readFailed. A lista sem ativos segue para o estado de carteira vazia. | Distinguir falha inicial de carteira realmente vazia e oferecer recuperação. |
| Controle | Explorar. CntQueryPanel diferencia carga, erro e dados anteriores. | Repetir falha inicial, nova tentativa e falha de atualização com a resposta atrasada na versão autenticada. |

Esses cenários vêm da leitura dos ramos de estado. A incidência em produção não foi medida. A condição do resumo no Extrato requer confirmação de que a sequência é alcançável pelo cubit e pelo shell.

## Fechamento de recuperação

A sessão autenticada anterior verificou conteúdo e interação. A reprodução das falhas usa páginas Flutter reais, dados sintéticos e respostas controladas em testes de widget. Nenhuma falha foi induzida na conta real. A espera simulada de seis segundos ultrapassa dois ciclos de animação.

| Página | Falha inicial | Falha de atualização | Vazio após sucesso |
|---|---|---|---|
| Explorar | Erro e nova tentativa | Mantém ativo e oferece nova consulta | Atualizar lista |
| Meus Ativos | Erro de leitura | Classe e ticker preservados | Carteira vazia |
| Proventos e Extrato | Falha encerra a carga | Mantém resumo e aba | Encerra a carga |
| Notícias | Erro do feed independente da agenda | Mantém manchete | Feed vazio |
| Calendário | Falha independente do feed | Mantém evento | Agenda vazia |

Reproduzir com `flutter test --no-pub test/features/portfolio_assets_dividends_depth_test.dart test/features/market_news_focus_treasury_calendar_test.dart test/features/explore_fire_tax/explore_loading_and_roe_filter_test.dart --plain-name Recuperação`. Cada página cobre 390 e 1200 dp em Papel quente e Grafite sóbrio. A carteira verifica a nova assinatura com a mesma identidade simulada. A leitura em andamento prevalece sobre a falha anterior durante a nova tentativa.

A suíte ampliada passou com 1.225 testes. A revisão adicional de acessibilidade ficou na fase 5. A matriz anterior de navegabilidade permanece registrada separadamente.
