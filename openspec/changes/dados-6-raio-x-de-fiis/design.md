# Design: Raio-X de FIIs

## D6.1 Coleta

Rotina de fundamentos existente, a cada seis horas. Consulta só quando houver competência nova: guarda `referenceDate` e `version` e não repete a mesma. Cliente, cota e regra de `changed` são os da onda 2. Prioridade de histórico: para em 85% da cota.

`market/shared/fiiReports/{ticker}/quarters/{referenceDate}`: `version`, `summary`, `properties`, `portfolio`, `source`, `collectedAt`. Retificação grava versão nova e mantém a anterior. Fundo com muitos imóveis divide a lista em partes abaixo de 1 MiB.

## D6.2 Números

- Vacância do fundo: `summary.vacancyRate`, ponderada pela área. Fração decimal: `0.0245` é 2,45%.
- `null` é "não informado", nunca zero. A brapi devolve `null` quando o informe se contradiz.
- Quantos imóveis têm vacância: contar `vacancyRate > 0`. **Não usar `propertiesWithVacancy`**, que conta campos preenchidos: 36 no HGLG11, onde só 7 têm vacância.
- `revenueShare` é fração da receita e a soma pode ficar longe de 100%: 70,9% no HGLG11. Mostrar a soma como cobertura e não completar.
- Concentração: participação do maior imóvel e dos cinco maiores, só entre os que informam receita.
- Imóvel `confidential` aparece como "não divulgado".

Referência conferida em 29/12/2026: HGLG11, competência 30/09/2026, 36 imóveis e 2,45% de vacância, igual ao plano.

## D6.3 Conferência

Em `compare`, a rotina lê o `inf_trimestral_fii_{ano}.zip` da CVM, domínio que a API já usa para o informe mensal, e compara quantidade de imóveis e vacância. Diferença acima de 0,1 ponto percentual na vacância ou de qualquer imóvel deixa o fundo sem o bloco, com o motivo no relatório.

## D6.4 API e app

`GET /api/v1/market/fii/{ticker}/report`: último trimestre, série de vacância e carteira resumida. Não devolve o informe inteiro em massa. Fundo sem informe: `404` com motivo.

Bloco no Raio-X, abaixo do Valuation:

- título "Imóveis" em fundo de tijolo e "Carteira" em fundo de papel ou de fundos, pelo conteúdo do informe, não por `segmentoAtuacao`;
- vacância, número de imóveis e data de referência sempre juntos: "Vacância 2,5% · 36 imóveis · 30/09/2026";
- gráfico trimestral de vacância com pelo menos quatro pontos;
- cinco maiores imóveis por receita e "Ver todos";
- mais de 200 dias desde a referência: "Informe antigo".

O texto diz "vacância física". Não a compara com a vacância do relatório do gestor.

## Reversão

`FiiReports=legacy`: o bloco some.
