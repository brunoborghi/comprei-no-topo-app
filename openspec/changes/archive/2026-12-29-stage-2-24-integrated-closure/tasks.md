# Etapa 2 · 24 · Plano de execução

Começar em 1.1. Consultar [inventário](pendencias.md), [decisões](design.md) e [evidências](evidencias.md). Os itens abaixo agrupam ações. Cada tarefa de origem precisa de sua própria decisão. Se uma frente depender de insumo externo, registrar o impedimento e avançar nas independentes.

Os itens marcados nas seções 1 e 2 indicam execução local na API. Ver [continuidade](continuidade.md), [operação](operacao-api.md) e [matriz de publicação](matriz.md). O encerramento físico foi do host de teste da API. A homologação nativa e os limites de produção seguem separados.

## 1. P0 · Preparar e reproduzir

- [x] 1.1 Ler AGENTS.md, proposta, design e ambos os deltas. Conferir estado de API, app e Web, contratos vigentes e alterações locais. Executar node openspec/changes/archive/2026-12-29-stage-2-23-acceptance/gerar.cjs --check no app e comparar inventário com checklists atuais.
- [x] 1.2 Fixar ambiente, massas, política de retenção vigente e orçamentos de tempo e consumo. Reproduzir abandono de clearing e restoring sem cliente, expiração durante limpeza e disputa com descarte. Não executar reset na carteira real.
- [x] 1.3 Mapear leitores privilegiados, índices, executores existentes, mecanismos de pausa e possibilidade de execução sem tráfego. Registrar alternativa e impedimento se houver custo adicional.

## 2. P0 · Continuidade e retenção da 05

- [x] 2.1 Implementar descoberta e retomada autônoma de operações admitidas, com progresso por titular e limites por ciclo. Não converter preparação abandonada em nova autorização para zerar.
- [x] 2.2 Testar corrida entre dois executores e cliente, perda de posse, duplicidade, parte ausente, selo inválido, chave de outra conta e revisão posterior. Registrar contenção e procedimento de recuperação manual.
- [x] 2.3 Encerrar fisicamente o processo antes e depois de commits, inclusive lote 25 e último lote. Reiniciar com cliente ausente e repetir confirmação. Conferir 401, 850, 5.001 e 20.000 compras, revisão, histórico, recibos e trava liberada.
- [x] 2.4 Garantir janela efetiva após cleared. Validar vencimento antes, durante e depois de cada fase, política desabilitada e mudança de prazo. Provar compatibilidade com manifestos antigos e integridade do selo.
- [x] 2.5 Implementar descarte elegível e retomável, exclusão de partes e detecção de órfãos. Simular disputa com restauração e interrupção do descarte. Conferir auditoria mínima e ausência de perda entre contas.

## 3. P0 · Integridade e operação das demais frentes

Rodada local da API. [3.1 · Benchmark, consultas e contratos](desempenho-api.md) e [3.2–3.5 · Operação](operacao-api.md). As tarefas 3.2 e 3.3 ainda dependem de clientes reais, regras e encerramento nativo. A aprovação de produção continua separada.

- [x] 3.1 01–02 e 05. Comparar contratos públicos e clientes, investigar NU1903 e NU1510, medir leitura e recuperação antes/depois, otimizar alocações e revalidar o caminho sem resumo. Anexar benchmark e índices do banco nomeado.
- [ ] 3.2 03–05. Duas contas e duas sessões autenticadas, com proprietário, terceiro e anônimo. Verificar regras Firestore, API, Node, Flutter, caches, máscara, logs, cota e séries oficiais antes, durante e após recuperação.
- [ ] 3.3 04–06. Perder conexão após confirmação, fechar aplicativo e reiniciar servidor. Conferir chave, revisão e recibo. Importar conversões e duplicatas, retomar em 800 de 850, editar em outra sessão, comparar hashes, lote, posições e exportação.
- [x] 3.4 07. Duas prévias administrativas, resposta tardia, cancelamento, retificação, confirmação repetida e negativa para usuário comum em ambiente isolado.
- [x] 3.5 08. Preservar contenção de saída fiscal e regras no backend. Registrar o que depende de prova independente na seção 5.

## 4. P1 e P2 · Domínios da carteira

Provas técnicas concluídas nesta rodada. [4.1–4.2 · Critérios de cobertura e função de menor guardrail](guardrails-api.md), [4.1 · CSV e backup da mesma massa](desempenho-api.md) e [4.3–4.4 · Domínios da API](dominios-api.md). Manter abertos os critérios agrupados até validar interfaces, fontes e premissas independentes da [matriz](matriz.md).

- [ ] 4.1 09–13. Aplicar os critérios individuais da matriz para identidade temporal, séries, direitos, extrato e precificação. Conferir paginação, conversões e retificações. Cruzar API, projeção, Flutter, CSV e backup da mesma massa grande.
- [ ] 4.2 14a–e. Preparar certificação técnica das fontes, vigência, ISIN, competências sem distribuição, direitos nacionais e internacionais e separação da PTAX. Manter a decisão financeira para a seção 5.
- [ ] 4.3 16–20. Homologar catálogo, fundamentos, atualidade, notícias, agenda, edição concorrente de conta e metas. Conferir lacunas, validade, retorno e isolamento.
- [ ] 4.4 21–22. Validar séries de risco, amostras, IBOV, durações e cenários FIRE com premissas independentes. Repetir controles de desativação e preservação das preferências.

## 5. Aceite financeiro e fiscal independente · somente na rodada reservada

[Replay K e repetição determinística](referencia-k-24.md) e [regra de fonte oficial única](fonte-oficial.md). 5.1 indica reprodução técnica. O [escopo gerencial revisado](gerencial-24.md) adia RDB e informes por exercício. A [validação fiscal independente](fiscal-24.md) permanece separada.

- [x] 5.1 14. Retomar a [referência K](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md) sem ajustar o motor para reproduzir o controle externo. Conferir 1.682 movimentos e 1.259 pagamentos. Referência anterior de 980 compatíveis e 279 pendentes. Os 321 casos são outro recorte.
- [x] 5.2 Investigar as lacunas por janela, classe e ativo. Aceitar termos oficiais de IRDM11 e PTAX sem comprovante pessoal no recorte gerencial. Adiar RDBs e distinguir estimativas, pontos verificados e indisponíveis.
- [ ] 5.3 08 e 15. Confrontar resgates e baixas parciais, dois CDBs do mesmo emissor, prejuízos e regimes. Revisar os casos sinalizados de DARF de renda fixa e quantidade de CDB em Bens e Direitos. Validar exportações e manter estimativas fora do IRPF.

## 6. Experiência e aceite final da 23

[Controles, custo modelado e reversão](fechamento-24.md). Provas e impedimentos por escopo na [matriz](matriz.md). Não inferir aprovação de cliente a partir do teste da API.

- [ ] 6.1 23/2.3. Tratar os 33 itens de UX e cruzar escopos aplicáveis com 360, 390, 1200 e 1440, Papel quente e Grafite sóbrio, convidado, comum e administrador autorizado. Separar Web React, Flutter Web e dispositivo nativo. Conferir foco, teclado, acessibilidade, máscara, skeleton, vazio, falha, retomada e retorno.
- [ ] 6.2 23/2.2 e 3.4. Fechar diferenças de dados, custo de leitura, escrita, cache e recuperação com telemetria autorizada. Registrar custo mensal e decisões externas pendentes.
- [ ] 6.3 23/3.5. Ensaiar reversão por domínio, inclusive versão anterior com transferências em andamento. Preservar operações, auditoria, recibos e controle de acesso.
- [x] 6.4 Consolidar evidências por linha, executar controles de aceite, revisar fontes e regenerar a matriz da 23 sem sobrescrever as medições históricas. Conferir cobertura e justificativas para escopos inaplicáveis.
- [x] 6.5 Rodar suites afetadas, verificador de contratos, git diff --check nos três repositórios e openspec validate stage-2-24-integrated-closure --strict. Revalidar a 23 e todas as changes alteradas. Arquivar somente entregas com aprovação específica.

## Publicação da API · 24/12/2026

[Reconciliação e releitura em produção](producao-api-24.md). PR 23 integrado, cinco arquivos de mercado instalados na revisão 00032-led com 100% do tráfego. Escala a zero preservada, recover ativo enquanto a API executa e descarte desligado. Login regional concluído. Sem mudança de interface, IAM ou Firebase.
- [x] 5.2 · Validar POST único, histórico preservado, GET atual e por revisão, persistência e cobertura mensal em produção.

Aceite técnico da comparação mensal parcial em produção. 79 de 82 meses com taxa, 77 com estimativa. Abril a junho de 2020 indisponíveis. Zero meses integrais e percentual total ausente após reconciliação. Pendentes cobertura de proventos e base de desdobramentos, aceite financeiro integral e verificação visual.

## Extensão de 5.2 · cenário integral estimado sem RDB

[Decisões e evidências locais das seis frentes](integral-gerencial-24.md). As marcações abaixo indicam execução técnica no replay K.

- [x] A. Separar o cenário gerencial da série observada e do recorte parcial e impedir composição de subconjuntos variáveis.
- [x] B. Tratar conversões pareadas, base de desdobramento e arredondamento restrito de saída em USD com testes negativos.
- [x] C. Estimar por competência com livro completo, PTAX e pagamentos conhecidos, sem duplicar direitos vinculados.
- [x] D. Usar referência documental, preço anterior elegível ou custo remanescente identificado e medir a dependência dessa hipótese.
- [x] E. Expor série e acumulado sem RDB, qualidade, competência provisória e janela comum ao CDI.
- [x] F. Repetir a referência K, persistência, GET, comparação decimal e controle de direitos. Confirmados 82 meses com taxa e acumulado estimados no emulador.
- [x] Publicar a [versão aprovada no PR 24](producao-api-24.md) e validar configuração, tráfego, saúde e proteção de rotas.
- [x] Reconciliar e validar a [série gerencial de 82 meses sem RDB em produção](producao-api-24.md).
- [x] Remover quatro compras TESTE fora da referência, preservar as 1.682 importadas e revalidar a carteira limpa.
- [x] Comparar em [ensaio de cotização diária](cotizacao-24.md) o início da carteira, Dietz e preços históricos de março a agosto de 2020.
- [x] Conferir 1.091 operações e aplicar cinco saldos dos RDBs do Investidor 10 no ensaio privado de 20/12.
- [x] Implementar TWR diário na API com Dietz de controle e comparar [82 competências](twr-diario-24.md) preservando a série anterior.
- [x] Adotar [TWR principal e Dietz comparável](twr-principal-24.md), auditar pagamentos e medir sensibilidade das seis diferenças.
- [x] Integrar leitura privada por titular à API, testar exclusão e alteração do histórico e validar a consolidação local com 169 preços adicionais.
- [ ] Reconciliar cinco diferenças acima de 1 p.p., previdência, eventos, proventos e calendários. Repetir dezembro com corte comum.
- [ ] Confrontar saldos e resgates com o extrato Nubank quando disponível. Manter a referência inicial versionada.
- [x] Gerar manifesto do histórico persistido, integrar [PR 26 e ativar os arquivos privados](publicacao-twr-26.md) em produção.
- [x] Reconciliar e validar a [revisão 8 em produção](publicacao-twr-26.md) com TWR e Dietz incluindo RDB nas 82 competências.
- [x] [Reproduzir a revisão 8 e investigar os cinco desvios](investigacao-r8.md), conferir pagamentos, preços e contagem de CDI em produto-dia.
- [ ] Atualizar o arquivo diário após validação e revalidar dezembro com corte comum. Expor última cotação por fonte, última taxa e datas de CDI ausente.
- [x] Rastrear oito pernas de conversão gravadas como negociação e validar localmente os quatro pares.
- [x] [Publicar a API e ativar o manifesto de conversões](publicacao-gerencial-27.md) após validação de integridade e titular.
- [x] Verificar a tabela de 82 meses no Flutter com a reprodução local nos dois tamanhos.
- [x] [Reconciliar após a ativação e validar a revisão 9](publicacao-gerencial-27.md) no Flutter com as 1.682 movimentações e os 82 meses de TWR e Dietz com RDB.
- [x] [Isolar o efeito das cotações e do CDI](cotacoes-e-pendencias.md) na diferença de 2,329845 p.p. da revisão 9.
- [x] Persistir fechamentos por símbolo no Firestore e testar a leitura em outro processo sem provedor.
- [x] Carregar TWR automaticamente, simplificar a Visão Geral e agrupar pendências com orientação no Flutter.
- [x] Compilar Flutter Web em branch isolada, servir no localhost e verificar login e CORS com a API regional.
- [ ] Revisar Visão Geral e Pendências no localhost:7358 antes de integrar os PRs e publicar.
- [ ] Após publicação, medir cobertura por símbolo, confirmar a recuperação após troca de instância e revalidar a carteira. A causa operacional de cada ausência em 23/12 permanece em aberto.
- [ ] Conferir as parcelas deslocadas de VRTA11 e BBAS3, as seis chaves exclusivas em dez/25 e a parcela adicional de EGIE3.
- [ ] Conferir a precisão contra referência independente e priorizar preços que substituam o custo.
- [x] Aplicar a [diretriz gerencial no Flutter e na API](gerencial-flutter-api.md), validar os acumulados no leitor Dart e testar atualização de mercado, CDI e comparação de pagamentos.
- [ ] Validar atualização de mercado com provedores reais, leitura em dispositivo autenticado e persistência após reinício.
- [x] Restaurar os dois gráficos e os cards da Visão Geral. Testar a exibição de capital com saldo parcial e manter o TWR automático.
- [x] Recuperar 81 saldos gerenciais com RDB na API local e conferir 82 meses no Flutter autenticado, com gráfico único e CDI e IPCA no card.
- [ ] Conciliar o KPI parcial de posições atuais com o valor gerencial no gráfico e conferir a persistência dos 82 pontos depois do deploy autorizado.
