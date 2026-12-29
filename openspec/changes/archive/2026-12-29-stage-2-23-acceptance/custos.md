# Comparativo de leitura · RC23.1

[Impacto da recuperação segmentada](segmentos.md) · [Base original](../2026-12-29-stage-2-01-contracts/benchmark.json) · [Candidata](23-benchmark.json) · [Emulador](23-coverage.json)

Mesmo PortfolioBaselineTests, repositório simulado, 30 amostras após três aquecimentos, sem rede. Bytes de snapshot serializado antes de enriquecimentos HTTP. Modelo de registros retornados e chamadas sem alteração por cenário. Com resumo e sem resumo são ramos forçados, não taxa de acerto de cache. O recorte de 5.000 para tamanhos maiores é controle de comparação e não atende ao aceite integral.

| Massa | Entregues | Resumo | Chamadas | Registros | Bytes 01 | Bytes 23 | Δ bytes | p95 01 ms | p95 23 ms | Δ p95 |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | 0 | não | 1 | 0 | 216 | 554 | 338 | 0.0043 | 0.0119 | 176.7% |
| 0 | 0 | sim | 1 | 0 | 216 | 554 | 338 | 0.0089 | 0.0355 | 298.9% |
| 250 | 250 | não | 1 | 260 | 107409 | 225967 | 118558 | 0.7575 | 17.7708 | 2246.0% |
| 250 | 250 | sim | 1 | 261 | 107409 | 225967 | 118558 | 1.3885 | 6.158 | 343.5% |
| 500 | 500 | não | 1 | 510 | 200413 | 320259 | 119846 | 1.803 | 24.2211 | 1243.4% |
| 500 | 500 | sim | 1 | 511 | 200413 | 320259 | 119846 | 2.5461 | 2.0283 | -20.3% |
| 501 | 501 | não | 1 | 511 | 200785 | 320631 | 119846 | 3.6997 | 8.7726 | 137.1% |
| 501 | 501 | sim | 1 | 512 | 200785 | 320631 | 119846 | 2.6188 | 2.3252 | -11.2% |
| 2000 | 2000 | não | 1 | 2010 | 758507 | 878595 | 120088 | 5.2914 | 25.2313 | 376.8% |
| 2000 | 2000 | sim | 1 | 2011 | 758507 | 878595 | 120088 | 3.8538 | 5.3734 | 39.4% |
| 5000 | 5000 | não | 1 | 5010 | 1874513 | 1994722 | 120209 | 12.3575 | 43.9078 | 255.3% |
| 5000 | 5000 | sim | 1 | 5011 | 1874513 | 1994722 | 120209 | 9.2806 | 18.2405 | 96.5% |
| 5001 | 5000 | não | 1 | 5010 | 1874577 | 1994722 | 120145 | 12.4521 | 36.9652 | 196.9% |
| 5001 | 5000 | sim | 1 | 5011 | 1874513 | 1994722 | 120209 | 9.3574 | 6.4469 | -31.1% |
| 5001 | 5001 | não | 1 | 5011 | 1874885 | 1995094 | 120209 | 12.6954 | 23.692 | 86.6% |
| 5001 | 5001 | sim | 1 | 5012 | 1874885 | 1995094 | 120209 | 9.2598 | 5.8086 | -37.3% |
| 20000 | 5000 | não | 1 | 5010 | 1874609 | 1994764 | 120155 | 12.0966 | 31.2445 | 158.3% |
| 20000 | 5000 | sim | 1 | 5011 | 1874607 | 1995034 | 120427 | 9.3938 | 5.7729 | -38.5% |
| 20000 | 20000 | não | 1 | 20010 | 7454607 | 7575035 | 120428 | 50.8956 | 67.5453 | 32.7% |
| 20000 | 20000 | sim | 1 | 20011 | 7454607 | 7575035 | 120428 | 36.016 | 19.7995 | -45.0% |

## Firestore Emulator · ensaio separado

| Tamanho | Páginas | Revisões conferidas | Mapeados | Rejeitados | Investido esperado e observado | Bytes | ms |
|---|---|---|---|---|---|---|---|
| 0 | 1 | 0 | 0 | 0 | 0 | 567 | 801.8468 |
| 149 | 1 | 0 | 149 | 0 | 2480 | 89418 | 173.5861 |
| 150 | 1 | 0 | 150 | 0 | 2490 | 89799 | 39.1088 |
| 151 | 1 | 0 | 151 | 0 | 2500 | 90186 | 34.6627 |
| 249 | 1 | 0 | 249 | 0 | 3480 | 127818 | 44.595 |
| 250 | 2 | 1 | 250 | 0 | 3490 | 128200 | 53.3965 |
| 251 | 2 | 1 | 251 | 0 | 3500 | 128586 | 40.4003 |
| 499 | 2 | 1 | 499 | 0 | 5980 | 223817 | 61.0364 |
| 500 | 3 | 2 | 500 | 0 | 5990 | 224200 | 68.1755 |
| 501 | 3 | 2 | 501 | 0 | 6000 | 224585 | 50.9876 |
| 4999 | 20 | 19 | 4999 | 0 | 50980 | 1951899 | 982.7635 |
| 5000 | 21 | 20 | 5000 | 0 | 50990 | 1952283 | 952.6798 |
| 5001 | 21 | 20 | 5001 | 0 | 51000 | 1952667 | 835.6613 |
| 20000 | 81 | 80 | 20000 | 0 | 200990 | 7712366 | 9707.1611 |

Mudaram campos de cobertura, projeções e contratos desde a 01. O ramo frio inclui reconstrução local. Os tempos variam com carga e JIT. Investigar regressões com processo isolado e telemetria de produção antes de estabelecer limite. Não equiparar registros modelados a leituras cobradas. Taxa real de cache, custo mensal e p95 remoto não mensurados. Nova despesa exige aprovação prévia. O emulador inclui massa distinta com posição de referência adicional.
