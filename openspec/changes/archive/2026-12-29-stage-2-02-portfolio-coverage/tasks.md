# Etapa 2 · 02 · P0 · Completude do livro e consistência das posições

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências](evidencias.md) · [Comparativo de revisões](comparativo-revisoes.md) · [Cobertura](coverage.json)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/portfolio-api-and-persistence/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [01](../2026-12-29-stage-2-01-contracts/tasks.md)
- [x] 1.2 Reproduzir com revisão 17 com página de 250, 5001 documentos no livro e um documento rejeitado pelo mapeador. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Separar leitura de página, consulta resumida e leitura integral interna. Impedir reset, exportação integral, substituição de posições e recálculo com cobertura desconhecida. Identificar também documentos descartados no mapeamento.
- [x] 2.2 Criar contador de revisão por proprietário, leitura ordenada por chave estável e retomada por cursor. Revalidar a revisão entre páginas. Para dados legados iniciar contagem controlada sem interpretar ausência de revisão como carteira vazia.
- [x] 2.3 Fazer inclusão, exclusão, importação, ajuste de avaliação e reconcile invalidarem projeções antigas. Publicar summary e posições da mesma revisão ou sinalizar atualização pendente. Medir custo e testar limites 149/150/151, 249/250/251, 499/500/501 e 4999/5000/5001.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que há 5001 movimentos e o mais antigo determina o custo de uma posição. Conferir que o cálculo completo inclui todos uma vez ou é bloqueado com motivo e sem sobrescrever a projeção.
- [x] 3.2 Automatizar o cenário em que ocorre venda ou exclusão enquanto uma leitura paginada está em andamento. Conferir que a leitura reinicia ou acusa conflito e nenhum resumo de outra revisão é exibido como atual.
- [x] 3.3 Verificar também o caso de resumo antigo depois de excluir. Quando um movimento é removido e o recálculo falha após a exclusão, confirmar que os leitores detectam diferença entre revisão do livro e da projeção e não mostram o saldo antigo como confirmado.
- [x] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar coverage.json e comparativo de revisões.
- [x] 3.5 Ensaiar a reversão. Comparar contagens, somas e posições em leitura sombra. Manter bloqueio de operação incompleta mesmo se a nova projeção for desligada.
- [x] 3.6 Rodar `openspec validate stage-2-02-portfolio-coverage --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
