# Memória dos cenários · FIRE

## Fluxos e unidades

1. **Recebido** soma netBrl dos direitos únicos pagos no intervalo aberto à esquerda e fechado à direita do income.v1. A quantidade atual não participa. Há distinção entre o status pago do motor de direitos e a confirmação por extrato bancário. Retenções estimadas aparecem em contador separado.
2. **Anunciado** soma somente upcoming com pagamento futuro em relação a through. Não é promessa de recebimento nos próximos 12 meses. Não é adicionado ao saldo inicial.
3. **Extrapolação da posição** usa quantidade atual × preço × câmbio × DY anual em decimal. É uma hipótese. O número de unidades para gerar o preço de uma nova unidade por mês é teto de 1.200/DY, com DY em pontos percentuais. O preço cancela na razão. Não dividir proventos históricos pelo saldo de cotas atual. Preço, câmbio e DY precisam ser positivos. Ausência de DY não autoriza substituir por dividendos vitalícios ou último rendimento.
4. **Cenário FIRE** parte do saldo selecionado. A renda mensal equivalente no ano t é saldo × taxa anual de retirada / 1.200. O patrimônio de referência é renda desejada × 1.200 / taxa de retirada. A taxa de retirada não é o DY da carteira.

O livro limitado pela change 11 pode estar truncado. Grupos duplicados por ticker, evento e parcela, datas ausentes, incompatibilidade entre status e data, origem ausente e valores sem conversão utilizável tornam a cobertura parcial. Total parcial vazio fica indisponível. Zero é válido quando o livro completo não tem pagamentos elegíveis. O período exibido é o do livro e pode encerrar antes de hoje. Fontes e referências de câmbio vêm dos direitos, independentemente da cotação de hoje.

Preço de posição no Flutter usa a referência da change 13 quando informada. A Web identifica a cotação atual ou o preço da posição. Data de DY e data de câmbio da posição não são fornecidas de forma uniforme. A interface assinala a limitação. A API não cria um DY à falta de fonte. Valores obtidos por estimativa não devem servir para preenchimento fiscal.

## Acumulação

Premissas iniciais locais iguais nos simuladores, com R$ 3.000 de aporte mensal, 6,5% reais ao ano e 30 anos. Comparações conservadora e otimista usam −2 e +2 pontos percentuais em relação à base. Sem piso de rentabilidade. O retorno total real já considera reinvestimento, sem somar DY de novo.

- Taxa real anual em decimal, quando derivada de taxas nominais, igual a (1 + nominal)/(1 + inflação) − 1. A tela recebe diretamente a taxa real.
- Taxa mensal i igual a (1 + taxa real anual) elevado a 1/12, menos 1.
- B(m) = B(m−1) × (1+i) + aporte. Aporte no fim do mês, constante em reais de hoje.
- Em i=0, B(m) = saldo inicial + m × aporte. Em i diferente de zero, a conferência independente pode usar saldo inicial × (1+i)^m + aporte × ((1+i)^m−1)/i.
- Sem arredondamento de saldos intermediários. Gráfico e tabela usam aniversários da mesma trajetória. Primeiro alcance verificado mensalmente, inclusive no mês zero. Se não houver alcance no horizonte, o prazo é nulo. Não extrapolar uma data.
- Sem impostos, custos, variação futura das taxas ou retiradas efetivas. Os parâmetros iniciais são hipóteses de simulação.

## Casos de conferência

| Entrada sintética | Resultado |
|---|---|
| 10 unidades com direito de R$ 1 e 100 atuais | R$ 10 recebidos |
| Parcela futura de R$ 7 | R$ 7 anunciados e nenhuma alteração do recebido |
| Livro parcial sem pagamentos utilizáveis | Valor indisponível |
| Meta de R$ 5.000 a 5%, revisão 7 | R$ 1.200.000 |
| Meta local de R$ 8.000 a 4% | R$ 2.400.000 sem alterar a revisão 7 |
| R$ 100 por mês, saldo 0, retorno 0, renda R$ 4 e retirada de 4% | R$ 1.200 no mês 12 |
| R$ 100 iniciais, aporte e retorno nulos | Sem alcance em 30 anos |
| R$ 1.200 iniciais para a mesma meta | Mês 0 |
| R$ 1.000 iniciais, retorno real de 10%, sem aporte | R$ 1.100 ao fim do primeiro ano |
| Inflação e nominal de 5% | Retorno real zero |
| DY hipotético de 7% e de 6% | 172 e 200 unidades, respectivamente |
