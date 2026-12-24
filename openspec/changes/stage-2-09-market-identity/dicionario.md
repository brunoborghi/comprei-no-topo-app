# Dicionário de identidade e observações · catalog.v1

## Instrumentos

* Instrument.id é um identificador interno imutável atribuído no registro. Não deriva de nome ou código negociado. issuerId permite relacionar dados comuns sem compartilhar preços, posição ou eventos por classe.
* shareClass distingue ON e PN. venue e currency qualificam a listagem. series e maturity distinguem série e vencimento quando aplicáveis. Outra praça com a mesma sigla não herda a identidade.
* InstrumentAlias resolve código na data econômica em intervalo fechado no início e aberto no fim. Na descoberta corrente usa-se a data UTC da coleta. Nunca retroagir a identidade atual para reconstruir históricos antigos.
* [Aliases](aliases.csv) — PETR3 e PETR4 conforme [RI da Petrobras](https://www.investidorpetrobras.com.br/servicos-ao-investidor/investidor-individual/perguntas-frequentes/). O início é o corte interno desta cobertura, não uma data de listagem. Demais linhas são exclusivamente sintéticas.
* Resolução exata ignora caixa e espaços externos. A leitura legada admite busca de candidatos pela forma alfanumérica, mas não autoriza vincular por semelhança. unknown preserva o original. ambiguous retorna candidatos. quarantined impede promoção. resolved fornece match.
* PrivateContract distingue titular, emissor, contrato e vencimento. PositionKey separa titular, conta e instrumento. LotKey acrescenta a aquisição. São tipos de domínio para adoção progressiva, sem reescrita de documentos ou exposição de identificadores privados no catálogo.

## Observações

trace agrupa identity, source, currency, collectedAt UTC e revision do esquema. A versão catalog.v1 não representa uma revisão oficial da fonte. Os valores escalares antigos continuam presentes. Cada campo tem seu próprio instante econômico asOf, validade validUntil, cobertura, natureza e unidade.

| Campo | Unidade | Interpretação |
|---|---|---|
| price | currency_per_unit | moeda da listagem por unidade |
| changePct | percent | pontos na escala percentual, 1,5 representa 1,5% |
| volume | provider_volume | unidade ainda não certificada, não agregar nem interpretar como moeda |
| marketCap | currency | montante na moeda informada |

O transporte preserva o double recebido, sem arredondamento intermediário de preço e variação. Não há novo armazenamento. Apresentação usa o formatador monetário da moeda e percentual a duas casas, sem alimentar cálculos com texto formatado. Não usar double do catálogo como razão contábil ou base fiscal.

Na leitura, valor nulo é missing. Zero numérico permanece zero. Natureza illustrative é referência. Validade menor ou igual ao relógio é stale. Observação exige cobertura complete, instante não futuro e validade futura para ser classificada observed. Nos demais casos o estado é unverified. A brapi não fornece no trecho consumido instante econômico e validade comprováveis. O servidor deixa ambos nulos e marca partial. O valor parcial pode ser exibido como referência, sem garantia de atualidade. Não substituir asOf por collectedAt. Presets não simulam cotação.

## Exemplo reduzido de resposta

~~~json
{"symbol":"PETR4","displayTicker":"PETR4","exchange":"B3","currency":"BRL","price":0,"source":"brapi","trace":{"identity":{"status":"resolved","match":{"id":"cnt:br:002","issuerId":"cnt:issuer:001","shareClass":"PN","venue":"B3","currency":"BRL"}},"source":"brapi","currency":"BRL","collectedAt":"2026-12-23T12:00:00Z","revision":"catalog.v1","fields":{"price":{"value":0,"unit":"currency_per_unit","nature":"observed","asOf":null,"validUntil":null,"coverage":"partial"}}}}
~~~

Exemplo sintético, sem cotação real. Consumidores antigos ignoram trace. Sem trace, leitores novos usam os campos antigos. A chave composta de descoberta é temporária e não deve ser gravada como identidade permanente.
