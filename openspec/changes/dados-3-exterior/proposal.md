# Exterior: conferência de fechamentos, SEC e créditos em dólar

Onda 3. Ler antes o [plano das ondas](../dados-1-fechamentos-por-simbolo/plano.md).

## Why

O fechamento americano vem de uma fonte só, sem conferência independente. Os indicadores da SEC cobrem o balanço anual, com lacunas por campo. E a auditoria de créditos em dólar da [etapa 14d](../stage-2-14d-international-income/tasks.md) tem o motor pronto (`ForeignDividendEvidence`) e testado, mas nenhum código de produção o usa.

## What Changes

1. Conferência diária dos fechamentos em dólar contra a barra consolidada da Alpaca, guardando só o resultado da comparação. Só se a sonda disser SIM.
2. SEC: período fiscal, formulário, unidade e data de publicação por campo; trimestre separado do acumulado; retificação por data de publicação.
3. Os sete créditos prioritários da 14d avaliados por `ForeignDividendEvidence`, com bruto, imposto, tarifas, câmbio e líquido em campos separados.

## Impact

- **API:** adaptador novo `AlpacaCloseCheck`, `EdgarDisclosures`, `OfficialMarketCollector`, caso de uso de leitura dos créditos.
- **Contrato:** campos opcionais em `income-evidence`.
- **App:** detalhe do provento em dólar.
- **Segredos:** `ALPACA_KEY_ID` e `ALPACA_SECRET_KEY`, só se a conferência for ligada.
- **Custo:** zero.

## Fora de escopo

Exibir preço da Alpaca ou da IEX, ordens e saldo na Alpaca, bolsas fora dos EUA, calcular imposto presumido e lançar crédito no livro.
