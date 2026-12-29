# Etapa 2 · 10 · P1 · Séries oficiais, calendários e sincronização incremental

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/dados-de-mercado-public-and-dumps/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [09](../2026-12-29-stage-2-09-market-identity/tasks.md)
- [x] 1.2 Reproduzir com três pregões incluindo feriado intermediário, um arquivo retificado e falha no segundo download. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Reaproveitar a iniciativa official-market-data-b3-bcb-pipeline 4.2. Inventariar COTAHIST, proventos B3, PTAX, SGS, Tesouro e CVM por disponibilidade, permissão de uso, granularidade, calendário, retenção e fonte alternativa. Separar fechamento bruto e ajustado.
- [ ] 2.2 Substituir a dependência de amostra silenciosa por universo autorizado, deduplicado e paginado sem publicar vínculos de usuários. Ingerir por fonte e intervalo, registrar marca de progresso, revisar janela recente, tratar correção retroativa e invalidar apenas dependentes.
- [x] 2.3 Testar 21 proprietários e 2001 operações sintéticas, feriado, ano incompleto, série revisada, limite de 250 eventos, execução repetida e falha no meio de uma página. Comparar amostra pública congelada com finbr e fonte primária, identificando fontes compartilhadas e diferenças de data.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que o mesmo período é carregado duas vezes e uma observação foi retificada. Conferir que uma nova revisão substitui somente os pontos alterados, preserva histórico da origem e não duplica eventos.
- [x] 3.2 Automatizar o cenário em que o arquivo está incompleto ou o provedor indisponível. Conferir que a última versão íntegra permanece datada e a sincronização informa intervalos pendentes sem publicar sucesso integral.
- [x] 3.3 Verificar também o caso de comparação pública reproduzível. Quando uma série SGS aparece em unidade diária em uma consulta e anual em outra, confirmar que a comparação registra as bases, aplica apenas transformação documentada e guarda divergências sem alterar a fonte para forçar igualdade.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar manifesto de ingestão e relatório de comparação.
- [ ] 3.5 Ensaiar a reversão. Desligar publicação da nova geração e manter o agendador existente sem duplicar jobs. Bloquear gastos adicionais não aprovados.
- [x] 3.6 Rodar `openspec validate stage-2-10-official-series --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.

[Evidências e pendências](evidencias.md) · [Manifesto](manifesto.md) · [Comparação](comparacao.md)
