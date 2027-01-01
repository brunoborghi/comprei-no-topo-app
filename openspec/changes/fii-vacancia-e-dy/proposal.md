# Proposta: Vacância e DY do FII (app)

## Por quê

A API passou a separar as duas vacâncias do FII e a dizer de onde veio o DY, na mudança de mesmo nome em `comprei-no-topo-api`. O app adivinhava o tipo da vacância pela origem do número. Com a API nova, essa dedução deixou de encontrar a financeira, que sumiu da tela.

## O que muda

- **Vacância física:** Valuation mostra a da leitura por ativo. Sem ela, mostra a da seção do fundo, com a data.
- **Vacância financeira:** aparece ao lado, com "Relatório do gestor", o mês e o link do relatório na ajuda. Some depois da validade.
- **DY:** quando a API o completa com a leitura do fundo, a legenda traz o mês, e a ajuda, a fonte e as datas.
- **Dado ausente:** a ajuda de P/VP, Vacância física e DY de um FII diz por que a BRAPI não trouxe o número.
- **Contrato:** captura da API `04093c0`, com `financialVacancy`, `dividendYieldOrigin` e os valores novos de `unavailable`.

## O que não muda

- A seção do fundo e os indicadores de ações.
- A leitura da carteira, que não recebe esses campos.

## Impacto

- Especificação: `assets-and-custom-curves`. Substitui dois cenários de `brapi-fundamentos`, que descreviam a dedução.
- Com uma API anterior à `04093c0`, os campos novos faltam. Nela, a vacância do BTLG11 era a financeira e sairia com o nome de física. Essa versão não está mais publicada.
- Reversão: basta desfazer a mudança no app. Não há dado gravado.
