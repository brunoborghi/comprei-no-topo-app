# Delta: product-analytics

## ADDED Requirements

### Requirement: Catálogo de eventos como contrato
O app MUST manter em `openspec/contracts/analytics-events.json` todas as telas, camadas, eventos, parâmetros e propriedades do usuário que envia ao Google Analytics. Cada evento MUST trazer nome, capacidade, mudança de origem, situação, momento do disparo e parâmetros. O catálogo MUST respeitar os limites do GA4 declarados nele. Evento retirado MUST permanecer no catálogo como retirado.

#### Scenario: Evento além do limite
- **GIVEN** um evento com 26 parâmetros no catálogo
- **WHEN** o verificador roda
- **THEN** ele falha e cita o evento

#### Scenario: Evento retirado
- **GIVEN** um evento que deixou de ser enviado
- **WHEN** o catálogo é atualizado
- **THEN** o evento continua listado, com a situação retirado

### Requirement: Eventos gerados do catálogo
O código que descreve eventos, telas e camadas MUST ser gerado do catálogo. O app MUST NOT enviar evento, parâmetro ou nome de tela escrito à mão. `package:firebase_analytics` e `package:firebase_crashlytics` MUST ser importados somente em `lib/core/analytics/data/`. A camada `domain/` MUST NOT importar nada de `lib/core/analytics`.

#### Scenario: Arquivo gerado desatualizado
- **GIVEN** o catálogo alterado sem regenerar o código
- **WHEN** o gerador roda em modo de comparação
- **THEN** ele falha

#### Scenario: Import fora do lugar
- **GIVEN** um arquivo de `lib/features` que importa `package:firebase_analytics`
- **WHEN** o verificador de arquitetura roda
- **THEN** ele falha e cita o arquivo

### Requirement: Medição só em produção
O app MUST enviar dados ao Google Analytics somente quando compilado com `--dart-define=ANALYTICS=on`. Sem esse valor, a implementação registrada MUST ser a que não faz nada. Os builds de verificação do PR, o Widgetbook, a simulação de uso e os testes MUST NOT enviar dados. No Android e no iOS, a coleta MUST vir desligada por padrão na configuração nativa.

#### Scenario: Build de desenvolvimento
- **GIVEN** o app compilado sem `ANALYTICS`
- **WHEN** a pessoa navega e registra uma movimentação
- **THEN** nenhum dado é enviado

#### Scenario: Widgetbook
- **WHEN** o catálogo de telas é aberto
- **THEN** nenhum dado é enviado, ainda que compilado com `ANALYTICS=on`

### Requirement: Controle da pessoa pela conta
A medição MUST vir ligada para conta nova e para conta sem a preferência gravada. A pessoa MUST poder desligá-la em Minha conta, e a escolha MUST ser gravada no perfil da conta e valer em todos os aparelhos. Com a preferência desligada, o app MUST parar de enviar dados imediatamente e MUST remover a identidade da conta do SDK.

#### Scenario: Desligar
- **GIVEN** uma sessão autenticada com a medição ligada
- **WHEN** a pessoa desliga "Ajudar a melhorar o app"
- **THEN** `analytics_opt_out` é o último evento enviado
- **AND** nenhum evento posterior sai do aparelho

#### Scenario: Outro aparelho
- **GIVEN** a preferência desligada no celular
- **WHEN** a mesma conta entra pela Web
- **THEN** a Web não envia dados depois de ler o perfil

#### Scenario: Perfil sem o campo
- **GIVEN** um perfil gravado antes desta entrega
- **WHEN** a conta entra
- **THEN** a medição está ligada

### Requirement: Aviso único de medição
Na primeira entrada autenticada depois desta entrega, o app MUST mostrar uma vez, sem modal, o que é medido e o caminho para desligar. O aviso MUST dizer que telas, recursos usados, ativos registrados e consultados e relatórios de erro são enviados ao Google e que valores em dinheiro, quantidades, nome e e-mail não são. O "visto" MUST valer pela conta.

#### Scenario: Primeira entrada
- **GIVEN** uma conta que nunca viu o aviso
- **WHEN** a primeira tela autenticada aparece
- **THEN** o aviso é exibido com a ação "Ajustar"

#### Scenario: Segunda entrada em outro aparelho
- **GIVEN** a conta já viu o aviso no celular
- **WHEN** entra pela Web
- **THEN** o aviso não aparece

### Requirement: Identidade da conta
Com a medição ligada e a sessão autenticada, o app MUST enviar o UID do Firebase como identificador do usuário. O app MUST NOT enviar e-mail, nome ou iniciais. Ao sair ou trocar de conta, o identificador e as propriedades do usuário MUST ser limpos antes de qualquer evento da sessão seguinte.

#### Scenario: Troca de conta
- **GIVEN** a conta A autenticada
- **WHEN** a pessoa sai e entra com a conta B
- **THEN** nenhum evento da conta B carrega o identificador de A

#### Scenario: Acesso restrito
- **GIVEN** uma conta fora da lista de acesso
- **WHEN** a tela de acesso restrito aparece
- **THEN** `access_denied` é enviado sem identificador de usuário

### Requirement: Dados que nunca saem
Nenhum evento, parâmetro ou propriedade MUST carregar valor em dinheiro, quantidade, preço, peso da posição, rentabilidade, texto digitado, mensagem de erro, URL, e-mail ou nome. Contagens MUST ser enviadas em faixas. Falhas MUST ser enviadas pelo tipo. O código do ativo MAY ser enviado. O catálogo MUST NOT ter parâmetro de texto livre.

#### Scenario: Busca
- **WHEN** a pessoa digita "petr" na busca e escolhe PETR4
- **THEN** o evento carrega o grupo do resultado, o ticker e o tamanho do texto
- **AND** não carrega o texto digitado

#### Scenario: Importação
- **WHEN** uma importação de 37 linhas termina
- **THEN** o evento carrega a faixa `21-100`, não o número

#### Scenario: Parâmetro proibido no catálogo
- **GIVEN** um parâmetro chamado `amount` no catálogo
- **WHEN** o verificador roda
- **THEN** ele falha

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos ligados
- **WHEN** a pessoa usa o app
- **THEN** os eventos enviados são os mesmos de quando estão visíveis

### Requirement: Tela medida por rota, aba e estado de entrada
O app MUST enviar `screen_view` a cada mudança de tela ou de aba principal, com o nome `<tela>` ou `<tela>/<aba>` do catálogo. Enquanto a sessão não estiver autenticada, a tela MUST ser a de entrada ou a de acesso restrito, qualquer que seja a rota. O mesmo nome MUST NOT ser enviado duas vezes seguidas. Da URL, somente o código do ativo MAY virar parâmetro. O Raio-X MUST ser medido como tela.

#### Scenario: Aba na URL
- **WHEN** a pessoa abre `/travessia?tab=topos`
- **THEN** `screen_view` é enviado com o nome `travessia/topos`

#### Scenario: Entrada sobre uma rota
- **GIVEN** a URL `/ativos` e a sessão não autenticada
- **WHEN** a tela de entrada aparece
- **THEN** o nome enviado é `entrada`

#### Scenario: Busca do Extrato
- **WHEN** a pessoa abre `/extrato?q=aluguel&month=2026-11`
- **THEN** o evento não carrega `q` nem `month`

#### Scenario: Raio-X
- **WHEN** a pessoa abre o Raio-X de PETR4 e troca para a aba de movimentações
- **THEN** são enviados `raio-x/business` e depois `raio-x/movements`, com o ticker e a classe

### Requirement: Camada com identificador
Toda abertura de painel lateral, folha, diálogo e página sobreposta MUST declarar um identificador de camada do catálogo. Camadas que não são confirmação MUST enviar `surface_open` com a tela de origem. O número de camadas declaradas como confirmação e de abas declaradas sem medição MUST ser igual ao registrado na linha de base do verificador.

#### Scenario: Registrar movimentação
- **WHEN** a pessoa abre o registro a partir de Meus ativos
- **THEN** `surface_open` é enviado com `composer` e `ativos`

#### Scenario: Confirmação nova sem registro
- **GIVEN** um diálogo novo declarado como confirmação
- **WHEN** o verificador roda sem a linha de base atualizada
- **THEN** ele falha

### Requirement: Resultado de ação medido com sucesso e falha
Toda ação de valor do catálogo MUST gerar um evento quando conclui e outro, de nome diferente, quando falha. O evento MUST nascer do resultado, não do toque. Uma tentativa MUST gerar no máximo um evento de resultado. Todo Bloc e Cubit de apresentação MUST estar registrado como medido, com seus eventos, ou como dispensado, com o motivo.

#### Scenario: Movimentação confirmada
- **WHEN** uma compra de PETR4 é confirmada
- **THEN** `transaction_saved` é enviado uma vez, com a operação, o tipo, a classe e o ticker

#### Scenario: Movimentação recusada
- **WHEN** o servidor recusa a movimentação
- **THEN** `transaction_failed` é enviado
- **AND** `transaction_saved` não é

#### Scenario: Arquivo já importado
- **WHEN** a pessoa importa um arquivo que já estava na carteira
- **THEN** `import_repeated` é enviado
- **AND** `import_completed` não é

#### Scenario: Bloc novo sem decisão
- **GIVEN** um Bloc novo que não está no registro de cobertura
- **WHEN** o verificador roda
- **THEN** ele falha e cita o arquivo

### Requirement: Ação automática não medida
O app MUST NOT enviar evento de ação quando a mudança de estado não veio de uma escolha da pessoa. Isso inclui recálculo silencioso, atualização automática de cotações, preferências aplicadas ao ler o perfil e movimento do cursor sobre gráficos.

#### Scenario: Preferência lida do perfil
- **GIVEN** o tema claro gravado no perfil
- **WHEN** a conta entra num aparelho com tema escuro
- **THEN** a propriedade `theme` passa a `light`
- **AND** `preference_change` não é enviado

#### Scenario: Cursor no gráfico
- **WHEN** a pessoa move o cursor sobre o gráfico do Mercado
- **THEN** nenhum evento é enviado

### Requirement: Propriedades do usuário
O app MUST manter como propriedades do usuário as preferências de interface, a disposição da tela, a situação dos avisos no aparelho e o porte da carteira em faixas, conforme o catálogo. As propriedades MUST ser atualizadas a cada mudança.

#### Scenario: Visão
- **WHEN** a pessoa troca para a visão Técnica
- **THEN** a propriedade `lens` passa a `price`

#### Scenario: Carteira vazia
- **GIVEN** uma conta sem posições
- **WHEN** a carteira é carregada
- **THEN** `has_portfolio` é `false` e `positions_bucket` é `0`

### Requirement: Erros, exceções e tempos
O app MUST enviar `error_shown` uma vez a cada exibição de falha de carga, de aviso de conexão e de manutenção, com a tela e o tipo. MUST enviar `api_failed` depois de esgotadas as novas tentativas, com o caminho normalizado e sem identificadores. MUST enviar `app_exception` para erro não tratado, com o tipo e sem mensagem nem rastro, limitado a cinco por sessão, sem alterar o tratamento de erro existente. MUST enviar `load_timing` nos pontos do catálogo.

#### Scenario: Falha de carga
- **WHEN** a tela de Proventos mostra falha de carga e é reconstruída três vezes
- **THEN** `error_shown` é enviado uma vez

#### Scenario: Caminho com identificador
- **WHEN** a chamada a `/api/market/profile/PETR4?x=1` falha
- **THEN** o caminho enviado é `/api/market/profile/{}`

#### Scenario: Laço de erro
- **WHEN** a mesma exceção ocorre vinte vezes numa sessão
- **THEN** no máximo cinco `app_exception` são enviados

### Requirement: Relatório de erro com rastro
Em Android e iOS, o app MUST enviar ao Crashlytics o erro não tratado com o tipo e o rastro. O relatório MUST NOT carregar a mensagem do erro, texto livre nem chave com valor. O Crashlytics MUST obedecer à mesma condição de build e à mesma preferência da conta que a medição, e MUST usar o mesmo identificador de conta. Na Web, o app MUST NOT chamar o Crashlytics.

#### Scenario: Mensagem com valor
- **GIVEN** um erro cuja mensagem contém um número lido da tela
- **WHEN** o erro é registrado
- **THEN** o relatório traz o tipo do erro e o rastro
- **AND** não traz a mensagem

#### Scenario: Preferência desligada
- **GIVEN** a medição desligada na conta
- **WHEN** ocorre um erro não tratado
- **THEN** nenhum relatório é enviado

#### Scenario: Web
- **WHEN** ocorre um erro não tratado na Web
- **THEN** `app_exception` é enviado
- **AND** nenhuma chamada ao Crashlytics acontece

### Requirement: Controle local com evento próprio
Cada controle local do catálogo (período, ano, ordenação, escala, modo de lista, opção de gráfico) MUST ter o próprio evento, de nome `<controle>_change`, com o valor escolhido como único parâmetro. O evento MUST ser enviado na escolha da pessoa, e em controles contínuos somente ao fim do gesto.

#### Scenario: Período do patrimônio
- **WHEN** a pessoa troca o período do patrimônio para 12 meses
- **THEN** `wealth_period_change` é enviado com o valor `m12`

#### Scenario: Controle contínuo
- **WHEN** a pessoa arrasta um controle deslizante e solta
- **THEN** um único evento é enviado, ao soltar

### Requirement: Eventos do servidor no catálogo
Os eventos que a API envia ao Google Analytics MUST constar do mesmo catálogo, marcados com a origem servidor. O gerador MUST publicar a lista desses eventos e de seus parâmetros num arquivo que a API copia para os testes dela. O verificador do app MUST NOT exigir uso em `lib/` para eventos de origem servidor.

#### Scenario: Evento de servidor sem uso no app
- **GIVEN** `notice_sent` no catálogo com origem servidor
- **WHEN** o verificador roda
- **THEN** ele passa sem uso do evento em `lib/`

#### Scenario: Lista para a API
- **WHEN** o gerador roda
- **THEN** o arquivo de eventos do servidor traz `notice_sent`, `server_job_completed` e `server_job_failed` com seus parâmetros

### Requirement: Medição não bloqueia a interface
Registrar um evento MUST NOT atrasar nem interromper a ação da pessoa. Falha do SDK MUST NOT chegar à interface. Nenhuma medição MUST ocorrer dentro de `Widget.build()`.

#### Scenario: SDK com erro
- **GIVEN** o SDK lançando erro a cada chamada
- **WHEN** a pessoa registra uma movimentação
- **THEN** o registro conclui normalmente

### Requirement: Widget do Android medido
O widget do Android MUST enviar evento ao ser adicionado, ao ser removido e na troca de cartão, e o app MUST enviar evento ao ser aberto pelo widget. O widget MUST respeitar a mesma condição de build e a mesma preferência da conta.

#### Scenario: Medição desligada na conta
- **GIVEN** a preferência desligada
- **WHEN** a pessoa troca de cartão no widget
- **THEN** nenhum dado é enviado

### Requirement: Painel de produto
A propriedade GA4 MUST ter uma coleção de relatórios "Produto" com os tópicos Uso, Ativação, Recursos, Qualidade e Servidor, e as Explorações de funil de ativação, retenção, adoção de recursos, aviso até a abertura, caminhos e qualidade por versão. Toda dimensão e métrica do catálogo MUST estar registrada como definição personalizada. As consultas do BigQuery MUST ficar versionadas no repositório.

#### Scenario: Dimensão nova
- **GIVEN** um parâmetro novo no catálogo marcado como dimensão
- **WHEN** o verificador roda com `--console`
- **THEN** ele lista a dimensão como pendente de registro

#### Scenario: Funil de ativação
- **WHEN** o titular abre a Exploração de ativação
- **THEN** vê quantas contas entraram, abriram o registro ou a importação, criaram a primeira carteira e voltaram em outro dia
