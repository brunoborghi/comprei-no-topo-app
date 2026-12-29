# Design: Patrimônio diário (app)

A série, os indicadores, a gravação e a rota (D1.1 a D1.5) estão na mudança de mesmo nome em `comprei-no-topo-api`. Aqui fica o que o app faz com eles.

## Regras gerais

- Teste de aceite antes do código.
- Zero, ausente e estimado são distintos. Dia sem saldo calculável não vem na série; nunca é mostrado como zero.
- Sem dado do titular em log, teste, documento ou PR. Testes com tickers sintéticos.
- Contrato: `openspec/contracts/openapi.yaml` e `firestore-contract.json`, neste repositório, no mesmo ciclo da captura da API.
- Dinheiro e quantidade respeitam "Valores ocultos"; percentuais continuam visíveis.
- O app descarta a série se a `revision` dela for diferente da revisão da carteira que tem em mãos, e pede de novo.
- Carteira reconciliada antes da série responde `unavailable`: o app mostra o gráfico mensal de hoje.

## Onda 2 · App

### D2.1 Dados

- `PortfolioRepository.wealthDaily(ownerId, from, to)` devolve `Result<WealthDailySeries>`; entidade em `domain/entities`, DTO em `data/models`, sem `dynamic`.
- Carga preguiçosa: só quando o gráfico de patrimônio fica visível num período diário. Uma requisição por período e por revisão; cancelada ao sair da tela.
- `PortfolioSnapshot` lê `wealthPeak`, `maxDrawdown` e `fromPeakPct`, tolerando a ausência.

### D2.2 Gráfico de patrimônio (Visão geral)

- Períodos `1M`, `3M`, `12M` usam a série diária; `Tudo` continua mensal. O período escolhido é preferência local.
- O grafismo é o de `CntPinChart`: linha do patrimônio, alfinete no maior patrimônio do período, nível do topo tracejado e ponto de chegada. Sem gradiente novo.
- Trecho com `estimated` usa o traço de estimativa já existente no tema; a ajuda do gráfico explica. `adjusted` ganha um marcador no dia, com o motivo na dica.
- Linha de aportes acumulados opcional, pela soma de `netFlowBrl`, com a mesma alternância que o gráfico mensal já tem.
- `fl_chart`, `RepaintBoundary`, sem animação adicional; cálculo de escala e de pontos fora do `build()`.
- `Semantics` com a frase de leitura: maior patrimônio, data, queda desde então. A frase só aparece na tela com "Mostrar leitura dos gráficos".

### D2.3 Indicadores

- Visão geral: "Maior patrimônio" com valor e data, e "Do pico" com `fromPeakPct`.
- Risco: "Queda máxima" (`CntTerm`: Drawdown máximo na ajuda e na busca) com percentual e as duas datas. Com `partial` ou `estimated`, o selo de estimativa existente.
- Sem os campos, os cartões não aparecem. Nenhum traço, nenhum zero.

### D2.4 Estados

Carregando: o gráfico mensal permanece até a série chegar. Erro: mantém o mensal e mostra a faixa de erro existente, com "Tentar de novo". `unavailable`: mensal, sem aviso.

## Validação

O roteiro e a tolerância estão no `design.md` da API. No app: conferir o gráfico e os três números contra a resposta da rota, sem registrar tickers nem saldos.
