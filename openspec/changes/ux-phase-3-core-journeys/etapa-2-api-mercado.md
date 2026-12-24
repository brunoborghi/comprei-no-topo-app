# Etapa 2 · API de mercado

Executar depois das cinco fases de UX. O backend permanece inalterado nesta entrega.

## Catálogo

- [ ] Revisar MarketProxyService.GetCatalogAsync e FetchBrapiCatalogAsync. A origem pagina fund e o serviço seleciona FIIs posteriormente. totalCount inclui outras classes e registros descartados.
- [ ] Distinguir total bruto, total elegível e continuidade. Garantir ordenação estável, deduplicação e continuidade em páginas intermediárias vazias. Distinguir erro do provedor de fim de catálogo.
- [ ] Cobrir o limite de 25 páginas e testar mudança de posição entre páginas, fundos com preço indisponível e ETFs. Conferir contrato OpenAPI e clientes.

## Indicadores

- [ ] Revisar GetCvmFinancialsAsync e os perfis de mercado. Separar dados de referência de dados publicados por emissor. Indicar fonte, período, moeda, unidade e disponibilidade por campo.
- [ ] Remover ROIC aproximado por ROE × 0,78 do conjunto de indicadores observados. Exigir seis exercícios consecutivos para CAGR de cinco anos e documentar bases não positivas.
- [ ] Avaliar cobertura de P/L, P/VP, LPA, VPA, EV/EBITDA, volatilidade e beta com séries reais. Não usar a série substituta do perfil para inferir risco.
- [ ] Validar PETR3 e PETR4 com fonte real, referência, ausência e falha parcial. Conferir coerência entre Raio-X, Buscador e Comparador. Verificar que indicadores ausentes não recebem pontos.

- [ ] Separar variação do pregão e variação desde o início da série histórica. Normalizar preços de 52 semanas não positivos para ausência. Distinguir volume financeiro do pregão de liquidez média por período.
