# Rentabilidade mensal gerencial · decisão de 24/12/2026

Disponível para comparação na API local com os pinos candidatos da 24. A publicação, a interface e o aceite fiscal seguem separados. Esta decisão atualiza o [replay K](referencia-k-24.md) sem substituir a medição original.

## Regra de leitura

GET /api/v1/portfolio entrega managementComparison na revisão selecionada para meses Dietz sem taxa integral. Usar months[].subsetReturnPct com included, excluded, estimated e exclusionReasons. Somar resultados elegíveis e dividir pela soma das bases positivas ponderadas pelos fluxos, em percentual. Sem base, manter nulo. A composição muda mensalmente. Não encadear os percentuais, preencher dados ausentes com zero ou substituir totalProfitabilityPct. As contagens são de instrumentos, não de patrimônio.

- RDB e prefixo RDB- recebem rdb_deferred antes dos demais motivos, mesmo com taxa disponível. Posições, movimentos, relatório original e demais produtos de renda fixa são preservados.
- Para as 87 negociações USD importadas da referência, aceitar [PTAX de venda do BCB](https://dadosabertos.bcb.gov.br/dataset/dolar-americano-usd-todos-os-boletins-diarios) sem comprovante. Houve 86 referências do dia e uma do dia útil anterior. Manter a marca de estimativa e a regra de calendário, sem inferir encargos ou preencher cotação ausente em dia útil.
- Para IRDM11 aceitar os [termos oficiais e preço da fração](fonte-oficial.md) sem comprovante individual. A estimativa em income-evidence não é um segundo provento. O anúncio não resolve o fechamento de novembro de 2025 ou a base de conversão de dezembro. Crédito individual e custo fiscal continuam sem confirmação.
- Informes por exercício adiados. A disponibilidade de proventos mensais continua necessária para o instrumento entrar na taxa. Os 279 pagamentos pendentes de conciliação não bloqueiam os demais instrumentos.

## Evidência local

Repetição com Release 24 e etiqueta semrdb1 conforme [roteiro K](referencia-k-24.md), emulador novo e interface desligada. Teste privado concluído com sucesso. Comparação decimal do objeto report com final1 integralmente idêntica. Suíte Release com 265 testes aprovados, incluindo ManagementComparisonTests e ManagementComparisonTracksSelectedRevisionWithoutChangingAccountsOrReports nas duas revisões.

Dos 82 meses, 79 têm taxa parcial e 77 destes incluem estimativa. Abril a junho de 2020 permanecem nulos. Nenhum mês integral. Dos 2.760 pares instrumento e mês, 880 entram, 170 são RDBs adiados e 1.710 têm outras lacunas. O resumo privado 24-partial-summary.json registra 1.388 income_coverage, 249 missing_close, 60 split_basis, sete conversion_basis, três unsupported_book, duas nonpositive_base e uma missing_open.

| Janela de 2026 | Instrumentos incluídos por mês após retirar RDBs |
|---|---|
| Julho a outubro | 11 de 36 |
| Novembro | 11 de 38 |
| Dezembro | 1 de 37 |

Priorizar a cobertura de proventos e o fechamento de dezembro antes de avaliar a carteira inteira. A verificação visual do rótulo de parcial e da cobertura fica para a frente de interface.

## Ampliação do escopo gerencial

A [série integral estimada sem RDB](integral-gerencial-24.md) é adicional. A restrição de não encadear managementComparison continua vigente. Apenas a nova série, com todos os instrumentos do escopo contemplados e base positiva, fornece acumulado gerencial desde a origem.
