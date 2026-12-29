# Tarefas

Ler o plano das ondas, `proposal.md` e `design.md`. Um PR na API, depois um no app. Nenhum teste chama a brapi.

## 0. Antes de assinar

- [ ] 0.1 Titular: rodar `BRAPI_TOKEN=... node sondas/brapi.mjs` e colar a saída em `evidencias.md`.
- [ ] 0.2 Titular: assinar o Pro mensal ao começar esta onda, anotar a data de renovação do painel para `BRAPI_CYCLE_RENEWS_AT` e guardar a chave no Secret Manager como `BRAPI_TOKEN`.

## 1. API

- [ ] 1.1 D2.1: lotes de 20, 21 e 25 papéis; duplicata; mercado misto (`AAPL34` entra, `AAPL`, `VTI`, índice e câmbio não); `changed: true`; papel ausente; `404`.
- [ ] 1.2 D2.2: duas instâncias pedem os mesmos 25 papéis duas vezes em cinco minutos e saem duas chamadas ao todo. Reserva vencida, perda da reserva e virada de janela.
- [ ] 1.3 D2.3: ciclo novo, cada faixa da tabela, `429` de simultâneas contra `429` de cota, contador fora do ar, `pro` sem data de renovação. `BrapiQuotaTests`, `BrapiCeilingTests` e `BrapiDailyAnswerTests` seguem verdes em `free`.
- [ ] 1.4 D2.4: uma linha da tabela por teste. Cada condição do preço atrasado falhando sozinha: sessão desconhecida, primeiros 20 min, horário do provedor velho, volume zero, moeda errada, papel trocado. Feriado da B3 e véspera com horário reduzido. Preço atrasado nunca chega a `dailyCloses` nem ao retorno.
- [ ] 1.5 D2.5: `brapi-first` manda ao Yahoo só o que faltou; `yahoo-first` manda à brapi só o que faltou, num lote.
- [ ] 1.6 Falha parcial, `401`, `403`, tempo esgotado e resposta cortada: válidos ficam, faltas mantêm a data antiga, sem repetição sem limite.
- [ ] 1.7 Modo `compare`: a brapi é medida e a resposta ao cliente é idêntica à de hoje.
- [ ] 1.8 D2.7: vínculo dentro e fora da vigência, proporção diferente de um, BDR contra ação de origem.
- [ ] 1.9 D2.8: conferência com barra do dia corrente, `rawClose` nulo e divergência; nada é gravado em `dailyCloses`.
- [ ] 1.10 Contrato: captura, `openapi.yaml`, `firestore-contract.json`. Custo de Firestore no PR.
- [ ] 1.11 Variáveis novas no deploy, sem valor de chave no repositório.
- [ ] 1.12 Aceite comum da API.

## 2. App

- [ ] 2.1 D2.6: entidade e modelo, com resposta antiga e com cada `priceKind`.
- [ ] 2.2 D2.6: seleção, rótulo e conexão em `portfolio_quote_pulse_test`: lote parcial, troca de conta durante a resposta, volta do segundo plano.
- [ ] 2.3 D2.6: `portfolio_valuation_service_test`: `delayed` elegível reprecifica com o atraso no rótulo; `delayed` não elegível e `last_known` não; preço por regra própria não.
- [ ] 2.4 D2.6: alerta em tempo real só com `alertEligible`; "atingido, com atraso" com `delayed` elegível; nada com preço fechado, vencido ou salvo.
- [ ] 2.5 Dois temas, três larguras, leitor de tela, valores ocultos.
- [ ] 2.6 Aceite comum do app.
