# Proposal: Recálculo sem aviso falso (app)

## Why

Na Web, "Recalcular carteira" avisava falha quando o recálculo passava de 8 segundos, embora a API o gravasse.

O navegador não informa quando a conexão abre. Sem corpo no pedido, o adaptador do Dio só encerra a contagem de conexão ao chegar a resposta. O limite de conexão, de 8 segundos, valia no lugar do limite de espera de 45 segundos declarado pelo recálculo. O pedido era abortado e a carteira não era relida.

Medição em produção, só com rota, status e duração:

| Duração do recálculo | Status | O app releu a carteira em seguida |
|---|---|---|
| 5,1 s | 200 | Sim |
| 10,2 s | 200 | Não |
| 38,4 s | 200 | Não |

## What Changes

- Na Web, um pedido sem corpo espera a resposta pelo limite de espera declarado. Android e iOS não mudam.
- Se a resposta do recálculo se perder, o app consulta o recibo e relê a carteira uma vez. Com o recibo confirmado, mostra os dados novos. Sem ele, avisa a falha.
- O app nunca reenvia o recálculo.

## Impact

- **App:** `core/network/dio_client.dart` e `features/portfolio/data/repositories/portfolio_repository_impl.dart`.
- **Efeito em outras rotas, só na Web:** toda leitura sem corpo que usa o limite geral passa a esperar 12 segundos pela resposta, como já declarado, e não 8. As que declaram um limite maior também passam a cumpri-lo, inclusive desfazer uma migração do extrato do plano.
- **Contrato e dados:** nenhuma mudança. Para reverter, basta desfazer a alteração no app.
