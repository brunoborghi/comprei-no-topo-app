# Etapa 2 · 13 · P1 · Avaliação por classe e produtos personalizados

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências](evidencias.md) · [Planilha sintética](oraculo.csv) · [Exemplos serializados](avaliacoes.json)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/assets-and-custom-curves/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)
- [x] 1.2 Reproduzir com previdência com aporte intermediário, CDB em feriado, Tesouro sem PU e posição em USD com duas datas de câmbio. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Validar RDB e CDB por contrato, calendário, composição e indexador, previdência com saldo informado ou curva, Tesouro com PU de resgate e vencimento, ações EUA e BDR com preço, custo e resultado em bases monetárias compatíveis.
- [x] 2.2 Distinguir atualização manual, saldo observado, estimativa, custo fiscal e valor de mercado. Versionar parâmetros e ajustes de produtos por conta. Validar duplicidade de código, edição, recuperação após erro e períodos sem taxa. Respeitar capacidades do displayProfile.
- [ ] 2.3 Criar casos independentes de planilha sintética para juros, aportes, taxas, resgate parcial e câmbio. Incluir posição com saldo manual legítimo, PU faltante e preço zero. Comparar Visão Geral, Raio-X e Outros Ativos após reconcile sem substituir saldo manual por curva indevida.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que um produto tem saldo manual e outra posição da mesma classe usa curva. Conferir que cada posição explica sua base, data e método e apenas a elegível recebe atualização automática.
- [x] 3.2 Automatizar o cenário em que o preço do título não foi publicado ou o custo está em moeda diferente do saldo. Conferir que a API não substitui preço por custo nem calcula retorno com moedas incompatíveis.
- [x] 3.3 Verificar também o caso de duas posições do mesmo emissor. Quando dois instrumentos privados têm vencimentos e taxas distintos e um recebe ajuste manual, confirmar que a revisão afeta somente o contrato selecionado e conserva a trilha da avaliação anterior.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar memória de cálculo por produto e displayProfile.
- [x] 3.5 Ensaiar a reversão. Manter histórico de parâmetros, recalcular em projeção sombra e permitir restauração da última avaliação verificada sem regravar o livro.
- [x] 3.6 Rodar `openspec validate stage-2-13-asset-pricing --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
