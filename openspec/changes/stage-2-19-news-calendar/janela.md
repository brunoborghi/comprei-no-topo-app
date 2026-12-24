# 19 · Contrato de janela e continuidade

## Consulta

GET /api/v1/market/news e GET /api/v1/market/calendar preservam os aliases /api/market/news e /api/market/calendar e a autorização AllowlistedInvestor. Ambos aceitam tickers, page, limit, feedVersion, from e to. A agenda aceita também category.

- Datas civis inclusivas em UTC. Informar yyyy-MM-dd. Intervalo explicitamente invertido recebe 400. Sem datas a agenda vai de um mês antes até três meses depois. Notícias consultam manchetes recentes disponíveis no provedor.
- A versão 2 inclui manchetes sem link e eventos sem data. Sem feedVersion esses itens continuam fora do resultado. Em agenda sem carteira a versão 2 consulta as fontes macro. O modo anterior admite também os ativos do dump local.
- Códigos são normalizados, sem duplicatas e com sufixo .SA removido. Até 105 símbolos elegíveis em ordem ordinal. Excedentes e inválidos ficam em ignored. O teto de 105 é uma decisão técnica desta entrega, alinhada ao limite da 18.
- Página inicial 1, tamanho padrão 20 e máximo 100. Total calculado depois de deduplicar e antes de recortar. Os clientes param na última página, em lote vazio ou na proteção de 100 páginas. Contam linhas recebidas separadamente das identidades exibidas. Inconsistências de contagem sinalizam parcial.
- O cache de notícias armazena o resultado por provedor e consulta por cinco minutos. A classificação Carteira é recalculada após a leitura. Agenda mantém cache por fonte pública ou ativo durante seis horas. O filtro de período ocorre depois da leitura das séries de origem. Não há cache da resposta personalizada nem da falha total.

## Resposta

O envelope preserva items, page, limit, total e fetchedAt. Notícias também devolvem cached. A agenda inclui from e to. O campo coverage descreve a consulta.

| Campo | Interpretação |
| --- | --- |
| requestedFrom e requestedTo | Datas recebidas, nulas se omitidas |
| effectiveFrom e effectiveTo | Extremos das datas válidas observadas no conjunto filtrado. Na ausência de pontos datados usam os limites do filtro, possivelmente nulos. Não certificam continuidade |
| accepted e ignored | Códigos aceitos e excluídos. Um código aceito não garante conteúdo |
| successful e unavailable | Consultas de origem que responderam ou cuja leitura não foi comprovada. Uma resposta corporativa vazia sem diagnóstico do adaptador é tratada conservadoramente como não comprovada |
| status | available quando as fontes consultadas responderam sem limitação sinalizada, partial em caso de lacuna ou limitação, unavailable quando nenhuma consulta teve sucesso |
| limited | Notícias sempre limitadas às manchetes retornadas. Agenda limitada para janelas fora do horizonte do Copom ou itens sem data |
| timeZone | UTC. A coleta nunca substitui a publicação |

Exemplo sintético de campos de manchete sem URL nem publicação confirmada.

~~~json
{"title":"Resultado trimestral","publisher":"Veículo de teste","link":null,"canonicalUrl":null,"language":"pt-BR","publishedAt":null,"collectedAt":"2026-12-01T12:00:00Z"}
~~~

A URL disponível é normalizada removendo fragmentos e rastreadores conhecidos. Não há resolução de redirecionamento ou garantia de que a URL do agregador seja a original do veículo. A identidade deriva da URL normalizada ou, sem link, da combinação veículo, título completo e publicação. Títulos iguais com URLs distintas podem representar matérias distintas. Ausência de idioma permanece nula.

Exemplo sintético de direitos sem data ex ou pagamento confirmados.

~~~json
{"id":"public:2","ticker":"TEST3","source":"b3","confirmation":"unknown","recordDate":"2026-12-01","exDate":null,"paymentDate":null,"eventDate":"2026-12-01","revision":2}
~~~

A agenda seleciona pagamento, data ex ou direito nessa ordem para posicionamento. As três datas continuam independentes. Quando todas faltam, eventDate é nulo e date é a string vazia legada. Itens assim ficam no fim e não comprovam ocorrência no período. A identidade corporativa usa PublicEventId e parcela da 11 quando presentes, com preferência pela maior revisão. O identificador de origem é a alternativa. Reuniões de bancos centrais aparecem como agendadas e balanços do Yahoo como estimativas.

## Continuidade e reversão

1. Abrir uma carteira com 36 códigos, confirmar os códigos aceitos e a ausência de duplicatas. Pesquisar uma manchete, abrir detalhes e retornar com a busca preservada.
2. Limpar a busca e mudar a seleção antes da resposta. A resposta anterior deve ser descartada. Abrir a agenda sem códigos e conferir os eventos macro.
3. Indisponibilizar as fontes simuladas. Esperar ação de recuperação. Restaurar uma origem e repetir sem reaproveitar falha como vazio real.
4. No Flutter compilar com --dart-define=FEED_V2=false. Na Web usar VITE_FEED_V2=false. O consumidor omite feedVersion. Reativar com o valor true. Essa reversão controla a inclusão dos itens incompletos. Não restaura IDs posicionais nem horários artificiais.
5. Páginas são consultas independentes. Se uma fonte mudar durante a navegação, IDs repetidos são consolidados, mas o modelo atual não congela a página inicial em um cursor. Para conferir a janela renovada repetir a consulta desde a primeira página.
