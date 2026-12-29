# Etapa 2 · 12 · P1 · Extrato paginado e totais auditáveis

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências e limites do aceite](evidencias.md) · [Oráculo](oraculo.md) · [Página serializada](pagina.json)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/dividends-and-ledger/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [11](../2026-12-29-stage-2-11-income-events/tasks.md)
- [x] 1.2 Reproduzir com 501 eventos com datas empatadas, mês sem pagamentos e mês com fonte ausente. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Definir consulta privada de lançamentos e direitos com filtros de período, status, classe, origem e instrumento, ordenação estável por data e ID, revisão e cursor. Diferenciar movimentos manuais de visão de renda sem duplicar contabilização.
- [x] 2.2 Calcular totais sobre o conjunto integral filtrado da mesma revisão. Informar quantidade total quando conhecida, omitidos, moeda, início da cobertura e indicador de continuidade. Usar agregados mensais apenas se comprovadamente equivalentes à consulta.
- [ ] 2.3 Comparar 499/500/501, 60/61 ativos, 2 mil e 20 mil linhas, datas empatadas, atualização entre páginas, busca rápida e mudança de ano. Conferir Análise, Extrato, Mapa anual, exportação e explicação de lacuna versus mês sem pagamentos.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que a consulta corresponde a 501 entradas e a primeira página mostra apenas parte. Conferir que a soma de todas as páginas bate com o agregado e a exportação da mesma revisão sem arredondamento por página.
- [x] 3.2 Automatizar o cenário em que o cursor é aplicado a filtro, proprietário ou revisão diferente. Conferir que o cliente recebe motivo de reinício, descarta respostas antigas e não mistura páginas.
- [x] 3.3 Verificar também o caso de corte do extrato. Quando uma única operação relevante ao filtro está além dos 500 registros recentes, confirmar que a busca integral e a exportação a incluem e não interpretam ausência na primeira página como carteira vazia.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar exemplos de cursor e reconciliação de totais.
- [x] 3.5 Ensaiar a reversão. Permitir alternância por consumidor. Se voltar ao resumo limitado, indicar recorte e impedir exportação apresentada como integral.
- [x] 3.6 Rodar `openspec validate stage-2-12-ledger-queries --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
