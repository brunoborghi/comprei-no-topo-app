# Etapa 2 · 22 · P2 · FIRE, renda histórica e hipóteses de projeção

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências](evidencias.md) · [Memória](memoria.md) · [Decisão de persistência](decisao.md) · [Oráculo](oraculo.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/explore-fire-and-tax/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [11](../2026-12-29-stage-2-11-income-events/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md), [14](../2026-12-29-stage-2-14-portfolio-returns/tasks.md), [20](../2026-12-29-stage-2-20-account-targets/tasks.md)
- [x] 1.2 Reproduzir com posição aberta no último mês, meta individual diferente do padrão e taxa real nula. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Distinguir recebimento histórico, anualização da posição atual, pagamento anunciado e projeção. Alimentar o histórico com a 11 e identificar fonte e data de preço, câmbio e DY. Conferir taxa real, inflação, frequência, horizonte e poder de compra.
- [x] 2.2 Ler a meta individual confirmada quando disponível e separar edição de cenário de mudança de meta. Manter cenários locais por padrão. Especificar em decisão separada a opção de sincronização versionada e a modelagem de retiradas após aposentadoria.
- [x] 2.3 Comparar com casos independentes de aporte nulo, taxa zero, inflação, ativo recém-adquirido, histórico parcial, meta já atingida ou não alcançada e arredondamento de unidades. Verificar gráfico, tabela, indicadores e retorno ao cenário sem gravar.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que uma compra ocorreu no fim da janela de doze meses. Conferir que renda recebida reflete o direito histórico e qualquer extrapolação com posição atual é identificada.
- [x] 3.2 Automatizar o cenário em que a pessoa muda premissas locais ou não há taxa verificável. Conferir que a meta da carteira não é alterada e o resultado mostra a hipótese ou indisponibilidade correspondente.
- [x] 3.3 Verificar também o caso de cenário sem alcance. Quando a renda desejada não é alcançada no horizonte da simulação, confirmar que o resumo e a tabela informam a limitação do período e não projetam uma data artificial.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar memória dos cenários e registro de decisão de persistência.
- [x] 3.5 Ensaiar a reversão. Reverter o leitor de projeção preservando premissas locais. Não criar coleção de cenários ou motor pós-aposentadoria sem decisão registrada.
- [x] 3.6 Rodar `openspec validate stage-2-22-fire-assumptions --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
