# Etapa 2 · 24 · Plano de execução

Começar em 1.1. Consultar [inventário](pendencias.md), [decisões](design.md) e [evidências](evidencias.md). Os itens abaixo agrupam ações. Cada tarefa de origem precisa de sua própria decisão. Se uma frente depender de insumo externo, registrar o impedimento e avançar nas independentes.

## 1. P0 · Preparar e reproduzir

- [ ] 1.1 Ler AGENTS.md, proposta, design e ambos os deltas. Conferir estado de API, app e Web, contratos vigentes e alterações locais. Executar node openspec/changes/stage-2-23-acceptance/gerar.cjs --check no app e comparar inventário com checklists atuais.
- [ ] 1.2 Fixar ambiente, massas, política de retenção vigente e orçamentos de tempo e consumo. Reproduzir abandono de clearing e restoring sem cliente, expiração durante limpeza e disputa com descarte. Não executar reset na carteira real.
- [ ] 1.3 Mapear leitores privilegiados, índices, executores existentes, mecanismos de pausa e possibilidade de execução sem tráfego. Registrar alternativa e impedimento se houver custo adicional.

## 2. P0 · Continuidade e retenção da 05

- [ ] 2.1 Implementar descoberta e retomada autônoma de operações admitidas, com progresso por titular e limites por ciclo. Não converter preparação abandonada em nova autorização para zerar.
- [ ] 2.2 Testar corrida entre dois executores e cliente, perda de posse, duplicidade, parte ausente, selo inválido, chave de outra conta e revisão posterior. Registrar contenção e procedimento de recuperação manual.
- [ ] 2.3 Encerrar fisicamente o processo antes e depois de commits, inclusive lote 25 e último lote. Reiniciar com cliente ausente e repetir confirmação. Conferir 401, 850, 5.001 e 20.000 compras, revisão, histórico, recibos e trava liberada.
- [ ] 2.4 Garantir janela efetiva após cleared. Validar vencimento antes, durante e depois de cada fase, política desabilitada e mudança de prazo. Provar compatibilidade com manifestos antigos e integridade do selo.
- [ ] 2.5 Implementar descarte elegível e retomável, exclusão de partes e detecção de órfãos. Simular disputa com restauração e interrupção do descarte. Conferir auditoria mínima e ausência de perda entre contas.

## 3. P0 · Integridade e operação das demais frentes

- [ ] 3.1 01–02 e 05. Comparar contratos públicos e clientes, investigar NU1903 e NU1510, medir leitura e recuperação antes/depois, otimizar alocações e revalidar o caminho sem resumo. Anexar benchmark e índices do banco nomeado.
- [ ] 3.2 03–05. Duas contas e duas sessões autenticadas, com proprietário, terceiro e anônimo. Verificar regras Firestore, API, Node, Flutter, caches, máscara, logs, cota e séries oficiais antes, durante e após recuperação.
- [ ] 3.3 04–06. Perder conexão após confirmação, fechar aplicativo e reiniciar servidor. Conferir chave, revisão e recibo. Importar conversões e duplicatas, retomar em 800 de 850, editar em outra sessão, comparar hashes, lote, posições e exportação.
- [ ] 3.4 07. Duas prévias administrativas, resposta tardia, cancelamento, retificação, confirmação repetida e negativa para usuário comum em ambiente isolado.
- [ ] 3.5 08. Preservar contenção de saída fiscal e regras no backend. Registrar o que depende de prova independente na seção 5.

## 4. P1 e P2 · Domínios da carteira

- [ ] 4.1 09–13. Aplicar os critérios individuais da matriz para identidade temporal, séries, direitos, extrato e precificação. Conferir paginação, conversões e retificações. Cruzar API, projeção, Flutter, CSV e backup da mesma massa grande.
- [ ] 4.2 14a–e. Preparar certificação técnica das fontes, vigência, ISIN, competências sem distribuição, direitos nacionais e internacionais e separação da PTAX. Manter a decisão financeira para a seção 5.
- [ ] 4.3 16–20. Homologar catálogo, fundamentos, atualidade, notícias, agenda, edição concorrente de conta e metas. Conferir lacunas, validade, retorno e isolamento.
- [ ] 4.4 21–22. Validar séries de risco, amostras, IBOV, durações e cenários FIRE com premissas independentes. Repetir controles de desativação e preservação das preferências.

## 5. Aceite financeiro e fiscal independente · somente na rodada reservada

- [ ] 5.1 14. Retomar a [referência K](../stage-2-14-portfolio-returns/publicacao.md) sem ajustar o motor para reproduzir o controle externo. Conferir 1.682 movimentos e 1.259 pagamentos. Referência anterior de 980 compatíveis e 279 pendentes. Os 321 casos são outro recorte.
- [ ] 5.2 Investigar 81 lacunas iniciais de proventos e uma de fechamento, quatro baixas em três RDBs, fração de IRDM11 e custos de conversão. Exigir prova por janela, classe e ativo. Distinguir estimado, certificado e indisponível.
- [ ] 5.3 08 e 15. Confrontar informes independentes por exercício, resgates e baixas parciais, dois CDBs do mesmo emissor, prejuízos e regimes. Revisar os casos sinalizados de DARF de renda fixa e quantidade de CDB em Bens e Direitos. Validar exportações e manter estimativas fora do IRPF.

## 6. Experiência e aceite final da 23

- [ ] 6.1 23/2.3. Tratar os 33 itens de UX e cruzar escopos aplicáveis com 360, 390, 1200 e 1440, Papel quente e Grafite sóbrio, convidado, comum e administrador autorizado. Separar Web React, Flutter Web e dispositivo nativo. Conferir foco, teclado, acessibilidade, máscara, skeleton, vazio, falha, retomada e retorno.
- [ ] 6.2 23/2.2 e 3.4. Fechar diferenças de dados, custo de leitura, escrita, cache e recuperação com telemetria autorizada. Registrar custo mensal e decisões externas pendentes.
- [ ] 6.3 23/3.5. Ensaiar reversão por domínio, inclusive versão anterior com transferências em andamento. Preservar operações, auditoria, recibos e controle de acesso.
- [ ] 6.4 Consolidar evidências por linha, executar controles de aceite, revisar fontes e regenerar a matriz da 23 sem sobrescrever as medições históricas. Conferir cobertura e justificativas para escopos inaplicáveis.
- [ ] 6.5 Rodar suites afetadas, verificador de contratos, git diff --check nos três repositórios e openspec validate stage-2-24-integrated-closure --strict. Revalidar a 23 e todas as changes alteradas. Arquivar somente entregas com aprovação específica.
