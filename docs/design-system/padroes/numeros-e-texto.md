# Números e texto

Para quem escreve um valor, uma data ou um rótulo na tela. Ao fim, você sabe o formato de cada dado e as regras de forma do texto.

## Formato

`CntFormat`, em [cnt_format.dart](../../../lib/core/utils/cnt_format.dart), é quem formata. Não monte o texto de um número à mão. Na tela, prefira [CntAmount](../componentes/dados/cnt-amount.md) para dinheiro e [CntDelta](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntdelta%2Festados) para variação: eles cuidam da cor, da máscara e do leitor de tela.

| Dado | Regra | Exemplo |
|---|---|---|
| Dinheiro | Duas casas, milhar com ponto | R$ 1.240,00 |
| Dinheiro curto | A unidade por extenso. Em componente, duas casas nos milhões | R$ 12,4 mil · R$ 1,24 mi |
| Dólar | "US$" antes | US$ 1.240,00 |
| Variação e rentabilidade | Duas casas, com sinal | +2,14% |
| Peso e alocação | Uma casa | 18,5% |
| Diferença entre percentuais | "p.p.", com sinal | +5,8 p.p. |
| Quantidade | Até oito casas, sem zeros no fim | 100 · 0,0425 |
| Múltiplo | Com "x" | 8,40x |
| Data | Completa ou curta | 12/03/2026 · 12 mar |
| Mês | Três letras minúsculas e o ano | nov/2025 |
| Data e hora | 24 horas | 12/03/2026 14:02 |
| Sem dado | Travessão. O leitor de tela diz "sem dado" | — |
| Não se aplica | "n/a" | n/a |

- O sinal negativo é o de menos (−), e não o hífen.
- Zero não tem sinal nem cor de ganho ou perda.
- Sem dado não é zero. Nunca troque um pelo outro.
- Todo número usa algarismos de mesma largura. Em coluna, alinha à direita, com as mesmas casas em todas as linhas.
- Não há espaço para o valor completo? `CntAmount` passa sozinho à forma curta e deixa o valor inteiro na dica.

**Idade de uma cotação.** "Agora", "Há 3 min" até uma hora, "Hoje às 14:02", "Cotação de ontem" e, mais antiga, "Fechamento de 26/12".

**Eixo de gráfico.** O rótulo é mais curto: "mar" e, quando o ano muda, "jan 26".

## Cor e sinal

Ganho e perda têm cor, mas a cor nunca vai sozinha: o sinal ou a seta diz o mesmo. Um valor que só informa, como o saldo, fica na cor do texto.

Número que muda na tela pode rolar uma vez, com `CntRollingNumber`. Em tabela, não: uma coluna inteira rolando atrapalha a leitura.

## Texto da interface

- **Título é substantivo curto:** "Compras", "Risco". Sem pergunta nem frase. Subtítulo só para período, base ou fonte.
- **Só a primeira palavra em maiúscula**, em título, botão e rótulo.
- **Botão começa com verbo** e diz o que acontece: "Salvar metas". O aviso de resultado repete o verbo: "Metas salvas".
- **Sem ponto final** em título, rótulo, botão e item curto. Frase inteira tem ponto.
- **Reticências só em espera:** "Salvando…".
- **Erro diz o que aconteceu e o que fazer**, sem código técnico.
- **Plural certo:** "1 item", "2 itens", com `CntFormat.plural`.

A frase de leitura de um gráfico fica sempre no rótulo do leitor de tela. Na tela, só aparece para quem liga "Mostrar leitura dos gráficos". O aviso de que falta dado aparece sempre.

## Relacionados

- [Vocabulário](../conteudo/vocabulario.md): o nome de cada indicador.
- [Tom](../conteudo/tom.md): quando cabe humor.

Conferido em 2027-01-02.
