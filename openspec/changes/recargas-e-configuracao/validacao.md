# Validação

## 1B · Páginas de notícias e agenda (D1B.6), 31/12/2026

API de `origin/main` rodando local, com fontes públicas reais e uma lista de códigos públicos conhecidos, sem relação com a carteira do titular. Sem credencial da BRAPI: as fontes dela contam como falha e ficam fora do total medido.

| Ativos | Notícias (total) | Agenda (total) |
|---|---|---|
| 10 | 36 | 36 |
| 20 | 36 | 46 |
| 40 | 64 | 62 |

- Notícias: a BRAPI soma no máximo 50 por lote de 20 ativos. Com 40 ativos, o teto fica em 164: até 4 páginas de 50 ou 2 de 100. O app passou a pedir 100. Acima de 40 ativos, pode passar de 2.
- Agenda: já pede 100 por página, e os totais medidos cabem em 1. A parte da BRAPI não foi medida.
- Falta conferir com a BRAPI ligada, na contagem da Onda 2 (2.3).
