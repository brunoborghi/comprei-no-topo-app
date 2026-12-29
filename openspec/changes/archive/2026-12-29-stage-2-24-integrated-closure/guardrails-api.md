# Leitura gerencial parcial · 24/12/2026

**Atualização de escopo em 24/12/2026.** O [aceite gerencial mensal](gerencial-24.md) substitui as exigências anteriores de comprovantes para IRDM11 e PTAX. RDBs e informes por exercício ficam para outra etapa. Os resultados históricos e as restrições fiscais permanecem registrados abaixo.

## Critério de leitura da API

O GET /api/v1/portfolio conserva os controles de autorização, titularidade, revisão, trava de transferência, consistência da projeção e cache privado. O campo opcional managementComparison no [contrato](../../../contracts/openapi.yaml) cobre lacunas mensais de rentabilidade. A resposta usa a revisão selecionada, inclusive a anterior quando solicitada e disponível. Exige relatório Modified Dietz mensal com metadados de qualidade v1 ou posteriores. A leitura não altera documentos, relatórios salvos, revisão, risco, FIRE ou apuração fiscal.

Para cada mês sem taxa agregada, o serviço soma o resultado dos instrumentos com taxa disponível, base positiva e sem lacuna e divide pela soma das respectivas bases. A base é saldo final menos variação mais fluxo ponderado. Cada mês informa quantos entraram, quantos ficaram fora por motivo e quantos incluídos trazem estimativa na abertura ou na competência. Os totais contam séries representadas na competência. Um ativo sem série não entra no denominador dessa contagem. Sem base elegível, a taxa fica ausente ou nula. A composição varia e não admite encadeamento entre meses. As séries individuais do relatório da mesma revisão permitem identificar os instrumentos.

## Oráculo sintético e evidência

O teste ManagementComparisonTests usa resultados de R$ 10 e R$ 0 sobre bases de R$ 100 e R$ 300, com uma curva estimada e um terceiro instrumento sem cotação. Janeiro entrega 2,5% sobre os dois instrumentos elegíveis, uma estimativa e uma exclusão. Fevereiro exclui os três e não entrega taxa. A taxa oficial segue ausente. Uma competência com taxa agregada disponível não gera recorte.

Rodada local Release com filtro ManagementComparisonTests|ObservedReturnsTests|ContractBaselineTests, 16 testes aprovados. A verificação de contrato cobre rotas e políticas. Falta conferir a resposta autenticada com carteiras de referência, confrontar metodologia e composição com outra plataforma e obter revisão financeira independente. Para reverter, remover a chamada a ManagementComparison.Attach nos dois caminhos de leitura. Sem migração.

## Pendência de interface

Apresentar o recorte como comparação gerencial parcial na competência selecionada, com cobertura por quantidade, revisão, motivos, estimativas e acesso à memória. Distinguir indisponível de zero e evitar apresentar a taxa parcial como rentabilidade integral, acumulada ou fiscal. Nenhuma alteração de frontend nesta rodada.

## Ensaio integrado da API e critérios 4.1 e 4.2

Em 24/12/2026 o teste ManagementComparisonTracksSelectedRevisionWithoutChangingAccountsOrReports executou GET pelo servidor ASP.NET em memória com token de teste e repositório sintético. Fevereiro tem um instrumento com abertura estimada de 100 e outro sem cobertura de proventos. Para fechamento 110 na revisão atual e 95 na anterior, conferidos 10% e −5%, um estimado e uma exclusão income_coverage em ambas. Verificados 401 anônimo, respostas privadas com no-store, identidade da revisão, taxa integral ausente, resumo persistido e revisão da carteira intactos. ReturnsRevisionIsPrivateAndReadOnly cobre 409 de revisão inexistente. A aplicação do recorte ocorre depois dos cálculos de risco e FIRE e só no GET principal. A ausência de contaminação fiscal decorre da separação dos caminhos e não equivale à homologação de informe.

| Origem | Prova local | Limite |
|---|---|---|
| 09 e 10 | MarketIdentityTests, B3OfficialMarketDataServiceTests e dois cenários Offline de OfficialSeriesTests conferem alias temporal, praça, distinção de recibos, correção, feriado e segunda descarga incompleta. | Falta certificar o universo remoto por fonte, custos e recorrência. |
| 11 e 12 | IncomeBookTests e LedgerQueryTests cobrem retificação, parcelas, direito após venda, cobertura mensal e 499, 500, 501, 2.000 e 20.000 linhas com 60 ou 61 ativos. A R$ 1,23 por linha, os 20 mil somam R$ 24.600,00 no agregado e nas linhas de exportação em memória. Todas as páginas percorridas na massa de 501. | Falta cruzar a mesma massa com CSV físico, backup e interfaces. |
| 13 e 14a–c | PricingTests, ObservedReturnsTests e InstrumentCertificationTests verificam curvas e lacunas, conversão encadeada, multiplicidade, data-base, emissor e ISIN único. Dez cotas a R$ 2 por unidade geram estimativa de R$ 20. Outra data, identidade ambígua, emissor ou ISIN divergente impedem estimativa. | Sem distribuição documentada, ausência de evento não prova zero. MonthlyRelease rejeita lista vazia. Exigir evidência externa por competência e vigência antes de certificar o zero. |
| 14d e 14e | A compra na data ex internacional é excluída. Dez unidades anteriores a USD 2 e PTAX sintética 5 resultam em R$ 100 brutos. Cotação futura não atende. Direito nacional permanece em R$ 20 sem aplicar PTAX. ForeignDividendEvidenceTests e CustodyEvidenceReaderTests separam crédito, imposto, tarifas e conversão. | Faltam comprovantes independentes, quatro baixas em três RDBs e os 82 meses. Sem aceite financeiro. |

Rodada final restrita ao escopo indicado, 60 testes passaram, zero falhas, zero ignorados. Filtro reproduzível na raiz da API

~~~powershell
dotnet test tests/CompreiNoTopo.Tests --no-restore -m:1 -c Release --filter "ManagementComparison|ObservedReturnsTests|ContractBaselineTests|IncomeBookTests|ForeignDividendEvidenceTests|PricingTests|LedgerQueryTests|MarketIdentityTests|OfficialSeriesTests.HolidayCorrection|OfficialSeriesTests.SecondDownload|InstrumentCertificationTests|B3OfficialMarketDataServiceTests|CustodyEvidenceReaderTests|ReturnsRevisionIsPrivateAndReadOnly"
~~~

A rodada exploratória que incluiu a seção 4.4 detectou falha em FireReferenceTests.NonFiniteFxDoesNotHideValidPayments. A [frente de risco e FIRE](dominios-api.md) corrigiu o tratamento de câmbio infinito e repetiu o teste com sucesso. Os 60 testes acima não incluem essa frente.

## Função de menor guardrail para leitura

A função ManagementComparison.Attach(PortfolioSnapshot) é chamada no GET /api/v1/portfolio depois da seleção de revisão e dos cálculos de risco e FIRE. Não requer nova rota, parâmetro, gravação nem chamada de mercado. A regra é automática. O consumidor pode ignorar o campo opcional. Não existe um interruptor global que permita saltar verificações de segurança.

| Situação na revisão escolhida | O que pode ser exibido | O que permanece indisponível |
|---|---|---|
| Taxa integral calculável | Valor original e qualidade da competência | Não se cria recorte para esse mês |
| Taxa geral ausente e alguns instrumentos válidos | subsetReturnPct em pontos percentuais, included, excluded, estimated e exclusionReasons | Retorno geral e acumulado que atravesse a lacuna |
| Nenhuma base utilizável | Motivos e quantidades das séries representadas | Percentual do recorte, que não deve ser convertido em zero |
| Sem memória mensal compatível | Demais dados autorizados da carteira | managementComparison |
| Ator indevido, revisão incompatível, livro em transferência ou projeção inconsistente | Erro da leitura protegida | Carteira e recorte |

Para cada série representada no mês, obter a abertura por saldo final menos variação. A base é abertura mais fluxo ponderado. Requer resultado presente, taxa individual calculável, base positiva e ausência de lacuna. Calcular 100 × soma dos resultados elegíveis / soma das bases elegíveis. A contagem de estimativas é subconjunto de included. Um resultado observado igual a zero continua zero. Não publicar um percentual de cobertura do patrimônio a partir de contagens de séries. Não inferir a composição de outra plataforma.

Exemplo de leitura com cobertura parcial, no objeto managementComparison de uma resposta autorizada

~~~json
{
  "revision": "exemplo",
  "managementOnly": true,
  "months": [
    {"month":"2025-02","subsetReturnPct":10,"included":1,"excluded":1,"estimated":1,"exclusionReasons":{"income_coverage":1}}
  ]
}
~~~

A mesma preferência por preservar o que é válido é aplicada por domínio. O catálogo mantém itens em resposta parcial sem prometer continuação contraditória. FIRE mantém os pagamentos válidos e contabiliza a lacuna de câmbio. Nenhum desses cálculos altera a autorização para importação, restauração, exportação ou emissão fiscal.
