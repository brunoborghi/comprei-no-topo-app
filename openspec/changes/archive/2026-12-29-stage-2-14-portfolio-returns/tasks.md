# Etapa 2 · 14 · P1 · Patrimônio, desempenho e comparação temporal

[Reconstrução B3 e rentabilidade por escopo](publicacao.md)

[Rodada P0 · importação real por lote, direitos e resgates](publicacao.md)

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências e ressalvas](publicacao.md) · [Oráculo](oraculo.csv) · [Série](publicacao.md) · [Diferenças](publicacao.md)

[Terceira rodada · resolução das nove pendências e decisão de aceite](publicacao.md)

[Segunda rodada · nove verificações, cobertura e ressalvas de aceite](publicacao.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/portfolio-overview/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [11](../2026-12-29-stage-2-11-income-events/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md)
- [x] 1.2 Reproduzir com saldo sintético 100, aporte 50 sem ganho, saldo 150, depois mercado fechado e CDI sem observação. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Inventariar caminhos de GetPortfolioUseCase, exclusão, reconcile, avaliação e resumo. Fixar fluxos externos, eventos internos, preços ajustados e retorno total por método, escala e frequência. Documentar casos de base negativa ou nula.
- [x] 2.2 Entregar saldo, capital aplicado, variação, retorno e método efetivo por carteira, classe e ativo, com datas, cobertura e revisão. Alinhar CDI e carteira na interseção temporal e permitir reprocessamento desde o primeiro ponto afetado.
- [x] 2.3 Usar oráculo independente com aporte, venda parcial, provento, taxa, ativo encerrado, câmbio, desdobramento, mês ausente e CDI zero. Verificar dupla contagem de eventos, diferença entre custo e resultado e equivalência entre recálculo incremental e integral.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que um aporte eleva o saldo sem valorização. Conferir que o fluxo é identificado e o retorno do trecho não incorpora o aporte como ganho.
- [x] 3.2 Automatizar o cenário em que falta o início de uma série ou há interrupção no benchmark. Conferir que a comparação informa janela comum e lacunas sem preencher retorno ausente com zero.
- [x] 3.3 Verificar também o caso de retificação retroativa. Quando uma cotação de competência passada é corrigida pela fonte, confirmar que os pontos dependentes são recalculados e o resultado é equivalente ao processamento integral da mesma revisão.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar série de referência e relatório de diferenças por ponto.
  - [x] 3.4.1 [Aceite técnico local](publicacao.md) com versão E, persistência, replay e conferência independente.
  - [ ] 3.4.2 Homologar atualização remota recorrente, publicação operacional e custos.
  - [ ] 3.4.3 [Aceite financeiro](publicacao.md) com intervalos comprovados e diferenças documentadas por escopo.
- [x] 3.5 Ensaiar a reversão. Publicar histórico versionado só após conferência dos pontos críticos. Manter método antigo identificado e possibilidade de voltar à revisão anterior.
- [x] 3.6 Rodar `openspec validate stage-2-14-portfolio-returns --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.

[Registro de retomada da 14](publicacao.md). Aceite financeiro adiado. Manter a pendência explícita no balanço da etapa.
