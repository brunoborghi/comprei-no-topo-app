# Etapa 2 · 23 · P2 · Reconciliação integrada, custo e liberação

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/repo-governance-and-cicd/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [03](../2026-12-29-stage-2-03-private-insights/tasks.md), [05](../2026-12-29-stage-2-05-backup-restore/tasks.md), [06](../2026-12-29-stage-2-06-import-batches/tasks.md), [07](../2026-12-29-stage-2-07-admin-dividends/tasks.md), [12](../2026-12-29-stage-2-12-ledger-queries/tasks.md), [15](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md), [17](../2026-12-29-stage-2-17-fundamentals/tasks.md), [18](../2026-12-29-stage-2-18-market-freshness/tasks.md), [19](../2026-12-29-stage-2-19-news-calendar/tasks.md), [20](../2026-12-29-stage-2-20-account-targets/tasks.md), [21](../2026-12-29-stage-2-21-risk-series/tasks.md), [22](../2026-12-29-stage-2-22-fire-assumptions/tasks.md)
- [x] 1.2 Reproduzir com migração interrompida, retificação de fonte, carteira com 20 mil movimentos e duas sessões concorrentes. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Montar conjunto sintético versionado com eventos, posições e informes independentes e resultados esperados por competência. Reproduzir carteira vazia, grande, com histórico parcial e duas contas. Incluir migração, replay, revisão concorrente, falha de fonte e recuperação.
- [ ] 2.2 Executar matriz de reconciliação API, projeção, Flutter, CSV e backup. Comparar documentos lidos, chamadas, bytes, duração, taxa de cache e custo contra 01. Investigar diferenças além da tolerância por campo. Medir tempo para restaurar geração anterior.
- [ ] 2.3 Repetir fluxos autenticados a 390 e 1200, 360 e 1440 nos dois temas, convidado, perfil comum e administrativo autorizado. Testar máscara, skeletons, falha, foco e retorno. Relacionar pendências das fases anteriores sem confundir testes de aparelho com Web.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que a versão candidata diverge do oráculo, vaza dado privado ou requer despesa nova. Conferir que o domínio afetado não é liberado e há versão anterior ou modo seguro para recuperação.
- [x] 3.2 Automatizar o cenário em que uma dependência externa ou validação fiscal não está disponível. Conferir que o relatório distingue impedido, executado e aprovado por plataforma e produto, sem fechar o item por suposição.
- [x] 3.3 Verificar também o caso de retorno ao contrato anterior. Quando uma geração de projeção falha após registrar uma tentativa confirmada, confirmar que a reversão preserva a operação, mantém o acesso ao recibo e impede confirmação duplicada.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar relatório de aceite por versão e manual de reversão.
- [ ] 3.5 Ensaiar a reversão. Exercitar rollback por domínio e preservar recibos, versões e auditoria. Arquivar apenas changes com evidência específica e registrar pendências externas.
- [x] 3.6 Rodar `openspec validate stage-2-23-acceptance --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.

[Registro de retomada da 14](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md). Aceite financeiro adiado. Manter a pendência explícita no balanço da etapa.

## RC23.1 · homologação integrada

[Matriz única](matriz.md) · [Evidências](evidencias.md) · [Custo](custos.md) · [Reversão](reversao.md)

2.2 parcial. [Rodada P0](rodada-p0.md) concluiu o fluxo da mesma carteira no emulador. [Recuperação segmentada](segmentos.md) homologada localmente em 20 mil compras, inclusive após interrupção. Faltam custo real, retenção e ambiente alvo. 2.3 sem rodada autenticada. 3.4 parcial por custo e validações externas. 3.5 parcial por reversão dos demais domínios. O ensaio 3.3 cobre o contrato de leitura com escritas pausadas em host de teste.
