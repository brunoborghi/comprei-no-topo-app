# Exterior: Alpaca, SEC e créditos em dólar

Onda 3. Ler antes o [plano das ondas](../dados-1-fechamentos-por-simbolo/plano.md).

## Why

O fechamento americano vem de uma fonte só, sem conferência independente. Os indicadores da SEC cobrem o balanço anual, com lacunas por campo. E a auditoria de créditos em dólar da [etapa 14d](../stage-2-14d-international-income/tasks.md) tem o motor pronto (`ForeignDividendEvidence`) e testado, mas nenhum código de produção o usa.

## What Changes

1. Fechamento diário consolidado (SIP) dos EUA pela Alpaca, comparado com o Yahoo e depois lido primeiro. Só se a sonda disser SIM.
1. Cotação da sessão pela IEX para os papéis que o Yahoo não trouxer, com a bolsa e a hora na tela.
1. Trava de uso pessoal: outra conta autorizada desliga a Alpaca.
1. SEC: período fiscal, formulário, unidade e data de publicação por campo; trimestre separado do acumulado; retificação por data de publicação.
1. Os sete créditos prioritários da 14d avaliados por `ForeignDividendEvidence`, com bruto, imposto, tarifas, câmbio e líquido em campos separados.

## Impact

- **API:** adaptador novo `AlpacaMarketData`, `EdgarDisclosures`, `OfficialMarketCollector`, caso de uso de leitura dos créditos.
- **Contrato:** campos opcionais em `income-evidence`; `alpaca` como origem e `venue` opcional na cotação; coleção `market/shared/alpacaCloses`.
- **App:** detalhe do provento em dólar e rótulo da bolsa na cotação.
- **Segredos:** `ALPACA_KEY_ID` e `ALPACA_SECRET_KEY`, só no servidor.
- **Custo:** zero.

## Fora de escopo

Ordens e saldo na Alpaca, bolsas fora dos EUA, calcular imposto presumido e lançar crédito no livro.
