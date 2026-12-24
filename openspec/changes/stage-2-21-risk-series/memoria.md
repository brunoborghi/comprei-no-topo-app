# Memória de cálculo · Risco mensal v1

## Origem e elegibilidade

GET /api/v1/portfolio acrescenta risk opcional à resposta em memória. Usa o ReturnReport selecionado pela revisão da rentabilidade, inclusive no pedido de revisão anterior. As exposições a juros usam as posições atuais do snapshot. A revisão do relatório não reconstrói posições históricas de renda fixa. A projeção com status diferente de current suprime o bloco. A implementação não escreve séries nem altera o livro.

Retornos percentuais em BRL pelo Dietz modificado mensal da change 14. Numerador igual a fechamento menos abertura, menos fluxo líquido, mais renda. Denominador igual à abertura mais fluxos ponderados pelo tempo. Usar returnPct, nunca o acumulado. O motor da 14 permanece intacto. Cada série usa seu próprio agregado, inclusive a carteira. Nenhuma média de volatilidades individuais substitui o retorno da carteira.

Janela de 36 competências de calendário encerradas até through. Se through não for o último dia do mês, excluir a competência aberta. Não usar o relógio do dispositivo. Abertura ou fechamento estimado, lacuna, mês duplicado, referência sem origem e retorno ausente não geram observação. Não completar com zero, carregar o último preço ou alinhar pela posição na lista. Índice por AAAA-MM. Mínimo de 12 observações por indicador. A amostra pode ser descontínua. Cobertura mensal de cada indicador igual a n/36. O mínimo permite uma estimativa, sem certificar a completude financeira da change 14.

## Indicadores

| Indicador | Amostra | Regra |
|---|---|---|
| Volatilidade anual em % | Retornos do próprio escopo | Desvio padrão amostral, divisor n−1, multiplicado por √12. Série constante válida produz 0. |
| Sharpe | Retorno e CDI do mesmo mês | Excesso aritmético mensal sobre o CDI composto de dados diários da 14. Média do excesso dividida pelo desvio amostral do excesso, vezes √12. Excesso constante gera constant_excess. |
| Beta | Retorno e variação mensal do IBOV em BRL | Covariância dividida pela variância do índice nas mesmas datas. Referência constante gera constant_benchmark. Sem referência, n=0. |
| Correlação | Interseção mensal para cada par | Pearson, soma dos produtos centrados dividida pela raiz do produto das somas dos quadrados centrados. Série constante gera constant_series, inclusive na diagonal. |
| Concentração | Saldos positivos atuais | HHI igual à soma dos pesos percentuais ao quadrado. Posições efetivas na Web iguais a 10.000/HHI quando positivo. Independe das séries. |
| Juros | Tesouro e renda fixa com saldo positivo | Choque paralelo +200 pb. Impacto aproximado em reais igual a −0,02 × duração modificada em anos × saldo. Exibição por título e vértice quando identificado. Não é reprecificação integral nem curva de choques independentes. |

Insuficiência precede a divisão. A resposta usa n e reason=insufficient_overlap com valor ausente ou nulo. Em uma constante comparada com referência variável, o beta pode ser zero. No Flutter a duração escolhida pelo usuário só afeta a parcela sem observação e não aumenta a cobertura. A Web mostra apenas a sensibilidade observada. Não há persistência de hipóteses ou alterações de metas.

## Referências opcionais

CNT_RISK_INPUTS recebe JSON de configuração do servidor, carregado uma vez por processo. Exemplo **exclusivamente sintético**, insuficiente para beta.

```json
{"ibov":{"source":"fixture-v1","returnsPct":{"2025-11":1.2,"2025-12":-0.3}},"durations":[{"ticker":"T1","indexer":"IPCA","maturity":"2029-01-01","asOf":"2025-12-31","modifiedYears":3,"vertex":"3Y","source":"fixture-v1"}]}
```

A referência do IBOV deve conter variações percentuais mensais do índice, com origem e revisão identificadas. Não usar composição do índice ou aproximação por ETF. Para duração exigir ticker, indexador, vencimento e data de preço idênticos, preço sem motivo de indisponibilidade, um único registro, origem e vértice. Não aplicar a produto customizado. Duração não é prazo até o vencimento. Configuração ausente mantém as referências indisponíveis. O servidor valida forma e compatibilidade. Autenticidade e licença da fonte dependem de homologação antes de habilitar dados reais.

O relatório contém origem, janela, revisão, linhas por classe e instrumento e triângulo superior de pares por escopo. Amostras podem variar de par para par. Não tratar a matriz como matriz de covariância validada para otimização. As classes presentes são processadas separadamente. Instrumentos limitados aos primeiros 20 por chave ordinal, com omittedInstruments explícito. O limite não afeta o cálculo agregado da carteira. Custo por escopo com k séries e janela W igual a O(k²W) após indexar as séries uma vez, sem cache persistido por filtro.
