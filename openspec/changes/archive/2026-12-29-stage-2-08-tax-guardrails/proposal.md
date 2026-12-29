# Etapa 2 · 08 · P0 · Matriz fiscal e contenção de resultados indevidos

## Why

A fase 3 corrigiu apresentação de renda fixa e Tesouro na aba mensal e de CDB na discriminação. TaxCalculatorService, tax_report_cubit.dart e tax_csv.dart ainda precisam de verificação por produto, vigência e cobertura.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/imposto-de-renda.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Inventariar regras reais e premissas no app e no contrato. Montar tabela por ano-calendário, exercício, produto, modalidade, tipo de rendimento e situação, com fonte oficial, versão e revisor fiscal. Separar simulação, comprovante e dado insuficiente.
- Congelar informes sintéticos de CDB, RDB, LCI, LCA, debênture e Tesouro com resgate parcial, vencimento, múltiplos títulos e posição encerrada. Conferir o mesmo resultado na tela, cópia, detalhe e CSV. Preservar quantidades internas para cálculo.
- Bloquear inclusão automática de classe não homologada na apuração mensal de renda variável. Evitar que base incompleta produza recomendação de pagamento, isenção presumida ou saldo declaratório. Registrar lacunas de emissor, instituição, CNPJ e retenção para a 15.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- explore-fire-and-tax — [Critérios específicos](specs/explore-fire-and-tax/spec.md).

## Impact

Pré-requisitos de integração — [01](../2026-12-29-stage-2-01-contracts/tasks.md)

Entregáveis — matriz fiscal por exercício e arquivos esperados. Origem nas fases 3,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
