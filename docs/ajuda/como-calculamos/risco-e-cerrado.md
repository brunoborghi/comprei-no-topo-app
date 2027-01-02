# Risco e Cerrado

Para quem usa o app e quer entender os indicadores de [Risco e metas](../telas/risco-e-metas.md).

Os indicadores descrevem o passado da carteira. Eles não preveem o futuro e não recomendam operação.

## Concentração

- **Concentração (top 3):** o peso das três maiores posições.
- **Diversificação (HHI):** a soma dos quadrados dos pesos. Abaixo de 1.500, diversificada. De 1.500 até menos de 2.500, moderada. A partir de 2.500, concentrada.

Exemplo: três posições com 50%, 30% e 20%. 50² + 30² + 20² = 2.500 + 900 + 400 = **3.800**, concentrada. Dez posições de 10% dão 1.000.

## Oscilação e retorno

Estes indicadores usam de 12 a 36 meses fechados. Com menos de 12, ficam sem número.

| Indicador | Conta em palavras |
|---|---|
| **Volatilidade anual** | O desvio padrão dos retornos mensais × a raiz quadrada de 12 |
| **Beta** | Quanto a carteira variou junto com o Ibovespa. Em 1,00, tende a acompanhar |
| **Índice de Sharpe** | O retorno acima do CDI dividido pela oscilação desse excedente, em base anual |
| **Correlação** | De −1 a 1: se duas classes ou dois ativos andam juntos |
| **Queda máxima** | A maior perda entre um topo e o ponto mais baixo que veio depois |
| **VaR mensal** | Valor da carteira × volatilidade anual ÷ raiz quadrada de 12 × 1,645 |

Exemplos:

- Em 12 meses, metade rendeu 0% e metade, 2%. O desvio padrão é de 1,04%, e a volatilidade anual, de **3,6%**.
- Se o Ibovespa rendeu metade disso em cada mês, o Beta é **2,00**.
- Uma carteira de R$ 100.000,00 com volatilidade de 18% tem VaR mensal de R$ 100.000,00 × 18% ÷ 3,464 × 1,645 = cerca de **R$ 8.548,00**. Em 95 de cada 100 meses, a perda estimada não passa desse valor.

## Desvio da meta

Peso de hoje menos o peso que você definiu. Com 28% hoje e meta de 25%, o desvio é de 3 pontos percentuais.

## Diagrama do Cerrado

1. Você dá uma nota de 1 a 10 a cada ativo. Sem nota, vale 5.
2. O peso ideal é a nota do ativo dividida pela soma das notas.
3. O app soma o aporte simulado à carteira e calcula quanto falta para cada ativo chegar ao peso ideal.
4. O aporte é dividido entre os que estão abaixo, na proporção do que falta. Nenhuma venda é simulada.

Exemplo: dois ativos com a mesma nota, um com R$ 8.000,00 e outro com R$ 2.000,00. Com aporte de R$ 5.000,00, o total vai a R$ 15.000,00 e o ideal é R$ 7.500,00 para cada um. O primeiro já passou disso. O aporte inteiro vai para o segundo.

O resultado depende só das notas que você deu. Ele não avalia o ativo.

## Simulador de estresse

- **Queda da bolsa:** a mesma queda em ações, fundos imobiliários, fundos listados, ETFs, BDRs, ações dos Estados Unidos e cripto. Com R$ 1.000,00 de carteira e R$ 600,00 nesses ativos, uma queda de 20% tira R$ 120,00 e deixa **R$ 880,00**.
- **Alta de 2 pontos na Selic:** perda de cerca de 2% × a duração, em anos, sobre Tesouro e renda fixa. Com R$ 400,00 e duração de 3 anos, são **R$ 24,00** a menos.

Conferido em 2027-01-02.
