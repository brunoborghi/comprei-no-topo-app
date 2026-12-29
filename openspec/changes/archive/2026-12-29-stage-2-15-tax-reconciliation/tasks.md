# Etapa 2 · 15 · P1 · Apuração por exercício e conciliação com informes

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências, modelos e limites de aceite](evidencias.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/explore-fire-and-tax/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [08](../2026-12-29-stage-2-08-tax-guardrails/tasks.md), [11](../2026-12-29-stage-2-11-income-events/tasks.md), [12](../2026-12-29-stage-2-12-ledger-queries/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md)
- [x] 1.2 Reproduzir com duas corretoras, operações intradiárias, transferência entre elas, retenção e posição encerrada. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Definir contrato para data e hora, intermediário, nota, execução, modalidade, mercado, taxas rateadas, origem cambial, residência e identificadores. Reconstruir posição em 31/12 incluindo transferências, amortizações, eventos societários, posição encerrada e saldos de abertura.
- [x] 2.2 Implementar somente regras revisadas da 08 com vigência. Segregar operações comuns e day trade, IRRF, créditos, mínimos, vencimentos, prejuízos anteriores, compensações e pagamentos. Separar rendimentos por natureza, fonte pagadora, emissor e instituição.
- [ ] 2.3 Homologar com informes sintéticos independentes de ações, FIIs, ETFs, BDRs, previdência, renda fixa, exterior e cripto. Reconciliar saldos inicial e final, resumo, memória, cópia e CSV. Verificar máscara e impedir atribuir formato oficial ao CSV sem validação.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que o exercício possui duas instituições, operações no mesmo dia e posição encerrada antes de dezembro. Conferir que a memória explica cada parcela e conserva os documentos de origem e as regras vigentes sem inferir a partir da posição atual.
- [x] 3.2 Automatizar o cenário em que faltam histórico, classificação ou regra homologada. Conferir que o item fica pendente com motivo e não contamina o imposto de outro regime nem indica valor pagável indevido.
- [x] 3.3 Verificar também o caso de fechamento após venda posterior. Quando um título presente em 31 de dezembro é vendido no exercício seguinte, confirmar que a posição histórica não desaparece do exercício anterior e sua base é reconciliada com o informe.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar memória de apuração, informes sintéticos e CSV esperado.
- [x] 3.5 Ensaiar a reversão. Habilitar por exercício e produto. Reverter a versão de cálculo preservando informes e dados declarados. Manter as proteções da 08.
- [x] 3.6 Rodar `openspec validate stage-2-15-tax-reconciliation --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
