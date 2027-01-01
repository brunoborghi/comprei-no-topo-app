# Arquitetura, design e revisão de entregas

Estas instruções complementam o [AGENTS.md](../AGENTS.md) para o Flutter Web, Android e iOS. A API .NET é o backend. O Flutter é a referência visual e funcional. Consulte [OpenAPI](../openspec/contracts/openapi.yaml), [Firestore](../openspec/contracts/firestore-contract.json), [tokens](../openspec/contracts/design-tokens.json), [overrides](../openspec/flutter-overrides.md) e a especificação da funcionalidade.

## Controles pós-E10

- Resolver serviços em composição. Para a apresentação, fornecer a instância por construtor ou o criador tipado pelo contexto. Quem cria um BLoC, um controlador ou uma assinatura também responde pelo encerramento. Separar cancelamento de ausência, erro e resposta válida.
- Métodos assíncronos de repositório no domínio devolvem `Future<Result<T>>`. Converter formatos externos na borda e manter a análise estrita. Reservar `unawaited` para operações com tratamento explícito de erro e ciclo de vida.
- Observar apenas os campos necessários com `select` ou `BlocSelector`. Justificar observações amplas com o conjunto efetivamente consumido. Conferir descarte e troca de conta em operações assíncronas. Ver [auditoria](hardening-ciclo-de-vida.md).
- Usar Lucide, tokens do tema e componentes Cnt para seleções e diálogos. A regra vale também para amostras em `lib/`. Para abrir o catálogo de desenvolvimento, usar `flutter run -d chrome -t widgetbook/main.dart`. O pacote Widgetbook permanece restrito a desenvolvimento.
- Instalar a dependência de verificação indicada em [contratos](../tool/contracts/README.md). Manter a referência de arquitetura em `[]` e executar o [roteiro de aceite](e10.md) a cada mudança nas fronteiras.

## Do pedido ao teste

1. Delimite os estados afetados, dados exibidos, titular, critério de saída e comportamento em caso de erro. Para uma correção, escreva o teste que reproduz a falha.
2. Trace a ação da interface até o adaptador. No caminho de volta, traduza o DTO, a unidade, os nulos, a revisão e os erros antes de expor o estado.
3. Preserve rotas, gestos, atalhos, temas, modo de privacidade e contratos. Se o contrato mudar, atualize o OpenSpec antes do código e confira a mesma captura nos dois repositórios.
4. Mude o mínimo de camadas necessário. Registre o resultado e os riscos remanescentes no PR.

## Limites verificáveis

| Camada | Decisão |
|---|---|
| `app` | Composição de dependências, roteador, ciclo de sessão e efeitos entre funcionalidades. Inicialização ocorre uma vez fora de `build` |
| `core` | Componentes, tipos e utilitários independentes de funcionalidades. Conexões entre módulos ficam na composição |
| `features/*/domain` | Entidades imutáveis, casos de uso e portas em Dart puro. Sem Flutter, Dio, Firebase, persistência ou classes da apresentação |
| `features/*/data` | DTOs, mapeamento de valores, adaptadores, repositórios, cancelamento e erros tipados. Encapsular os SDKs |
| `features/*/presentation` | Widgets renderizam e emitem eventos. BLoC coordena eventos assíncronos e concorrência. Cubit gerencia estado simples. Nada de consultas, cálculos financeiros ou efeitos de rede em `build` |

Exemplo de uma consulta de extrato. A página emite a troca de período. O BLoC cancela a consulta substituída, chama o caso de uso e aceita a resposta apenas se titular, geração e consulta coincidirem. O adaptador desserializa a página. O estado diferencia carregamento inicial, vazio, erro, conteúdo completo e conteúdo parcial. Uma leitura incompleta nunca gera um total aparentemente definitivo.

- Para buscas substituíveis, use `restartable` e descarte o resultado atrasado. Para escritas ordenadas, use `sequential`. Use `droppable` somente se ignorar a repetição for correto. Transformadores de tipos de evento distintos não serializam operações entre si.
- Mantenha estados imutáveis e comparáveis. Isole reconstruções com `BlocSelector`. Use `BlocListener` para navegação e mensagens. Feche timers, assinaturas, controladores e requisições na saída do escopo que os criou.
- Nunca importe a apresentação de outra funcionalidade. Integre pelos contratos do domínio ou pela composição. Não acesse o localizador de serviços a partir de regras financeiras. Aplique a mudança à fonte de DI e regenere os arquivos afetados quando necessário.

## Sessão e dados

Exija Firebase e confirmação positiva de `/api/auth/me` com o mesmo UID antes de liberar dados privados. Use o cliente Dio compartilhado e `expectedOwnerId` nas ações privadas. Na troca de conta, invalide a geração e descarte respostas, imagens, arquivos e confirmações atrasadas. Uma negativa local de permissão mantém a sessão. Revogação global encerra o escopo privado.

Na Web, a janela de login do Google usa o domínio próprio `auth.compreinotopo.borghi.dev.br`, no `authDomain` de [firebase_options.dart](../lib/firebase_options.dart). Android e iOS não têm esse campo. O `flutterfire configure` regrava o domínio padrão: refaça a troca depois de gerar. Um [teste](../test/core/config/firebase_auth_domain_test.dart) falha enquanto ela não for feita. Os itens do console que o login exige estão no [README](../README.md).

O SDK usa `FirebaseFirestore.instanceFor` no banco nomeado. Produtos, lançamentos, posições, ajustes e metas autenticadas usam exclusivamente a API. A fila de comandos é compartilhada pela carteira e pelo importador. A confirmação exige revisão e recibo ou manifesto da mesma intenção e sessão. Preserve a versão independente de metas. Consulte [a validação da E05](e05-autoridade.md). As escolhas da Travessia ficam no campo `journey` de `/users/{uid}`, gravado direto pelo app no banco nomeado: a transação altera só a chave da mudança (`journey.incomeSteps`), confere titular e geração antes e depois e não usa cópia no aparelho. O servidor é lido uma vez por sessão. Não salve snapshots ou alertas em chaves globais. Recibo pendente usa o titular e sobrevive ao logout para recuperação exclusiva pelo autor. Falha de rede após envio exige consulta do recibo antes de repetir o comando.

Todo timer ou stream novo deve identificar o dono, a frequência, o custo em chamadas, a condição de pausa e o descarte. Mantenha no máximo uma consulta equivalente em voo. Ao retomar, verifique a validade dos dados antes de atualizar. Diferencie relógio visual de consulta remota. Meça também com aba oculta, duas sessões e reconexão.

Para fluxos periódicos use [VisibleRefreshState](../lib/core/widgets/visible_refresh.dart). Para filtros adiados use `VisibleFilterState` ou controle a visibilidade por evento no BLoC. Preserve o prazo nas trocas de aba, descarte o trabalho da sessão anterior entre chamadas e teste uma rede mais lenta que o intervalo. Siga o [ensaio da E06](e06-leituras.md#como-reproduzir) ao alterar a frequência, a política de repetição ou a retomada.

## Design e acessibilidade

- As regras do design system estão em [tokens](design-system/tokens.md), [componentes](design-system/componentes.md), [gráficos](design-system/graficos.md), [padrões](design-system/padroes.md) e [acessibilidade](design-system/acessibilidade.md). O que falta está em [pendências](design-system/pendencias.md).
- Reuse o tema `CntTheme`, `context.cntText`, os tokens semânticos e componentes do catálogo. A tipografia tem duas vozes: Bricolage Grotesque para display a partir de 16 px, no valor principal e nos títulos, e IBM Plex Sans no restante, com números tabulares. A Bricolage embarcada é recortada (239 KB, eixos `wght` 400–800, `wdth` 96–100 e `opsz` 12–96). Use IBM Plex Mono apenas nas exceções registradas em AGENTS. O grafismo da marca é a linha e o alfinete de [CntPinChart](../lib/core/widgets/cnt_pin_chart.dart).
- Cor, fonte, raio, espaço, duração e profundidade vêm de `lib/core/theme`. O [contrato visual](../openspec/contracts/design-tokens.json) é gerado do tema por `flutter test tool/design/publish_tokens.dart` e comparado em teste. O [verificador de literais](../tool/design/literals_check.cjs) mantém um inventário por arquivo que só diminui: ao retirar um valor, rode com `--update`. A paleta é conferida por [palette_check_test.dart](../test/tool/palette_check_test.dart).
- Os gráficos analíticos usam `fl_chart` pelos componentes de [cnt_analytical_charts.dart](../lib/core/widgets/cnt_analytical_charts.dart). O gráfico de mercado usa o TradingView local. Não acrescente outra biblioteca.
- Preserve a hierarquia de título, dado principal, período e ação. Diferencie indisponível, estimado e zero. Para ganhos e perdas, use sinal ou texto junto à cor. Respeite a máscara em cards, gráficos, tooltips, acessibilidade, prévias e transições.
- Teste 390, 768, 1.200 e 1.440 px nos dois temas. Verifique foco por teclado, escala de texto, contraste, leitores de tela, movimento reduzido, toque, rolagem e ausência de sobreposição. Garanta ação acessível também nas telas vazias e de erro.
- Ao mudar um componente reutilizável, atualize a história em `lib/widgetbook/stories` e as [imagens de referência](../tool/contracts/README.md#teste-de-imagem). `tool/design/catalog_check.cjs` exige as duas. Preserve a interface vigente durante refatorações. Use os testes de renderização e de interação para detectar alterações inadvertidas.

## Composição global da E07

A [barra de comandos](../lib/app/cnt_command_bar.dart) pertence ao app. Só a composição decide quais telas, blocos e ações abrir. O roteador continua calculando a visibilidade administrativa com o estado autorizado. A composição do [primeiro acesso](../lib/app/portfolio_entry.dart) fornece os destinos abaixo do controle de autenticação e no catálogo. [O componente compartilhado](../lib/core/widgets/cnt_empty_portfolio_state.dart) envia a ação a partir da página ou do contexto de origem do guia. Se a origem foi descartada, nenhuma tela é aberta.

A [densidade](../lib/core/preferences/app_density_preference.dart) é um valor compartilhado em Dart puro. O perfil reexporta o mesmo tipo para preservar os consumidores. O padrão continua sendo `confortavel`. Não criar uma cópia do enum na autenticação.

O [verificador](../tool/architecture/check.cjs) trata como erro dependências de controles em `core` para funcionalidades, app ou DI. A composição existente tem três arquivos identificados em `core/di`. Eles podem registrar serviços e blocos. Importar páginas ou widgets de apresentação ou reexportar funcionalidades por esses arquivos falha no CI. O código gerado é conferido junto das demais fontes. Funcionalidades não podem importar `app` para alcançar a barra. A verificação lê diretivas e não substitui análise semântica do Dart.

Na [primeira parte da E07](../openspec/changes/archive/2026-12-29-e07-composicao/proposal.md), 12 dependências saíram da referência. Restaram 63 acessos entre apresentações, sete ciclos diretos e dois acessos a SDK em apresentação de funcionalidades. Esses 72 registros não cobrem todos os problemas de arquitetura. Naquele recorte o diagnóstico de SDK nos controles e Cubits de `core` era separado. Preservar as restrições mesmo que uma nova ocorrência seja incluída no inventário.

Os [testes de ações](../test/core/widgets/portfolio_entry_actions_test.dart) exercitam página e guia, ambos os temas e larguras de 390, 768, 1.200 e 1.440 px. Em mudanças dessa composição, repetir também os testes de teclado, navegação, conta, privacidade, carteira vazia e Widgetbook.

## Consulta fiscal da E07

A [tela de IR](../lib/features/explore_fire_tax/presentation/pages/tax_report_page.dart) obtém um [TaxReportBloc](../lib/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart) por titular na composição. [QueryTaxReport](../lib/features/explore_fire_tax/domain/usecases/query_tax_report.dart) valida a base antes e depois da consulta. O [adaptador Dio](../lib/features/explore_fire_tax/data/repositories/dio_tax_report_repository.dart) usa o cliente autenticado, vincula titular e geração a cada operação e traduz as falhas. Manter o cálculo e as decisões fiscais na API.

- Ao trocar o ano ou a base da carteira, substituir a leitura ou conferência anterior. Um painel de uma consulta descartada não pode interromper a consulta nova. A revogação da sessão cancela as requisições e remove o relatório.
- Validar ano, exercício, revisão, data de corte, ordem dos meses e o modelo quando presente. Os bytes do informe são enviados intactos somente para a revisão e o ano abertos, com limite de 4 MiB. Uma nova tentativa após falha consulta o relatório por GET.
- Ajuste e simulação são comandos distintos. Não duplicar gravação em curso. Um conflito preserva a edição e pede recarga. Uma resposta tardia não pode confirmar sucesso em outra consulta. Cancelar a tela não desfaz uma escrita aceita pela API.
- O relatório preserva os campos heterogêneos em coleções imutáveis. `TaxData` continua como formato de leitura dos formulários, tabelas e exportações. Manter a identidade do relatório, o cenário e o resultado da simulação em tipos próprios. Nenhum cliente HTTP na apresentação.

O [recorte fiscal](../openspec/changes/archive/2026-12-29-e07-fiscal/proposal.md) retirou a dependência de Dio do antigo Cubit. Ao final do recorte fiscal restavam 71 ocorrências no verificador.

## Preferência do mercado ao vivo

O [MarketIndicesBloc](../lib/features/market_news/presentation/bloc/market_indices_bloc.dart) depende de [MacroStripPreferences](../lib/features/market_news/domain/repositories/macro_strip_preferences.dart). A preferência é local ao dispositivo e contém somente os símbolos da faixa de índices. O [adaptador](../lib/features/market_news/data/repositories/macro_strip_store.dart) mantém a chave `live_market_macro_strip_v1`. Não usar essa preferência para valores da carteira, identificação de titular ou credenciais.

A lista é copiada ao receber o evento. A normalização remove espaços externos e entradas vazias, preserva a ordem e usa os cinco símbolos padrão quando a lista fica vazia. As gravações são sequenciais. Se a tela já fechou, a conclusão de uma gravação não inicia outra consulta. A frequência de atualização e as fontes de preços não mudaram.

A [verificação da E07](../openspec/changes/archive/2026-12-29-e07-live-market/proposal.md) inclui persistência, reabertura, concorrência, fechamento e resolução da DI gerada. O verificador rejeita imports diretos dos SDKs de rede, Firebase e preferências rastreados na apresentação das funcionalidades, mesmo se adicionados ao inventário. Ao final desse recorte havia 70 ocorrências monitoradas, 63 entre apresentações e sete pares com ciclos diretos.

## IA, Importação e Exportação

A [central de arquivos](../lib/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart) recebe os BLoCs por sessão. A tela envia eventos, apresenta o progresso e solicita confirmação. Ao sair ou trocar de titular, encerre as instâncias que pertencem ao painel. A indisponibilidade da importação deve preservar a exportação.

- Implemente [seleção, compartilhamento e gravação](../lib/features/ai_import_export/domain/repositories/transfer_files.dart) em [Data](../lib/features/ai_import_export/data/services/device_transfer_files.dart). O domínio recebe um nome e uma função que abre um fluxo de bytes. Evite caminhos, objetos dos SDKs e leituras no widget. O [leitor](../lib/features/ai_import_export/domain/usecases/read_transfer_file.dart) libera a assinatura no cancelamento. Só processe arquivos completos e não vazios.
- O [BLoC de importação](../lib/features/ai_import_export/presentation/bloc/smart_import_bloc.dart) invalida o trabalho anterior antes de aceitar outro arquivo. Encaminhe o [sinal](../lib/core/contracts/cancellation_signal.dart) ao transporte de progresso e de IA. No [analista](../lib/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart), mantenha sinais separados para ativo e boletim. Preserve a falha tipada até a tela para distinguir resposta inválida de cota ou demora. Descarte retornos tardios mesmo se um adaptador ignorar o cancelamento.
- Preserve a revisão local antes de gravar. A IA de importação recebe tipo, nomes genéricos, contagens e cabeçalhos filtrados de até oito abas e 40 colunas por aba. Mantenha vazia a amostra de linhas. Confira titular e revisão na confirmação. Pare entre lotes de até 400 registros e consulte o progresso do mesmo arquivo antes de retomar. Não repita automaticamente um lote sem confirmação.
- O [BLoC de exportação](../lib/features/ai_import_export/presentation/bloc/file_export_bloc.dart) aceita uma preparação por vez. Se o usuário cancelar antes da entrega, descarte os bytes. Depois de abrir o diálogo, respeite o retorno do sistema. Diferencie entrega, cancelamento, ausência de confirmação e falha. Preserve o JSON original do backup de exclusão.
- O [verificador](../tool/architecture/check.cjs) rejeita acessos diretos a plugins na apresentação e chamadas de serviços de arquivo ou de IA nos widgets e páginas. Mantenha as [provas de cancelamento e transferência](../openspec/changes/archive/2026-12-29-e07-arquivos/proposal.md) na suíte.

## Risco e Cerrado

O [BLoC de Risco](../lib/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart) recebe eventos de carteira, aporte, edição, cancelamento, leitura e confirmação. Cada instância da página pertence a uma sessão. O estado separa origem e disponibilidade das notas (`CerradoNotesStatus`), progresso da gravação (`CerradoWriteStatus`) e `Failure`. Manter as seguintes regras.

- O [rascunho](../lib/features/risk_cerrado/domain/entities/cerrado_draft.dart) registra a base, o lote enviado e as alterações posteriores. Ao carregar ou confirmar, reaplicar só as alterações ainda pendentes. Se houver falha, reconstituir o rascunho. Voltar à nota anterior durante a confirmação também é editar.
- O [controle de nota](../lib/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart) acompanha o arraste localmente e publica o valor ao terminar. Cancelar descarta apenas o que ainda não foi enviado. Uma edição não deve recalcular o relatório de risco nem trocar a linha que está sendo editada. As métricas continuam usando o relatório da Carteira e a [prévia](../lib/features/risk_cerrado/domain/services/risk_cerrado_service.dart) mantém a ordem do resumo.
- Durante a leitura, permitir a prévia e bloquear a gravação. Durante o envio, ignorar outra confirmação e a recarga. Permitir novas edições separadas. Após falha remota, exigir releitura e confirmação explícita. Importar as notas antigas do dispositivo somente pelo comando de importação.
- O [repositório](../lib/features/risk_cerrado/data/repositories/cerrado_notes_repository_impl.dart) verifica titular e geração da sessão. O [adaptador](../lib/features/risk_cerrado/data/datasources/cerrado_notes_store.dart) lê do servidor e executa a transação no Firestore nomeado. Em cada tentativa, comparar os ativos enviados com a base daquela edição. Preservar outros ativos, inclusive os alterados em outro dispositivo. Uma cópia local não autoriza escrita.
- A [verificação de arquitetura](../tool/architecture/check.cjs) impede o antigo Cubit, o estado textual e acesso direto às notas pela tela. Repetir as [provas de Risco e Cerrado](../openspec/changes/archive/2026-12-29-e07-risco/proposal.md) a cada mudança nesses limites.

## Fontes de dados de mercado

O app fala só com a API. Quem escolhe a fonte é ela, e a chave da BRAPI fica no backend. A ordem de cada rota está na descrição do [OpenAPI](../openspec/contracts/openapi.yaml). O app mostra a origem que a resposta traz, sem deduzir outra.

| Dado | Rota | Fonte |
|---|---|---|
| Cotação e velas da B3 | `/api/market/quotes`, `/candles` | BRAPI, depois Yahoo |
| Cotação e velas de EUA, cripto, câmbio e índices de fora | as mesmas | Só Yahoo |
| Catálogo da B3 | `/api/market/catalog` | Lista da BRAPI, coletada pela API uma vez por dia |
| Catálogo de EUA e cripto | a mesma | Lista fixa da API (`preset`). O preço dela vem marcado como ilustrativo, e a [leitura do campo](../lib/core/contracts/market/live_quote_entity.dart) o recusa: a lista mostra "—" |
| Buscador de Ações BR, FIIs e Fundos Listados | `/api/market/screener` | BRAPI. Filtro, ordem e página são do servidor |
| Resultados, FII, administradores e acionistas, opções | `/api/market/financials`, `/fii`, `/ownership`, `/options` | BRAPI. Em `financials`, `source` pode trazer uma leitura anterior, como `dump` |
| Tesouro | `/api/market/treasury` | Tesouro Transparente ou BRAPI. Sem nenhuma, a lista vem vazia, com o motivo |

- **Leituras.** Resultados, FII, buscador e indicadores passam por [load_fundamentals.dart](../lib/features/market_news/domain/usecases/load_fundamentals.dart). Opções, administradores e as demais leituras de acompanhamento, por [load_follow_up.dart](../lib/features/market_news/domain/usecases/load_follow_up.dart). O tipo [Reading](../lib/core/contracts/reading.dart) separa dado pronto de dado que a fonte não tem. Falha de rede continua em `Result`.
- **Classe do ativo.** Vem do catálogo. A moeda só decide quando a classe chega vazia. `Fundos Listados` reúne FI-Infra, Fiagro, FIP e FIDC negociados em bolsa.
- **Divergência.** Quando as fontes discordam de um provento, a API avisa em `sourceNotices`, e o app mostra o aviso em Pendências.

## Mercado e notícias

- **Gráfico e referências.** O [LiveMarketBloc](../lib/features/market_news/presentation/bloc/live_market_bloc.dart) controla o gráfico e seus gestos. O [caso de uso de velas](../lib/features/market_news/domain/usecases/load_market_candles.dart) rejeita uma série cujo ativo, período ou intervalo difere do pedido. Trocar a seleção cancela a consulta anterior. Cada referência brasileira visível tem [seu BLoC](../lib/features/market_news/presentation/bloc/market_reference_bloc.dart). Descartar um cartão encerra só a sua leitura. Preservar a ponte e os testes de contrato do TradingView.
- **Preço.** A [validade](../lib/features/market_news/domain/services/quote_validity.dart) segue o limite de 24 horas da API a partir do negócio. Coleta recente não confirma negócio antigo. Se faltar a hora do negócio, a coleta ou o recebimento podem demonstrar atraso, nunca atualidade. A série confirmada prevalece sobre uma cotação da carteira vencida ou sem confirmação. O [aviso](../lib/features/market_news/presentation/widgets/quote_status_text.dart) é textual e usa um prazo local enquanto visível, sem consulta periódica. Não repassar preço vencido como cotação atual ao abrir detalhes.
- **Busca.** O [BLoC por tela](../lib/core/presentation/bloc/market_search_bloc.dart) espera 350 ms e cancela a requisição ao substituir, limpar, ocultar ou fechar. Ao voltar, retomar no máximo a última busca devida. Cancelar o transporte e recusar respostas atrasadas são garantias complementares.
- **Séries.** [MarketSeriesBloc](../lib/features/market_news/presentation/bloc/market_series_bloc.dart) controla macro, Tesouro e fluxo com pendências e falhas tipadas por seção. Repetir uma seção preserva o resultado das outras. Mudança de período retira o fluxo anterior e cancela a requisição correspondente.
- **Notícias.** [NewsFocusBloc](../lib/features/market_news/presentation/bloc/news_focus_bloc.dart) separa o feed, o Focus e o calendário. Atualizar a carteira substitui as leituras vinculadas aos tickers. A [leitura simultânea de macro e Focus](../lib/features/market_news/data/datasources/market_reads.dart) compartilha o GET somente com o mesmo cliente Dio e a mesma geração de sessão. Ao sair o último consumidor, cancelar a chamada. Ao terminar, liberar a referência. Nunca armazenar a resposta para outra sessão.
- **Alertas.** O editor permanece em Explorar e o domínio dos alertas em Mercado. A assinatura acompanha o titular autenticado. Logout, troca de titular e encerramento do BLoC devem liberar a assinatura anterior e limpar os alertas da conta ao trocar de sessão. Quem avalia é o servidor: ele grava `lastFiredAt` e `firedValue`, que o app só lê. As regras de preço e múltiplo são desligadas ao disparar; variação do dia e provento continuam ativas. Reativar grava `active` outra vez. O preço ao lado do alerta vem do catálogo e só informa.
- **Avisos.** O [BLoC de avisos](../lib/features/notices/presentation/bloc/notices_bloc.dart) mantém uma assinatura por sessão, e o sino e a caixa leem dela. Os avisos ficam em `users/{uid}/notices` e são gravados pelo servidor, com o texto pronto e só dado público de mercado. O app só marca como lido e apaga. A [composição de avisos](../lib/app/notices.dart) liga a sessão, o link `/avisos` e o toque na notificação.
- **Notificações do aparelho.** Só Web e Android. O [serviço de push](../lib/core/notifications/push_service.dart) é o único arquivo que toca o SDK, e fora dessas plataformas não o chama. A permissão é pedida só no botão "Ativar notificações" da aba Alertas. O registro em `devices` e o token são apagados antes de encerrar a sessão, com prazo. Ao mudar a versão do Firebase, atualize também [o service worker](../web/firebase-messaging-sw.js): um teste compara as duas.

A [verificação de arquitetura](../tool/architecture/check.cjs) recusa chamadas diretas nas páginas e widgets, o antigo Cubit e o acoplamento da faixa de índices ao gráfico. Conferir [cenários e reprodução](../openspec/changes/archive/2026-12-29-e07-mercado/proposal.md) ao alterar esses limites.

## Controles compartilhados

As regras do [quarto recorte da E07](../openspec/changes/archive/2026-12-29-e07-core/proposal.md) valem para `core/widgets`, `core/presentation`, `core/contracts` e `core/preferences`. Esses arquivos não devem importar nem reexportar Dio, SharedPreferences, Cloud Firestore, pacotes `firebase_*` ou implementações de `core/network` e `core/data`. A restrição inclui diretivas condicionais e vale mesmo se o inventário mudar. Ligue contratos e implementações na composição. Não use o localizador de serviços em controles.

- [DevicePreferences](../lib/core/preferences/device_preferences.dart) atende tema, máscara, acessibilidade, tamanho de página e o perfil local. Mantenha chaves e serialização no [adaptador](../lib/core/data/shared_device_preferences.dart). A ausência da chave de privacidade preserva o padrão desmascarado. Se existir com tipo inválido, mantenha a máscara. O `BlocProvider` do app cria o `PageSizeCubit` por fábrica e controla seu ciclo de vida.
- [ApiHealthProbe](../lib/core/contracts/api_health.dart) devolve o resultado e uma função de cancelamento. O [Cubit](../lib/core/presentation/cubit/api_health_cubit.dart) só publica a resposta mais recente enquanto estiver aberto. O [serviço](../lib/core/network/api_health_service.dart) traduz a resposta HTTP e as falhas.
- [AssetLogos](../lib/core/contracts/asset_logos.dart) chega ao widget por `AssetLogoScope` na [composição do app](../lib/app/app.dart). Sem o escopo, o Widgetbook exibe monogramas. O [adaptador](../lib/core/network/asset_logo_service.dart) restringe o destino à API configurada, exige sessão aprovada, desabilita redirecionamentos e permite uma repetição em 401 com token renovado. Resultados, falhas e requisições compartilhadas pertencem à geração da sessão. Não guardar 401, 403 ou ausência de token como logo inexistente.

Ao alterar os contratos, regenere a injeção e teste os registros, a reabertura das preferências, as respostas tardias e a troca de titular. Execute `node tool/architecture/check.cjs` sem atualizar a referência para esses controles.

## Dependências entre funcionalidades

O [quinto recorte da E07](../openspec/changes/archive/2026-12-29-e07-ciclos/proposal.md) eliminou os sete pares recíprocos. O [verificador](../tool/architecture/check.cjs) verifica também ciclos indiretos. Uma seta A → B indica que A usa B. A → B → C → A é proibido mesmo se os três trechos estiverem em arquivos ou camadas diferentes. Um mesmo domínio pode atender vários consumidores.

- A carteira é a origem da [curva personalizada](../lib/features/portfolio/domain/services/custom_curve_engine.dart), da [meta FIRE](../lib/features/portfolio/domain/entities/fire_goal.dart) e da [leitura dos indicadores de risco](../lib/features/portfolio/domain/services/portfolio_risk_metrics.dart). As simulações e as sugestões de aporte ficam nas funcionalidades responsáveis. [Ativos fornece as referências](../lib/features/assets/domain/entities/reference_securities.dart) e Explorar aplica seus filtros.
- Somente os tipos e o [contrato de cotações](../lib/core/contracts/market/market_quotes_repository.dart) compartilhados ficam em `core/contracts/market`. O repositório concreto e o transporte continuam em Mercado. Use contratos puros quando várias funcionalidades precisarem da mesma abstração.
- A [composição de ações de Mercado](../lib/app/market_actions.dart) liga o Raio-X, o lançamento e o resumo de IA aos respectivos destinos. A [composição da Visão Geral](../lib/app/portfolio_overview.dart) fornece somente os tickers de alertas ativos do titular e monta o painel de Mercado com a chave da conta. Mantenha essa composição também quando a entrada ocorrer pela barra de comandos.
- O [BLoC do painel](../lib/features/market_news/presentation/bloc/market_overview_bloc.dart) inicia Focus independentemente da carteira. Notícias aguardam a carteira ficar pronta. Não repetir o pedido enquanto houver uma consulta em andamento ou um resultado no painel. A troca de titular encerra o BLoC anterior. Repetir o [teste de concorrência](../test/features/market_news/market_overview_test.dart) ao alterar esse fluxo.

Execute `node tool/architecture/check.cjs` após mudar dependências. Imports, reexportações e alternativas condicionais entre funcionalidades entram no grafo. A checagem é estática e cobre as diretivas reconhecidas pelo verificador. Um ciclo falha antes da comparação do inventário. Ao concluir o quinto recorte havia 57 referências entre apresentações.

## Explorar, FIRE e fiscal

A [tela de Explorar](../lib/features/explore_fire_tax/presentation/pages/explore_page.dart) fornece dois BLoCs por instância. A tela encaminha ao Comparador os ativos do catálogo e as linhas à vista nas listas, inclusive quando um atalho seleciona o ticker antes da primeira página. Nenhum dos dois BLoCs lê o estado do outro. O [verificador](../tool/architecture/check.cjs) recusa a volta de `ExploreCubit` e chamadas diretas ao catálogo, aos perfis ou à CVM na apresentação dessa área.

- **Buscador e Radar de FIIs.** O [BLoC do catálogo](../lib/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart) mantém critérios, página e cursor por aba. Em Ações BR, FIIs e Fundos Listados, cada mudança de filtro, ordem ou página vira um pedido ao buscador da API, com espera de 400 ms, e substitui o anterior. Nas demais classes há só o [catálogo](../lib/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart), sem indicadores: ele só continua com cursor válido, e uma revisão expirada exige reiniciar pela primeira página. Repetir o pedido em curso não avança a página.
- **Perfis.** As listas não pedem perfil. [LoadExploreProfiles](../lib/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart) serve ao Comparador e à faixa de 52 semanas dos alertas, com até quatro perfis por vez. Conferir o ticker da resposta e a identidade da linha ao aplicá-la. Recusar praças homônimas sem identificação unívoca. Preservar a distinção entre valor zero e métrica ausente.
- **Comparador.** O [BLoC da comparação](../lib/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart) limita a seleção a quatro tickers únicos. Retirar um ativo descarta seus indicadores. O [caso de uso](../lib/features/explore_fire_tax/domain/usecases/compare_securities.dart) consulta perfil, demonstrações e buscador em paralelo. P/L, P/VP, DY, valor de mercado, último provento e liquidez vêm do buscador, como nas listas, e o perfil só completa o que falta: ele não traz P/VP de fundo. A linha que uma lista já trouxe é reaproveitada, e só "Atualizar indicadores" a pede de novo. Nas demonstrações, aceitar apenas o ticker pedido e as fontes `brapi`, `dump` e `dadosdemercado_api`. Resultados da comparação não alteram as linhas da busca nem o Raio-X.
- **Cancelamento.** Cada consumidor tem sua própria [leitura substituível](../lib/core/contracts/market/market_read.dart). Ao substituir ou fechar, cancelar o transporte e conferir a validade da leitura antes de publicar. O [adaptador](../lib/features/market_news/data/repositories/market_transport.dart) remove a inscrição ao terminar. Uma sequência A → B → A exige distinguir as duas leituras de A.
- **FIRE, alertas e IR.** Manter os cálculos locais no [serviço de projeção](../lib/features/explore_fire_tax/domain/services/fire_projection_service.dart) e a meta confirmada da carteira intacta. Manter o formulário em Explorar e a gravação no [BLoC de alertas](../lib/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart). Limpar os campos apenas após confirmação do mesmo pedido. Na [consulta fiscal](#consulta-fiscal-da-e07), conflito de conciliação retira o relatório. Nova tentativa repete só a leitura.

Ver [cenários e reprodução](../openspec/changes/archive/2026-12-29-e07-explorar/proposal.md).

## Proventos e extrato

O [BLoC de Proventos](../lib/features/dividends/presentation/bloc/dividends_ledger_bloc.dart) recebe uma leitura da carteira por evento. A [página](../lib/features/dividends/presentation/pages/dividends_ledger_page.dart) apresenta o resultado, envia filtros e controla a navegação. A troca de titular ou do estado de autenticação reinicia o escopo da tela. A criação do BLoC pela DI exige a consulta de mercado e não dispara tráfego.

- **Apuração.** Usar [DividendLedgerService](../lib/features/dividends/domain/services/dividend_ledger_service.dart) com o titular, o snapshot e o instante da leitura. Um livro presente, mesmo parcial ou vazio, ou entradas consolidadas dispensam a consulta de eventos. Na ausência deles, apurar a quantidade elegível na data de direito com o histórico, preservar a data de pagamento e evitar duplicações. A posição atual sozinha não prova direito histórico.
- **Revisão.** Somente a evidência gerencial válida da mesma revisão inteira do livro pode participar da conciliação. Não combinar evidências de leituras diferentes. O relatório reúne os lançamentos, direitos, parcelas, referências, totais e datas usados pelos detalhes. O saldo líquido inclui estornos. Previsões e bruto estimado em USD permanecem separados do recebido.
- **Cobertura.** Usar `DividendCoverage` do estado. Só a cobertura completa autoriza dizer que não houve lançamentos. Uma falha na carteira ou nos lotes reduz a cobertura. A ausência da informação deixa a cobertura não confirmada. O aviso de livro parcial vem de `incomeBook.complete`, que a API calcula para o histórico inteiro, e some só quando ele for verdadeiro. A opção de tentar novamente tem outra causa: a falha de uma leitura.
- **Concorrência.** [LoadDividendEvents](../lib/features/dividends/domain/usecases/load_dividend_events.dart) recebe até 12 símbolos por chamada, com limite de 60 por leitura. Validar o ticker do lote e o do evento. Dentro da mesma sessão, reaproveitar eventos públicos da mesma lista e aplicar a posição e o corte mais recentes. Ao mudar o escopo, descartar respostas tardias e interromper os lotes restantes. Não iniciar uma segunda tentativa enquanto a primeira estiver pendente.
- **Histórico.** Manter o [BLoC do extrato paginado](../lib/features/dividends/presentation/bloc/ledger_bloc.dart) separado. Ele exige a mesma revisão e o mesmo identificador de consulta entre páginas. Cobertura parcial, troca de sessão, privacidade ativa ou divergência de contagem impedem a exportação.

O [verificador de arquitetura](../tool/architecture/check.cjs) rejeita consultas diretas de eventos, apuração e acesso ao livro e à evidência pela apresentação de Proventos. Repetir as [provas da E07](../openspec/changes/archive/2026-12-29-e07-proventos/proposal.md) ao alterar este fluxo.

## Ativos e ordens

- O [Raio-X](../lib/features/assets/presentation/bloc/security_profile_bloc.dart) coordena a consulta de perfil por evento. Aceitar apenas a solicitação em curso e o ticker exibido, inclusive em A → B → A. Atualizar a cotação e o DY alvo reaproveitando o perfil. O [caso de uso de valuation](../lib/features/assets/domain/usecases/compute_valuation_usecase.dart) calcula a média dos DPA positivos finitos, P/VP, Graham, Bazin, margens e critérios de pontuação. Manter a precisão do indicador até a exibição e distinguir dado ausente de zero.
- Usar [OrderAmounts](../lib/features/assets/domain/services/order_amounts.dart) e [PrepareAssetOrder](../lib/features/assets/application/prepare_asset_order.dart) tanto na prévia quanto na confirmação. Quantidade e cotação mantêm as casas informadas. Calcular o bruto automático em BRL pelo produto decimal exato. Arredondar o bruto e as taxas separadamente uma vez, ao centavo mais próximo, com empate no par. Em USD manter o preço nativo e exigir o total da nota em BRL. Não deduzir a taxa do bruto de uma retirada.
- Em valores monetários, `1.250` representa mil duzentos e cinquenta reais. Em preço ou quantidade representa um inteiro e um quarto. Aceitar `1.250,50` com agrupamento válido. Rejeitar perdas de precisão na conversão para o contrato numérico, números não finitos, quantidade ou preço não positivos nas negociações e taxas negativas.
- Preservar a conta, o estado de autenticação e a revisão do livro da prévia. Uma mudança antes da confirmação exige nova revisão da venda. O BLoC e o transporte também verificam a revisão. Após conflito HTTP 409, reler a carteira antes de tentar novamente. Desfazer pelo ID confirmado, com a revisão vigente e uma nova chave de idempotência.
- Repetir a [jornada com respostas da API](../test/features/assets/asset_order_journey_test.dart) e os [testes de interface](../test/features/ux_phase_1_surfaces_test.dart). O [procedimento de reprodução](../openspec/changes/archive/2026-12-29-e07-ativos/proposal.md) usa apenas transações sintéticas.

## Relatórios da Carteira

A [fronteira de dados](../lib/features/portfolio/data/models/portfolio_reports_model.dart) converte a resposta em [valores imutáveis](../lib/features/portfolio/domain/entities/portfolio_reports.dart). O [leitor de gestão](../lib/features/portfolio/data/models/management_report_model.dart) valida as séries uma vez. Use os campos de `PortfolioSnapshot` e a propriedade `managementReturns` em cálculos, BLoCs e telas. Mantenha JSON, conversões e chaves do transporte na camada de dados.

| Bloco | Vínculo obrigatório |
|---|---|
| Retorno, TWR diário e Dietz mensal | Preserve a revisão textual e a data de corte do retorno. Confira escopo, método, meses e seletor. Uma série inválida não autoriza mudar de método nem adotar o histórico legado. |
| Risco | Leia apenas o bloco da raiz com a mesma revisão textual não vazia do retorno. O último mês fechado pode ser anterior ao corte diário. Preserve o tamanho da amostra e diferencie zero de métrica ausente. |
| Meses e risco estimados do ativo | Em cada mês vale o retorno confirmado (`points[].returnPct`). Sem ele, [positionMonths](../lib/features/assets/domain/services/position_returns.dart) usa o de `estimatedMonths`, com marca e motivo. Sem os dois, "—". O app não calcula taxa mensal. O acumulado é o publicado (`linkedPct`), e o produto dos meses pode ser outro. No risco, `estimate` não nulo pede o selo "Estimado", e `estimatedN` diz quantos meses da amostra são estimados. |
| Evidências de proventos | Confira escopo gerencial, listas e revisão inteira do livro. A ausência das duas chaves da raiz permite a rota legada. Indisponibilidade explícita e revisão divergente não disparam outra leitura. |
| Livro de proventos | Preserve cobertura, data e revisão de cada direito. Mantenha a identificação da parcela e o vínculo com o lançamento. |
| FIRE | Preserve a revisão da meta de renda e o período informado para a renda recebida. A revisão das metas por classe e a da projeção têm controles próprios. |

Uma leitura parcial deve substituir os blocos da anterior. Congele coleções aninhadas e mantenha zero, ausência, estimativa e lacuna distinguíveis. Dicionários de contagens e ajustes têm chaves e valores tipados. Antes de alterar o contrato, execute `node tool/architecture/check.cjs`, os [testes dos modelos](../test/features/portfolio/data/portfolio_reports_model_test.dart) e os [testes da leitura HTTP](../test/features/portfolio/data/portfolio_read_test.dart). A [proposta da E07](../openspec/changes/archive/2026-12-29-e07-relatorios/proposal.md) delimita os consumidores.

## Consumidores da Carteira

O [sexto recorte da E07](../openspec/changes/archive/2026-12-29-e07-carteira/proposal.md) eliminou as 45 referências de outras funcionalidades a `features/portfolio/presentation`. Para manter esse limite, escolha a forma de integração conforme a necessidade.

| Necessidade | Integração |
|---|---|
| Observar a carteira | Use [PortfolioFeed](../lib/shared/portfolio/portfolio_feed.dart) e selecione somente os campos de [PortfolioView](../lib/features/portfolio/application/portfolio_view.dart) usados pela tela. O fluxo é o do BLoC original. O consumidor não o fecha. |
| Atualizar | Use `PortfolioRefresh`. Uma nova tentativa manual aguarda o fim da leitura atual. Ao concluir a importação ou receber uma falha que exija atualização, use `reloadAfterImport` para substituir uma leitura iniciada antes da escrita. |
| Recalcular, recuperar ou editar | Peça o [contrato de ação](../lib/features/portfolio/application/portfolio_actions.dart) correspondente. Preserve o titular e o estado de autenticação de origem. A confirmação usa a revisão e a prévia atuais. O backup fica fora do contrato de leitura geral. |
| Lançar | Passe um [TransactionDraft](../lib/features/portfolio/application/transaction_draft.dart) pelo contrato de lançamentos. Mantenha a identificação da tentativa, a fila, o tratamento de resultado incerto e a recuperação no fluxo original. |
| Incorporar componentes | Use [filtros](../lib/shared/portfolio/portfolio_filters.dart), [gráfico](../lib/shared/portfolio/position_sparkline.dart), [estado de leitura](../lib/shared/portfolio/portfolio_read_status.dart) e [pulso visível](../lib/shared/portfolio/portfolio_quote_pulse.dart) compartilhados. Para uma UI privativa, componha na raiz, como nos [painéis de metas de Risco](../lib/app/risk_cerrado.dart). |

O [AppPortfolioScope](../lib/app/portfolio_scope.dart) usa o BLoC da DI e expõe as ações tipadas. Use o mesmo escopo nos testes. O `provider` já utilizado pelo Flutter BLoC é dependência direta para ligar seletores ao fluxo. Não crie outro BLoC, consulta, timer ou cache para replicar o estado.

O verificador bloqueia o acesso à apresentação da Carteira fora da própria camada, exceto nos imports de composição do app, DI e prévias. Também protege os contratos Dart e os controles de `shared/portfolio`. Estes só podem conhecer a API pública da Carteira, os próprios controles e os componentes autorizados de `core`. O grafo atribui ao consumidor desses controles a dependência da Carteira. Mantenha o [teste de escopo e troca de sessão](../test/app/portfolio_scope_test.dart) e execute a verificação antes de atualizar o inventário. Ao fim desse recorte as 12 referências restantes tinham outros destinos.

## Apresentações independentes

O [sétimo recorte da E07](../openspec/changes/archive/2026-12-29-e07-apresentacoes/proposal.md) zerou o [inventário monitorado](../tool/architecture/baseline.json). Uma apresentação só pode importar a apresentação de sua própria funcionalidade. As camadas de domínio, aplicação e dados também não podem servir de ponte para widgets, estados ou eventos de apresentação. O [verificador](../tool/architecture/check.cjs) analisa as diretivas de `lib`, inclusive `export`, `part`, `part of` e alternativas condicionais, e rejeita esses vínculos antes de comparar a referência.

| Quando precisar de | Caminho no projeto |
|---|---|
| Uma decisão sobre a sessão | A [composição administrativa](../lib/app/admin_panel.dart) seleciona o acesso do titular e entrega ao painel apenas espera, permissão ou restrição. O servidor continua autorizando as operações. |
| Encadear dois painéis | O painel anterior devolve a escolha. A [composição de Conta](../lib/app/account_tools.dart) confere o contexto e a identidade antes de abrir o destino pela rota de origem. |
| Abrir um lançamento ou Raio-X | Use [AssetDestinations](../lib/shared/portfolio/asset_destinations.dart) com ticker e classe ou com a posição, modo de mercado e ações de gráfico e alerta. O chamador controla o retorno e o tipo de painel. O [escopo do app](../lib/app/portfolio_scope.dart) fornece os destinos e o construtor da análise de IA. |
| Compartilhar uma busca entre telas | O [BLoC de busca](../lib/core/presentation/bloc/market_search_bloc.dart) depende apenas do contrato de mercado do núcleo. Cada tela obtém e encerra sua instância. A pesquisa deve respeitar visibilidade e descartar respostas superadas. |
| Mostrar ou editar alertas | O [BLoC de alertas](../lib/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart) pertence à tela de Explorar. A assinatura por sessão e os contadores usam a mesma instância na composição. O domínio e o repositório continuam em Mercado. |

Use `app` para ligar implementações a contratos tipados. A DI registra os BLoCs e o Widgetbook compõe as prévias. Não reexporte apresentações por essas entradas. Extraia para `core` somente comportamentos que independam de funcionalidades. Valide [os ciclos de vida dos BLoCs](../test/app/market_bloc_scope_test.dart), a origem das ações e os [retornos da Conta](../test/features/auth/presentation/widgets/account_a11y_menu_test.dart). Execute `node tool/architecture/check.cjs` com a árvore completa e mantenha `baseline.json` vazio.

## Travessia

A rota `/travessia` tem o cabeçalho e cinco abas: Linha, Topos, Renda, Hábitos e Retrospectiva. A Retrospectiva sai da leitura que já está em memória e ganha os marcos de topos quando os preços chegam. Uma aba sem fonte não aparece, porque o vazio dela afirmaria uma ausência que ninguém apurou. Acima das abas ficam até dois próximos passos. A nota da IA ainda espera uma fonte, porque a API não a devolve.

| Pedido | Onde alterar |
| --- | --- |
| Mudar ou criar um marco | [`JourneyEngine`](../lib/features/journey/domain/services/journey_engine.dart), função pura. O `id` é estável entre leituras e não leva valor nem dado pessoal. Os nomes de `JourneyKind` não mudam. |
| Mudar um número do ano | [`summarizeYear`](../lib/features/journey/domain/services/journey_year_summary.dart). Sem dado, o campo é nulo e a tela não existe. Nulo nunca vira zero. |
| Mudar a origem de um dado | [`journeyReading`](../lib/features/journey/presentation/models/journey_reading.dart) traduz a leitura da carteira para `JourneyInput`. Os saldos vêm de `WealthHistory`, a mesma da Visão geral. Os proventos vêm de `dividendsSummary`. |
| Mudar o texto de um marco | `CntVoiceCopy`, nas duas vozes. O motor só informa o tipo. |
| Ligar os dados de uma aba | `JourneySources` em [`journey_tabs.dart`](../lib/features/journey/presentation/models/journey_tabs.dart). As fontes ligadas ficam em [`journey_live_sources.dart`](../lib/features/journey/presentation/widgets/journey_live_sources.dart) e leem o Cubit do provider acima da página, montado em [`lib/app/journey.dart`](../lib/app/journey.dart). A fonte de Topos e a de Hábitos também informam o alto da página. |
| Abrir uma aba por link | `JourneyTab.path`, por exemplo `/travessia?tab=renda`. Sem aba, ou com uma que não aparece, abre a Linha. |
| Abrir o Raio-X de uma peça | [`openJourneyAsset`](../lib/app/journey_asset.dart). Um ativo já vendido abre como consulta de mercado, com a classe da última compra. |
| Mudar o espaço da Travessia em outra tela | `recall` em `PortfolioOverviewPage` e `nextStep` em `DividendsLedgerPage`, preenchidos em `lib/app`. O espaço traz o próprio respiro: vazio, não ocupa altura. |
| Mudar a regra de travessia ou de queda | [`readCrossings` e `readDrops`](../lib/features/assets/domain/services/purchase_crossing.dart), do domínio de Ativos, usadas também pelo Raio-X. |
| Mudar quais ativos são avaliados | [`tickersWithPurchases`](../lib/features/journey/domain/services/journey_tops_reading.dart). |
| Mudar a regra da constância | [`ContributionStreak`](../lib/features/journey/domain/services/contribution_streak.dart), função pura sobre os saldos mensais. Nada é gravado. |
| Mudar o que um fechamento mostra ou guarda | [`PrepareMonthClosing`](../lib/features/journey/domain/usecases/prepare_month_closing.dart) e [`ClosingRecord`](../lib/features/journey/domain/entities/month_closing.dart). O registro não leva reais nem quantidades. Um campo novo muda antes o contrato e as regras do banco. |
| Mudar a leitura da situação do imposto | [`taxGuideOf`](../lib/features/explore_fire_tax/domain/services/tax_guide.dart), do domínio de Imposto de Renda, usada pela tela de IR e pelo fechamento. |
| Mudar um próximo passo | [`journeyNext`](../lib/features/journey/domain/services/journey_next.dart), função pura com a prioridade e os limites. O texto e a ligação ficam em [`journey_next_source.dart`](../lib/features/journey/presentation/widgets/journey_next_source.dart), que não faz leitura. As ações ficam em `lib/app/journey.dart`. O passo de topo abre o Raio-X, nunca o registro de compra. |
| Mudar o que da Travessia pode ir à IA | [`buildJourneyDigest`](../lib/features/journey/domain/services/journey_digest_builder.dart). Um tipo novo de marco obriga a escolher os campos. |
| Mudar a lembrança da Visão geral | [`JourneyRecall.pick`](../lib/features/journey/domain/services/journey_recall.dart). O `id` guardado no aparelho não leva ticker, valor nem data de compra. |

A aba é montada quando é aberta pela primeira vez e continua montada, para não perder a escolha nem repetir a entrada dos grafismos.

Marcos, retrospectiva e constância não fazem requisição. Os preços têm uma leitura só, para as abas Linha e Topos e o alto da página, por [`LoadJourneyCandles`](../lib/features/journey/domain/usecases/load_journey_candles.dart):

- **Dono.** [`JourneyTopsCubit`](../lib/features/journey/presentation/bloc/journey_tops_cubit.dart), criado e encerrado por `JourneyTopsHost`. Começa com a tela visível e a carteira completa. Nenhuma aba espera por ela para abrir, só o conteúdo de Topos.
- **Frequência.** Uma leitura por sessão, sem timer nem repetição automática. "Reavaliar" e "Tentar de novo" são ações da pessoa.
- **Custo.** Uma chamada a `/api/market/candles` (5 anos, diário) por ativo comprado, no máximo 40, três por vez.
- **Memória.** Guarda a avaliação de cada ativo, e não as velas, para um titular, uma geração da sessão e uma revisão do livro. Nada vai para o aparelho.
- **Descarte.** Sair da tela, cobri-la com um painel, trocar de titular ou perder a sessão cancela o que está pendente. A volta pede só o que falta. A resposta de outra sessão é descartada.

O roteiro do fechamento lê o relatório fiscal do ano do mês, por `QueryTaxReport`:

- **Dono.** [`JourneyClosingCubit`](../lib/features/journey/presentation/bloc/journey_closing_cubit.dart), criado e encerrado com o roteiro aberto. Não compartilha a instância da tela de IR.
- **Frequência.** Só ao chegar ao passo Imposto. O que já foi conferido não é lido de novo no mesmo roteiro.
- **Custo.** Um relatório anual da API por fechamento. A aba Hábitos e a Visão geral não o pedem.
- **Descarte.** Sair do passo, seguir adiante ou fechar o roteiro cancela a leitura. Só a situação do mês é guardada. Ela é a mesma que o cartão do mês mostra em Imposto de Renda. Falha e cancelamento ficam "A conferir".

Do Firestore, a Travessia lê os degraus próprios da renda e os meses fechados, no mesmo documento e uma vez por sessão, por `JourneySettingsRepository`. A Visão geral só faz essa leitura do dia 1 ao dia 10, se o aviso do fechamento não foi dispensado. Um fechamento é gravado em transação e só aparece depois da confirmação do servidor. Degraus e fechamentos também viram marcos: a página refaz a história quando mudam. Se a leitura falha, a aba Hábitos mantém a constância e avisa, a aba Renda avisa, e o cartão "Próximo degrau" de Proventos some. Se só uma releitura falha, valem os últimos confirmados. No aparelho fica só a lista de lembranças dispensadas e de fins de sequência já mostrados (`comprei_no_topo_journey_seen`), por titular. A página observa `PortfolioFeed` e só usa `PortfolioRefresh` quando a pessoa toca em "Tentar de novo". Um dado novo deve primeiro chegar à leitura da carteira.

Sem a história inteira não há marco: a página mostra "Histórico parcial". A imagem de compartilhar não tem reais, quantidades nem tickers, e é entregue pelo contrato `TransferFiles`, ligado em [`lib/app/journey.dart`](../lib/app/journey.dart). Nenhuma funcionalidade importa `journey`. Ver os [testes](../test/features/journey).

## Bússola

A rota `/bussola` tem cinco abas: Achados, Carta, Perguntas, Espelho e E se. A tese, o último balanço e o painel "Antes de comprar" são da mesma funcionalidade, mas aparecem no Raio-X e no registro de compra. O princípio é um só: o cálculo acha, a IA narra. Com a IA desligada ou no teto do dia, tudo o que é cálculo continua.

| Pedido | Onde alterar |
| --- | --- |
| Mudar ou criar um achado | [`InsightEngine`](../lib/features/insights/domain/services/insight_engine.dart), função pura. O `id` é `tipo:assunto:período`, estável entre leituras. Os nomes de `InsightKind` não mudam, porque a API os conhece. |
| Mudar a origem de um dado dos achados | [`insightReading`](../lib/features/insights/presentation/models/insight_reading.dart) traduz a leitura da carteira para `InsightInput`. O retorno do mês vem de `managementReturns.primary` em toda a Bússola. |
| Mudar um texto calculado | `presentation/copy`, um arquivo por aba, nas duas vozes e com os mesmos números. |
| Mudar uma pergunta | [`PortfolioQuestions`](../lib/features/insights/domain/services/portfolio_questions.dart). Os fatos que a explicação pode levar estão em [`question_facts.dart`](../lib/features/insights/domain/services/question_facts.dart). |
| Mudar uma leitura do Espelho | [`BehaviorMirror`](../lib/features/insights/domain/services/behavior_mirror.dart). Descreve e não qualifica. |
| Mudar um cenário | [`WhatIfService`](../lib/features/insights/domain/services/what_if_service.dart). Mês sem índice interrompe o cenário, e nada é estimado. |
| Mudar uma linha do painel de compra | [`PurchasePreviewService`](../lib/features/insights/domain/services/purchase_preview_service.dart). Linha sem dado não aparece. |
| Mudar o que pode ir à IA | [`buildInsightDigest`](../lib/features/insights/domain/services/insight_digest_builder.dart) na carta e `questionFactsPayload` na explicação. Os nomes passam por [`isMarketCode`](../lib/features/insights/domain/services/market_code.dart). |
| Mudar a conferência do texto da IA | [`ai_text_check.dart`](../lib/features/insights/domain/services/ai_text_check.dart). O texto reprovado é descartado, sem segunda tentativa. |
| Ligar os dados de uma aba | `InsightSources` em [`insight_tabs.dart`](../lib/features/insights/presentation/models/insight_tabs.dart), com uma fonte por aba em [`lib/app/insights`](../lib/app/insights). |
| Abrir uma aba por link | `InsightTab.path`, por exemplo `/bussola?tab=carta`. Sem aba, ou com uma desconhecida, abre Achados. |
| Mudar o achado em outra tela | [`findings.dart`](../lib/app/insights/findings.dart), em `lib/app/insights`, e as peças que `lib/app` fornece à Visão geral, a Proventos, a Risco e metas e ao Raio-X. |

`insights` não importa `journey` nem a apresentação de outra funcionalidade, e nenhuma funcionalidade importa `insights`. As ligações ficam em `lib/app`.

O que é lido da rede, e por quem:

- **Achados.** [`FindingsCubit`](../lib/features/insights/presentation/bloc/findings_cubit.dart), um só para o app, fornecido por `AppFindingsScope` em `lib/app/app.dart`. Lê uma vez por sessão os achados já vistos e as teses. Os achados em si não fazem requisição. O de setor usa a exposição que Risco e metas já leu, e não existe antes disso.
- **Vacância.** Só com a aba Achados à vista, uma vez por sessão e revisão, até 40 fundos, três por vez.
- **Carta.** Ao abrir a aba, no máximo um pedido de geração por semana e por titular. Sem nada a dizer, nenhum. O pedido espera a primeira leitura das teses, e a falha dela não o impede.
- **Explicação.** Só quando a pessoa toca em "Explicar". A API guarda o texto por revisão da carteira.
- **Espelho.** Os preços são os da Travessia, por `LoadJourneyCandles`, com a memória de sessão dela. Depois da Travessia, nenhuma requisição.
- **E se.** O CDI vem com a carteira. O Ibovespa é lido uma vez, na primeira abertura da aba.
- **Tese e balanço.** Ao abrir o Raio-X. A API só chama o modelo quando há dado trimestral mais novo. O balanço de um ativo fora da carteira é pedido por botão.
- **Painel de compra.** Uma leitura da máxima de 52 semanas por ativo escolhido, cancelada na troca. Digitar não faz requisição.

Não há timer nem repetição automática. Sair da tela ou trocar de titular cancela o que está pendente, e a resposta de outra sessão é descartada. A carta, as explicações, as teses e os achados vistos ficam na conta, na API, sem valor em reais. Nada vai para o disco do aparelho. O rascunho da tese fica só em memória, em [`ThesisDrafts`](../lib/features/insights/domain/services/thesis_drafts.dart), e acaba na troca de sessão. O teto de chamadas por titular e por dia é da API, e o app só o informa.

Uma falha parcial diz o que faltou: `InsightTabReady.missing` cita o Ibovespa ou os preços de alguns ativos, e não a carteira inteira. Sem a história completa não há achado: a página mostra "Histórico parcial". Ver os [testes](../test/features/insights).

## Modo rua

O [`StreetCubit`](../lib/features/street_mode/presentation/bloc/street_cubit.dart) junta a conta, a rede e a biometria e diz se o app abre. Com o modo desligado, não lê a rede nem a biometria. Regras que valem para toda tela do modo:

- **Na dúvida, é rua.** Leitura que falha, passa de 3 segundos ou volta vazia bloqueia. Enquanto a conta não responde e não há cópia ligada no aparelho, o estado é `unknown`, nunca aberto.
- **Nada da rede em texto.** Nome e ponto de acesso viram hash com o sal da conta no próprio aparelho. Nenhum dos dois vai para log, teste ou Firestore.
- **A hora é do servidor.** O prazo do pedido não usa o relógio do aparelho. Toda gravação é transação e falha sem conexão, sem fila.
- **Biometria forte só a partir do Android 10.** Antes disso, a `androidx.biometric` 1.1.0 lê a digital por uma classe que o `androidx.core` 1.18 esvaziou. O app responde "sem biometria".
- **Plataforma.** O `NetworkReader` e o `UnlockGate` são escolhidos em [`register_module.dart`](../lib/core/di/register_module.dart). No iPhone, o modo não bloqueia.

## Aceite

Execute os [comandos de validação](../tool/contracts/README.md). Inclua pelo menos o cenário esperado e a falha que motivou a mudança. Para operações privadas, teste conta A → logout durante operação → conta B, inclusive retornos tardios. Para números financeiros, teste moeda, escala, precisão, período e valores ausentes. Uma nova ocorrência monitorada bloqueia a entrega. Corrija a dependência na origem e inclua um teste de regressão.

## Concorrência e validação das respostas

A [correção da auditoria funcional da E07](../openspec/changes/archive/2026-12-29-e07-auditoria-funcional/proposal.md) cobre três invariantes para as próximas entregas.

- **Consulta substituível.** A seleção atual é dona da assinatura. Ao trocar o ativo ou sair da tela, encerrar a assinatura e propagar o cancelamento até o transporte. Uma resposta antiga deve ser descartada mesmo que o ticker volte a ser o mesmo. Conferir também o primeiro quadro após a troca. Ver os [testes da CVM](../test/features/assets/cvm_financials_race_test.dart).
- **Resposta de IA.** Validar o conteúdo antes de publicar sucesso. Preservar a distinção entre resposta inválida, dados históricos insuficientes, cota e indisponibilidade. Ver os [testes de análise e boletim](../test/features/ai_import_export/ai_response_validation_test.dart).
- **Nota da Travessia.** O resumo [`JourneyDigest`](../lib/core/contracts/journey_digest.dart) leva só tipos de marco, datas, percentuais, contagens e tickers que o pedido já envia: até 8 marcos de 90 dias, sem reais, quantidade nem nome de degrau. A nota recebida passa por [`checkAiJourneyNote`](../lib/features/ai_import_export/domain/services/ai_journey_note_check.dart). A reprovada é descartada inteira, com o motivo, e o boletim continua válido. Quem liga as duas funcionalidades é [`JourneyNarration`](../lib/app/journey_narration.dart), em `lib/app`: monta o resumo com o que já está em memória, sem esperar nem pedir preços, e guarda a nota só em memória. A troca de sessão descarta a nota e a resposta atrasada.
- **Sessão privada.** Compartilhar somente o trabalho pendente de uma mesma conta e geração. Conferir a identidade também após a leitura. Uma conclusão antiga não pode liberar a requisição vigente. Testar as duas ordens de chegada e o novo login do mesmo titular. Ver os [testes de autorização e perfil](../test/features/auth/authorized_profile_test.dart).
