# Desenho

## De onde sai cada número em Valuation

| Número | Ordem |
|---|---|
| Vacância física | `fundamentals.vacancyPct`; `vacancy.vacancyPct` da leitura do fundo; "—" |
| Vacância financeira | `financialVacancy`, dentro da validade; senão, o indicador não aparece |
| DY | `fundamentals.dividendYieldPct`; leitura do fundo; "—" |

Sem a leitura por ativo (404 ou falha), o DY é o da carteira, depois o do perfil e depois o da leitura do fundo. A origem do perfil só acompanha o DY do perfil. Um indicador retido não é completado, exceto a vacância, que já aparece na seção.

## Validade

A API deixa de mandar a vacância financeira vencida. O app confere de novo, no dia de São Paulo, porque a resposta pode ter ficado guardada. Sem valor, mês ou validade, o objeto é ignorado. Sem documento, ou com um endereço que não é http nem https, o número aparece sem o link.

## Reserva do DY

Continua necessária, mesmo com a API nova. Ela completa o DY só quando a resposta existe. Quando `/fundamentals/{ticker}` responde 404 e nem a carteira nem o perfil têm o DY, a leitura do fundo é a única com o número. Também cobre a falha dessa rota.

## Componentes

- `CntValuationStrip.fund` recebe `financialVacancyPct` e perde `vacancyTerm`. O rótulo da outra é sempre "Vacância física".
- `CntOrigin` recebe `documentLabel`. O padrão continua "Abrir documento da CVM".

## Motivo da falta

O motivo fica no balão de origem, que já existe. Um fundo sem imóveis não tem vacância a informar, e a falta dela não é atribuída à BRAPI. Código desconhecido, ou só `brapi`, mantém "Sem dado na fonte".
