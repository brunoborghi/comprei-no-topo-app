# Imposto de renda

Para quem usa o app e quer entender o imposto estimado das vendas em bolsa no Brasil.

Esta página explica a conta do app. Ela não é orientação tributária. O app não substitui a apuração oficial nem o comprovante de cada instituição.

## O que entra

Vendas em bolsa no Brasil de 2025 e 2026, de pessoa física residente no país. Renda fixa, Tesouro e ativos no exterior ficam fora da apuração mensal.

## A conta de um mês, em palavras

1. **Resultado da venda:** valor da venda menos o custo médio vendido e menos as despesas. Veja [Preço médio](preco-medio.md).
2. **Isenção:** se as vendas comuns de ações no mês somam até R$ 20.000,00, o ganho delas é isento. Units, ETFs, BDRs, fundos e day trade não têm essa faixa.
3. **Prejuízo anterior:** reduz o ganho do mesmo grupo. Os grupos são operações comuns, day trade e fundos imobiliários. Um ganho isento não gasta o prejuízo.
4. **Imposto:** a alíquota sobre o que sobrou.
5. **Imposto retido:** o que as notas mostram como retido é descontado do imposto do mesmo tipo.
6. **Mínimo:** um valor abaixo de R$ 10,00 passa para o mês seguinte.

| Operação | Alíquota usada |
|---|---|
| Comum | 15% |
| Day trade | 20% |
| Fundos imobiliários e Fiagro | 20% |
| FI-Infra | Sem imposto; o prejuízo não compensa outros ganhos |

FIP, FIDC e fundos que o app não sabe classificar ficam **A conferir**, e o mês fica sem total.

## Exemplo

Números inventados, operação comum:

| Passo | Valor |
|---|---|
| Venda | R$ 60.000,00 |
| Custo, com R$ 15,00 de taxa na compra | R$ 50.015,00 |
| Despesas da venda | R$ 18,00 |
| Resultado | R$ 9.967,00 |
| Imposto de 15% | R$ 1.495,05 |
| Imposto retido na nota | R$ 3,00 |
| Imposto depois da retenção | R$ 1.492,05 |

A venda passou de R$ 20.000,00 no mês. Por isso não há isenção.

## Quando o app não dá o número

O mês fica **A conferir** quando falta o custo de uma compra, a retenção não foi informada ou há compra e venda no mesmo dia sem a corretora e a ordem dos negócios. Você completa em **Ajustes fiscais**, na área [Imposto de Renda](../telas/imposto-de-renda.md).

O prejuízo de anos anteriores começa em zero até você informar. Se você ligar **Estimar taxas ausentes**, o app usa 0,03% nas operações sem taxa registrada.

Conferido em 2027-01-02.
