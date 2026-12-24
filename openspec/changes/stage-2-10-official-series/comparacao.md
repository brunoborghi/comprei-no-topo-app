# Comparação pública reproduzível

Fontes primárias [SGS 11](https://api.bcb.gov.br/dados/serie/bcdata.sgs.11/dados?formato=json&dataInicial=17/04/2025&dataFinal=23/04/2025) e [SGS 1178](https://api.bcb.gov.br/dados/serie/bcdata.sgs.1178/dados?formato=json&dataInicial=17/04/2025&dataFinal=23/04/2025). Leitor de referência [finbr](https://github.com/renanmoretto/finbr), executado com uvx, fora da aplicação. As duas consultas usam SGS. Igualdade confirma leitura e normalização, sem independência da origem.

| Data econômica | SGS 11 % a.d. | finbr 11 | SGS 1178 % a.a. | finbr 1178 | Derivada % a.a. |
|---|---:|---:|---:|---:|---:|
| 17/04/2025 | 0,052531 | 0,052531 | 14,15 | 14,15 | 14,150020023 |
| 22/04/2025 | 0,052531 | 0,052531 | 14,15 | 14,15 | 14,150020023 |
| 23/04/2025 | 0,052531 | 0,052531 | 14,15 | 14,15 | 14,150020023 |

Conservar a data civil. O BCB retorna dia/mês/ano e valor textual. O finbr retorna data ISO à meia-noite sem fuso e número. Não converter essa meia-noite para outra zona. Não há pontos de 18 a 21 na amostra. Não completar com zero nem transferir este calendário a outras fontes.

Transformação exclusiva para diagnóstico em 252 dias úteis, 100 × ((1 + taxa diária/100)^252 − 1). Desvio de +0,000020022938 ponto percentual para cada dia, abaixo da tolerância de meia unidade na segunda casa decimal anual, 0,005 ponto percentual. Não sobrescrever originais.

Executar node comparar.cjs neste diretório para verificar os quatro JSON congelados sem rede. Para nova coleta, usar os links e executar uvx finbr macro serie 11 --since 2025-04-17 --until 2025-04-23 --format json e repetir com 1178. Preservar a versão anterior ao comparar.
