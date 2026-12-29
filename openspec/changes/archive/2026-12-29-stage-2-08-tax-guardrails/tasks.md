# Etapa 2 · 08 · P0 · Matriz fiscal e contenção de resultados indevidos

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/explore-fire-and-tax/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [01](../2026-12-29-stage-2-01-contracts/tasks.md)
- [ ] 1.2 Reproduzir com dois CDBs com mesmo emissor, contratos distintos, um vencido e um com resgate parcial. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [ ] 2.1 Inventariar regras reais e premissas no app e no contrato. Montar tabela por ano-calendário, exercício, produto, modalidade, tipo de rendimento e situação, com fonte oficial, versão e revisor fiscal. Separar simulação, comprovante e dado insuficiente.
- [ ] 2.2 Congelar informes sintéticos de CDB, RDB, LCI, LCA, debênture e Tesouro com resgate parcial, vencimento, múltiplos títulos e posição encerrada. Conferir o mesmo resultado na tela, cópia, detalhe e CSV. Preservar quantidades internas para cálculo.
- [x] 2.3 Bloquear inclusão automática de classe não homologada na apuração mensal de renda variável. Evitar que base incompleta produza recomendação de pagamento, isenção presumida ou saldo declaratório. Registrar lacunas de emissor, instituição, CNPJ e retenção para a 15.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que uma carteira contém apenas produtos de renda fixa e Tesouro dos casos de homologação. Conferir que o fluxo mensal de renda variável não cria DARF nem pendência desses produtos e o CSV mantém a separação.
- [x] 3.2 Automatizar o cenário em que um CDB com unidades internas aparece em Bens e Direitos. Conferir que a descrição e a cópia não apresentam unidades ou preço médio e a quantidade anual exportada fica vazia, preservando o lançamento.
- [x] 3.3 Verificar também o caso de ausência de regra aprovada. Quando o exercício escolhido não possui regra homologada para a combinação de classe e modalidade, confirmar que o relatório sinaliza revisão necessária sem concluir saldo devido, quitação ou isenção.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar matriz fiscal por exercício e arquivos esperados.
- [ ] 3.5 Ensaiar a reversão. Manter as salvaguardas já entregues. Desativar somente resultados sem fundamento verificado e reter as versões anteriores de regras.
- [x] 3.6 Rodar `openspec validate stage-2-08-tax-guardrails --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.

## Entrega local

[Evidências e pendências](evidencias.md) · [Matriz](matriz-fiscal.md) · [Casos](informes.csv) · [Esperados](esperado.csv)

As caixas abertas conservam a parte ainda sem comprovação. 1.2 tem reprodução atual e inspeção da versão anterior. 2.1 aguarda revisão fiscal. 2.2 aguarda comprovantes e artefatos do dispositivo. 3.4 aguarda ambiente autenticado e custos medidos. 3.5 tem contenção por falha, sem reversão implantada.
