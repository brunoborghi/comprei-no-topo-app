# Conciliação privada por parcela · income.v1

[Oráculo](oraculo.md) · [Livro sintético](livro.csv)

A compra de dez unidades em 01/01/2024 permanece elegível no dia 28/02. A venda de 29/02 não altera o direito anterior. O anúncio é de 24/02. A primeira parcela já tem o lançamento m com externalId abc#1. Uma observação repetida não gera outra linha. A segunda tem vencimento diferente no mesmo mês e permanece. O caixa do exemplo é 17 + 17 = 34 BRL. Antes da mudança a marcação por mês suprimia a segunda parcela.

| Caso independente | Resultado esperado e verificado |
|---|---|
| Unitário 2, dez unidades, desconto 3 | Bruto 20, líquido 17 na moeda nativa |
| Duas parcelas e uma contraparte | Dois direitos e dois créditos, um deles manual |
| Revisão 2 com unitário 3 | Substitui a anterior. Líquido 27, mais JCP 17 no mesmo dia e manual 100 BRL totalizam 144 |
| Sem pagamento | missing_payment, sem entrada de caixa |
| USD sem cotação do mês | missing_fx, total BRL nulo |
| USD com 4 em fevereiro e 5 em março | Aplicação de 5 sobre 17 no pagamento de março, total 85 BRL |
| CVM com dia estimado | Sem crédito automático confirmado |
| Ajuste privado de 19 e manual de 19 | Mesmo caixa com e sem feed, vínculo original mantido |
| Desdobramento anterior de fator 2 | Quantidade 20, bruto 40, retenção 3, líquido 37 |
| Janela em 30/04/2024 | Exclui 30/04/2023 e inclui 01/05/2023. Total móvel 57, acumulado 157 |

## Semântica

O identificador público, parcela e natureza segregam observações. Maior revisão prevalece. Quando o fornecedor não informa publicEventId é usado o id da origem, que não garante identidade entre fornecedores. A conciliação prioriza externalId no formato evento#parcela e admite o ID simples na primeira. Sem ID externo, tenta correspondência por ticker, tipo, dia de crédito e líquido arredondado. Mais de uma contraparte requer revisão. Não modifica o lançamento original.

RecordDate explícita é a referência. Se ausente, a data ex é aproximação de competência com cobertura parcial, nunca confirmação de pagamento. Desdobramentos, grupamentos e bonificações lançados no extrato afetam a custódia até o corte inclusive. Não há normalização universal de unitários que a fonte já ajustou retrospectivamente. A memória lista fonte, datas, quantidade, unitário, bruto, retenção, despesas, líquido, moeda, referência mensal, vínculo e ajuste. paid indica data de pagamento informada já decorrida, não comprovação bancária. linked aponta ao lançamento e não cria segundo crédito. upcoming é anunciado para o futuro. ignored e review ficam fora do caixa automático.

O valor manual TotalBrl está na unidade final. A taxa mensal tem competência yyyy-MM, não é câmbio efetivo de uma nota. Na ausência de retenção explícita o motor conserva sua estimativa anterior, sinalizada por estimatedTax. Não considerar como retenção fiscal homologada. A previsão da API soma recebíveis anunciados e o Flutter calcula uma estimativa própria por saldo e DY, sem copiar o total recebido. A competência e o caixa podem cair em exercícios diferentes.
