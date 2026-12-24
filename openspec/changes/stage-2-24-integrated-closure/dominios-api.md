# API · 4.3 e 4.4 · 24/12/2026

Execução local, .NET 10 Release, dados sintéticos e provedores simulados. Duas rodadas com 55/55 aprovações técnicas em cada uma, a segunda sem recompilação. Não houve implantação, uso de carteira real ou alteração de interface nesta frente. A publicação dos produtos continua impedida pelos ensaios abaixo.

```powershell
dotnet test tests/CompreiNoTopo.Tests -c Release --no-restore -m:1 --filter 'CatalogWindowTests|MarketFreshnessTests|FundamentalsTests|FeedWindowTests|MarketFeedPagingAndCalendarTests|TargetRevisionTests|PortfolioRiskTests|FireReferenceTests' --logger 'console;verbosity=detailed'
```

| Origem | Resultado local e oráculo | Condição de retomada |
|---|---|---|
| 16 | Catálogo com concorrência, 12 páginas, filtro, duplicata e reversão. ContradictoryContinuationKeepsDataAndAllowsRetry cobre uma fonte que promete outra página após esgotar o total bruto. A API conserva o item, informa partial, total desconhecido e hasMore falso. Uma nova leitura corrigida termina em end. | Repetir com provedor autorizado. Verificar separadamente se o cliente respeita hasMore e distingue quantidade carregada do total conhecido. |
| 17 | Fundamentos com seis anos, retificação, classe ou emissor incompatível, ausência de crescimento e desativação. | Comparar períodos e denominadores com documentos independentes e medir chamadas do Comparador. |
| 18 | Datas e sessão, semanas ausentes no Focus, relógios independentes, fluxo parcial e vencimentos do Tesouro. | Medir cache frio e quente e atualização no ambiente alvo. |
| 19 | Paginação e deduplicação de notícias, indisponibilidade e nova tentativa, agenda com filtro de emissor e eventos macroeconômicos. | Medir latência e cobertura por ativo, confirmar URL e retorno em duas contas autenticadas. |
| 20 | Metas com limites de alocação e sessão desatualizada sem sobrescrita. | Conferir HTTP 409 e 428 em dois dispositivos, notas, alertas e falha parcial. |
| 21 | Beta 2, correlação −1 com 12 observações e ausência justificada com 11, duração por identidade e data, desativação sem mutação. A matriz de 25 instrumentos limita a 20, omite cinco e produz 210 pares em 36 meses. | Homologar IBOV e vértices com origem externa, confirmar concentração e preferências com a flag desativada. |
| 22 | Pagos e anunciados separados, ausência distinta de zero e meta versionada somente para leitura. NonFiniteFxDoesNotHideValidPayments prova que câmbio infinito não valida parcela estrangeira. O pagamento válido de R$ 10 permanece visível, com uma pendência e cobertura incompleta. | Conferir DY e câmbio com fonte independente e validar cenário local preservado após desativação e retorno. |

Em BoundedMatrix, 100 construções levaram 61,8091 e 47,7308 ms nas duas rodadas. A média de alocação da thread por construção foi de 80.672 bytes e o JSON mediu 25.118 bytes em ambas. A medição exclui rede, custo remoto e pico do processo. Os testes de reversão locais usam parâmetros de desativação. Ainda é necessário exercitar as variáveis de ambiente no processo publicado.

Para reverter, usar a última geração íntegra do catálogo e suspender a projeção FIRE por CNT_DISABLE_FIRE=1 até corrigir a origem cambial. Preservar metas e cenários locais. Não apresentar uma taxa não finita como válida.
