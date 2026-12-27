# Produção da API · 24/12/2026

O [PR 23](https://github.com/brunoborghi/comprei-no-topo-api/pull/23) entrou na main em [8a8d4d9](https://github.com/brunoborghi/comprei-no-topo-api/commit/8a8d4d9db8deae85121038f3950e0c940c2a21bb). Árvore idêntica ao código testado em 93042c4. [Workflow de produção](https://github.com/brunoborghi/comprei-no-topo-api/actions/runs/51561844773). Serviço comprei-no-topo-api-dotnet10 em us-west2, projeto comprei-no-topo-api, banco (default). Revisão anterior 00028-74l com 100% do tráfego. Para reversão, seguir RELEASE-24.md e conferir se a versão anterior precisa de ajustes de configuração.

## Pré-verificação

- As consultas de grupo portfolioBackups e parts ordenadas por nome passaram em modo de leitura no banco alvo. A amostra inicial não encontrou transferências interrompidas.
- O serviço anterior não tinha volume financeiro nem os cinco hashes configurados. No diretório reservado, os cinco JSON passaram na comparação SHA-256 com seus pinos. G tem 1.632 registros, H referencia G, I e J referenciam H e K referencia J. I tem 1.691 pontos, J tem 1.338 competências e K tem 203 nacionais e 300 estrangeiras. Corte em 20/12/2026. A presença dos arquivos locais não comprova ativação remota.
- Projeção de leitura anterior ao deploy com um resumo contendo percentual agregado, sem returnsV1 embutido ou documento de retornos separado. Um percentual agregado não é uma série mensal. A leitura GET com resumo já salvo não recalcula o histórico. A reconciliação atualiza também posições e requer sessão autorizada.

## Resultado da publicação

O workflow concluiu restore, build, testes, deploy e health com sucesso. A revisão 00029-hkg recebeu o código. A revisão 00030-6q7 executou diagnose e a 00031-2lb recebeu 100% do tráfego com Portfolio__Maintenance=recover. Sem purge. Health respondeu 200, portfolio e portfolio/income-evidence responderam 401 sem sessão. Na consulta inicial das revisões de diagnóstico e recuperação não houve registros de manutenção, erro ou 5xx no filtro do Cloud Logging. Não houve transferência pendente que permitisse medir retomada real. Não simular falha na carteira do usuário.

A escala mínima continua zero, sem garantia de CPU entre requisições. O worker inicia com a API e tenta nova varredura a cada minuto de execução. Decisão aprovada pelo usuário em 24/12/2026. Manter escala a zero e retomar a varredura ao iniciar a API com novo tráfego, sem contratar CPU contínua nem instância mínima. A primeira requisição não garante a conclusão da recuperação. Verificar a variável novamente a cada publicação.

Depois do deploy, o banco manteve um percentual agregado finito e zero relatórios mensais, inclusive embutidos. Isso não comprova exatidão financeira nem retorno autenticado. Não foram enviados arquivos privados, instalados arquivos de mercado ou alteradas posições. Para ativação mensal faltam disponibilizar os cinco arquivos de mercado em volume protegido com hashes, reconciliar com sessão autorizada e conferir GET autenticado, revisão e cobertura da conta.

O replay reservado posdeploy23 no emulador, com a mesma árvore do merge, passou com 79 meses utilizáveis de 82, 77 com estimativa, 880 pares incluídos e 170 adiados por RDB. Essa evidência é local. O aceite mensal em produção continua pendente.

## Instalação financeira · revisão 00032-led

Após autorização, os cinco JSON de mercado foram enviados ao bucket privado comprei-no-topo-api-market-213953763714-us-west2, com acesso uniforme e prevenção de acesso público aplicada. Listagem com cinco objetos e SHA-256 de cada download igual ao pino local. Nenhum extrato ou replay foi enviado. A identidade de execução já tinha acesso no projeto. Nenhum papel foi acrescentado. O papel Editor preexistente merece revisão de privilégio mínimo em atividade separada.

A revisão 00032-led recebeu os cinco pinos e o volume somente leitura em /mnt/market24. Conferidos sem tráfego o health 200, carteira e evidências 401 sem sessão, modo recover e hashes. Após promoção, 100% do tráfego na revisão, health 200 e ambas as rotas privadas 401 sem sessão. Escala a zero preservada, sem purge. Para reverter apenas a instalação, usar a revisão 00031-2lb. Reversão de tráfego não desfaz uma reconciliação. Confirmar os pinos e o volume em futuros deploys.

O teste de saúde não carrega todos os arquivos sob demanda. Pendente validar POST /api/v1/portfolio/reconcile e GET autenticado na conta proprietária. Não promover as métricas do emulador a resultado da carteira.

Verificação de 24/12/2026 às 10h19 UTC. Sem POST de reconciliação nos registros consultados e nenhum relatório mensal separado no Firestore. Firebase recusou o alias curto do Cloud Run com auth/unauthorized-domain. Usar o endereço regional já autorizado comprei-no-topo-api-dotnet10-213953763714.us-west2.run.app para o login. Pendente retorno OAuth e conferência da projeção após a reconciliação. Nenhuma alteração de IAM, Firebase ou interface.

## Reconciliação confirmada · 24/12/2026, 10h21 UTC

Esta verificação substitui as pendências de instalação e autenticação acima. Na revisão 00032-led, a autorização regional e a troca OAuth responderam 200 às 10h20min41s UTC. O GET inicial retornou 200. O Cloud Logging registrou um POST /api/v1/portfolio/reconcile iniciado às 10h20min44s com resposta 200. Os GETs seguintes, atual e por returnsRevision, responderam 200 às 10h21min23s e 10h21min25s. Não houve repetição do POST.

A comparação das transações ordenadas antes e depois foi idêntica. O relatório e managementComparison foram idênticos na releitura. A revisão do recorte coincide com a do relatório, qualityVersion 1 e managementOnly verdadeiro. Em cada mês parcial, estimados não excedem incluídos, as exclusões conferem com os motivos e somente meses com instrumentos elegíveis recebem taxa.

No Firestore, separateReturns verdadeiro, mesma projectionRevision no resumo e no documento de retornos e dividendRelease igual ao pino G. Esse campo é interno e omitido do JSON HTTP. A leitura do relatório comprimido confirmou modified_dietz_monthly de março de 2020 a dezembro de 2026.

| Verificação | Produção |
|---|---|
| Meses com taxa parcial | 79 de 82, dos quais 77 com estimativa |
| Sem taxa | Abril, maio e junho de 2020 |
| Taxa integral | 0 de 82. Motivo inicial income_coverage em 61 e split_basis em 21 |
| Novembro e dezembro de 2026 | 4 de 43 e 2 de 46 instrumentos incluídos, respectivamente, contando adiados no denominador |

O percentual total anteriormente presente deixou de ser informado no resumo e no GET. O último mês não tem taxa encadeada integral. Não substituir por zero nem compor as taxas parciais. A presença em 79 competências não mede cobertura patrimonial. A composição real difere do replay K, que utiliza outra base e apresenta também contagens sem RDB. Investigar proventos e bases de desdobramento antes do aceite integral. Validação técnica de persistência e consistência, sem certificação independente dos valores ou validação de tela.

## Publicação do cenário sem RDB · PR 24

[PR 24](https://github.com/brunoborghi/comprei-no-topo-api/pull/24) integrado à main em [260b6e7](https://github.com/brunoborghi/comprei-no-topo-api/commit/260b6e7594d3336a31c6de30d6fd74b2519e5167). A árvore coincide com ffaaa69 aprovado pelo [CI](https://github.com/brunoborghi/comprei-no-topo-api/actions/runs/51568140508). [Workflow do Cloud Run](https://github.com/brunoborghi/comprei-no-topo-api/actions/runs/51568699906). Revisão de retorno anterior 00032-led, com volume de mercado somente leitura, cinco pinos, escala a zero e recover. A reversão do tráfego não altera projeções persistidas.

O verificador de produção compara o histórico antes e depois, a revisão corrente e a selecionada, a sequência de março de 2020 a dezembro de 2026, a presença de taxas e acumulados e as contagens de instrumentos e RDBs por mês a partir de returns.instruments. O acumulado é recomposto por produto dos fatores mensais com tolerância de 0,000000000001 ponto percentual. Essa verificação mede consistência interna e não substitui a comparação com extratos independentes.

O deploy concluiu com êxito. A revisão 00033-h6n serve 100% do tráfego com o SHA do merge, cinco hashes conferidos, montagem /mnt/market24 somente leitura, recover e escala a zero preservados. Endpoint de saúde 200, carteira e evidência de renda 401 sem sessão. Sem erros no filtro inicial do Cloud Logging. Após publicação e antes da reconciliação, o documento separado do Firestore continuava na revisão do resumo, com pino G conferido e sem managementScope. Pendente autorização OAuth regional para atualizar e validar a projeção.

## Produção · reconciliação do PR 24 antes da limpeza

24/12/2026, revisão 00033-h6n. O Cloud Logging registrou um POST /api/v1/portfolio/reconcile às 10h53min37s UTC com resposta 200. GET antes e depois e releitura por revisão com 200. A revisão mudou, o histórico de 1.686 operações permaneceu idêntico e a releitura foi estável. O documento de retornos separado no Firestore coincide com a revisão do resumo e o pino G foi conferido.

- Cenário portfolio_ex_rdb com managementOnly verdadeiro. Março de 2020 a dezembro de 2026 sem lacunas. 82 taxas e 82 acumulados estimados, dezembro provisório. O produto dos fatores confere com o acumulado em todos os meses. A série observada permanece sem percentual integral.
- A composição por competência foi conferida contra os instrumentos. 2.594 pares incluídos, 170 pares RDB adiados. CDI comum em 80 meses, exceto março de 2020 e dezembro de 2026. Alguma posição usa custo em 79 meses. A cobertura não certifica preços de mercado.
- Auditoria das chaves externas contra a referência reservada integral6. 1.682 chaves inv10 distintas conferem com a referência. Quatro compras extras em dezembro de 2026, sem chave externa, com marca TESTE e cada uma isolada em um instrumento fora da referência. Cópia local DPAPI com leitura de verificação. Pendente excluir somente essas quatro por revisão, reconciliar de novo e confirmar o resultado limpo. Manter os RDBs importados no histórico.

A revisão automática de autorização bloqueou o comando de exclusão antes de iniciar. Nenhuma compra foi removida. A limpeza exige confirmação explícita do titular sobre as quatro compras de teste, seguida de autorização da API.

## Limpeza autorizada pelo titular em 24/12/2026

Autorizada explicitamente a exclusão definitiva apenas das quatro compras TESTE de dezembro de 2026. Antes da execução, a cópia DPAPI foi decriptada em memória e conferida por identidade e versão dos quatro documentos. Confirmadas 1.682 chaves distintas da referência e quatro operações sem chave, fora de RDB, em instrumentos isolados. A autorização substitui o bloqueio anterior. A conclusão depende dos recibos e da validação após reconciliação.

## Aceite técnico após a limpeza · 24/12/2026 às 11h04 UTC

Resultado final da revisão 00033-h6n. Esta evidência encerra as pendências anteriores de exclusão e reconciliação da conta.

- O Cloud Logging registrou quatro DELETE com HTTP 200 entre 11h04min05s e 11h04min08s, com chave de idempotência e revisão esperada por operação. O GET seguinte confirmou o avanço de quatro revisões e exatamente os IDs das operações a preservar.
- Um POST de reconciliação às 11h04min11s respondeu 200. Os GETs corrente e por revisão às 11h04min13s e 11h04min15s retornaram 200 e relatórios idênticos. A revisão mudou. A comparação campo a campo das 1.682 transações remanescentes antes e depois confirmou igualdade.
- Leitura independente do Firestore após reconciliação confirmou ausência dos quatro IDs da cópia DPAPI, 1.682 chaves correspondentes a integral6, zero faltantes e zero extras. Foram mantidas 1.091 movimentações de RDB no histórico. Nenhum reset foi executado.
- Documento de retornos separado, revisão alinhada ao resumo e pino G correspondente. Escopo portfolio_ex_rdb com managementOnly verdadeiro. De março de 2020 a dezembro de 2026, as 82 taxas mensais e os 82 acumulados são estimados, sem bloqueios. O calendário e a composição por competência conferem com as séries individuais. O produto dos fatores mensais confere com cada acumulado na tolerância de 10⁻¹² ponto percentual.
- O universo caiu de 2.594 para 2.590 pares instrumento e competência. Permanecem 170 pares RDB fora do cálculo. Dezembro de 2026 é provisório. CDI e carteira têm 80 meses em janela comum, exceto março de 2020 e dezembro de 2026. Em 79 meses pelo menos um instrumento usa custo como estimativa. Três competências sinalizam encerramento por arredondamento.
- A taxa integral observada permanece ausente. O aceite confirma a consistência técnica da série gerencial. A comparação independente dos percentuais com o Investidor 10 permanece aberta. Sem alteração de frontend.
