# Etapa 2 · 08 · P0 · Matriz fiscal e contenção de resultados indevidos

## Context

Antes da 08, a fase 3 corrigiu apresentação de renda fixa e Tesouro na aba mensal e de CDB na discriminação. TaxCalculatorService, tax_report_cubit.dart e tax_csv.dart ainda precisam de verificação por produto, vigência e cobertura.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/explore-fire-and-tax/spec.md)

## Goals / Non-Goals

A simulação deve distinguir produto sem regra, dado incompleto e zero confirmado, preservando as salvaguardas de renda fixa no relatório e na exportação.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Inventariar regras reais e premissas no app e no contrato. Montar tabela por ano-calendário, exercício, produto, modalidade, tipo de rendimento e situação, com fonte oficial, versão e revisor fiscal. Separar simulação, comprovante e dado insuficiente.

Congelar informes sintéticos de CDB, RDB, LCI, LCA, debênture e Tesouro com resgate parcial, vencimento, múltiplos títulos e posição encerrada. Conferir o mesmo resultado na tela, cópia, detalhe e CSV. Preservar quantidades internas para cálculo.

### Exemplo de aceitação

Preparar massa independente com dois CDBs com mesmo emissor, contratos distintos, um vencido e um com resgate parcial. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| uma carteira contém apenas produtos de renda fixa e Tesouro dos casos de homologação | o fluxo mensal de renda variável não cria DARF nem pendência desses produtos e o CSV mantém a separação |
| um CDB com unidades internas aparece em Bens e Direitos | a descrição e a cópia não apresentam unidades ou preço médio e a quantidade anual exportada fica vazia, preservando o lançamento |

## Risks / Trade-offs

Bloquear inclusão automática de classe não homologada na apuração mensal de renda variável. Evitar que base incompleta produza recomendação de pagamento, isenção presumida ou saldo declaratório. Registrar lacunas de emissor, instituição, CNPJ e retenção para a 15.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [01](../2026-12-29-stage-2-01-contracts/tasks.md)

Manter as salvaguardas já entregues. Desativar somente resultados sem fundamento verificado e reter as versões anteriores de regras.

Desbloqueia — [15](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md)

## Decisão da 08

A API .NET é a única responsável pelo relatório. Flutter e React só escolhem o ano oferecido, exibem seções, protegem privacidade e encaminham o conteúdo de cópia e CSV. Não recebem regras executáveis. Falha ou versão indisponível interrompe a apresentação. Não restaurar calculadoras locais.

[Critérios por produto](matriz-fiscal.md) · [Evidências](evidencias.md) · [Oráculo](informes.csv) · [Resultados esperados](esperado.csv)
