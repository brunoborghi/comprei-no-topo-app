# Tarefas

As três frentes são independentes: um PR cada na API.

## 0. Conta

- [ ] 0.1 Titular: seguir [conta-alpaca.md](conta-alpaca.md) e colar a saída da sonda em `evidencias.md`.
- [ ] 0.2 Titular: conferir que `ALLOWED_EMAILS` tem um só endereço em produção.

## 1. Alpaca

A tarefa 1.2 depende do SIM na sonda. A 1.3 só precisa da IEX liberada.

- [ ] 1.1 D3.0: segundo endereço autorizado desliga tudo; outro host é recusado; nenhum preço da Alpaca no texto do Gemini, em log ou em `dailyCloses`; apagar a coleção devolve o resultado do Yahoo.
- [ ] 1.2 D3.1a: paginação que parte um ativo em duas páginas, ativo sem negócio, SIP recusado sem troca para IEX, horário de verão, `429`, desdobramento posterior à barra.
- [ ] 1.3 D3.1b: falta do Yahoo preenchida, negócio velho, bolsa na resposta, alerta que não dispara.
- [ ] 1.4 Segredos no Secret Manager e em `secrets()` de `tools/deploy/cloud_run.py`, com o teste do deploy.
- [ ] 1.5 Contrato: `openapi.yaml` e `firestore-contract.json`.
- [ ] 1.6 App: rótulo "IEX · 14:32", nos dois temas e com valores ocultos.

## 2. SEC

- [ ] 2.1 D3.2: quatro casos sintéticos: empresa comum, exercício fora do ano civil, REIT e ETF (sem balanço, `missing`).
- [ ] 2.2 D3.2: trimestre contra acumulado, quarto trimestre derivado, retificação publicada depois da data da análise.
- [ ] 2.3 Score e indicadores anuais idênticos aos de antes, com `OfficialIndicatorTests` sem alteração.

## 3. Créditos em dólar

- [ ] 3.1 D3.3: caso fixo: 10 unidades a US$ 1, US$ 2 de imposto, US$ 0,50 de tarifa e câmbio de 5 dão US$ 7,50 e R$ 37,50. Sem câmbio comprovado, `missing_fx` e `netBrl` nulo.
- [ ] 3.2 D3.3: leitura com titular alheio, arquivo ausente e arquivo de outro titular.
- [ ] 3.3 Contrato: captura e `openapi.yaml`.
- [ ] 3.4 D3.4: app, com um teste por situação.
- [ ] 3.5 Titular: extratos dos sete casos na área privada. Resultado agregado em `evidencias.md`; atualizar a tarefa 1.3 da 14d só com o que foi comprovado.

## 4. Aceite

- [ ] 4.1 Aceite comum da API e do app.
