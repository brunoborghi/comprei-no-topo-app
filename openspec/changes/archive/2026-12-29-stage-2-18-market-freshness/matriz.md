# 18 · Matriz de atualização e proveniência

O instante de coleta mede a consulta. A data de referência pertence ao valor. Publicação e revisão ausentes continuam nulas. O tempo de cache controla requisições, sem certificar a idade da observação.

| Série | Origem e unidade | Referência e frequência | Cache local | Falha e uso |
| --- | --- | --- | --- | --- |
| Quotes | Yahoo ou brapi, moeda do instrumento | Último negócio em UTC, fuso da bolsa quando fornecido, sessão declarada ou limites da sessão regular | 12 s | Reavaliação exige origem conhecida, horário válido até 24 h, sem futuro e sessão regular. Sessão desconhecida, encerrada ou horário ausente permitem apenas consulta |
| Candles | Yahoo ou brapi, OHLCV | Símbolo, intervalo e período. Negócio separado da vela sob o cursor | 12 s intradiário, 60 s demais | Sem fechamento diário explícito, variação diária nula. Na série usa primeiro e último fechamento. Nenhum uso da abertura como fechamento anterior |
| Selic e CDI | BCB SGS 432 e 4389, percentual anual | Diário, uma data para cada taxa | SGS 30 min, resposta 15 min | Após 5 dias corridos marca defasagem na leitura. Recuperação por chave, sem completar com taxas de exemplo |
| IPCA acumulado | BCB SGS 13522, percentual | Mensal | SGS 30 min, resposta 15 min | Limiar local de 45 dias corridos. Não inferir publicação a partir da competência |
| USD/BRL | BCB SGS 1, reais por dólar | Diário, 4 casas | SGS 30 min, resposta 15 min | Independente da cotação usada para reavaliar a carteira |
| Focus | Olinda, IPCA, Selic, PIB Total e câmbio | Ano de referência dinâmico. Última mediana publicada em cada semana iniciada na segunda-feira | Resposta 15 min | Até 8 semanas disponíveis por horizonte entre os registros retornados. Limite externo de consulta de 4.000 linhas. Sem interpolação ou tendência presumida |
| ETTJ | Dump ou Dados de Mercado já configurado, percentual | Vértice em meses com taxas pré e real compatíveis. Na API remota exige a mesma data | Resposta 15 min | Sem par válido omite o novo ponto. Pode manter o vértice anterior identificado. Taxa implícita calculada pela razão dos fatores |
| Tesouro | Tesouro Transparente, depois provedor já configurado | Tipo, vencimento e data-base do PU em reais | Oficial 30 min, resposta 20 min, exemplo 10 min | Compra, natureza não discriminada ou referência. Última leitura identificada antes do exemplo. Sem conversão automática do PU de compra em preço de venda |
| Fluxo B3 | Dump e API já configurada, R$ milhões | 22, 252 ou 1.260 observações diárias, apresentação por pregão, mês ou ano | API 15 min, ausência 10 min | Soma das linhas exibidas. Anterior exige duas janelas do mesmo tamanho. Sem série a resposta vazia prevalece sobre os campos numéricos de totais |

## Critérios que exigem atenção na homologação

- 24 h, 5 dias e 45 dias são limites técnicos adotados nesta entrega. Não equivalem a calendário oficial de feriados ou a um compromisso de publicação.
- As janelas de fluxo representam contagem de observações. Uma série com lacuna interna ainda pode atingir a contagem com um pregão mais antigo. A comparação por frequência é testada separadamente. Validar continuidade com calendário independente antes de certificar períodos civis.
- A resposta macro pode ser mista. O estado retained preserva a referência e a coleta antigas. A expiração de dois dias é da entrada de cache em memória, renovável na reconstrução macro. Não garante persistência entre instâncias ou reinícios.
- Os campos de revisão são preenchidos quando disponíveis no adaptador. Não há reconstrução de versões passadas do SGS ou de datas de publicação inexistentes no retorno.
- A camada de cálculo de renda fixa mantém premissas próprias quando faltam índices. A rota de mercado não publica essas premissas como observações.
