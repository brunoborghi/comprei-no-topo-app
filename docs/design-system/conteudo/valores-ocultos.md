# Valores ocultos

Para quem põe um número pessoal na tela. Ao fim, você sabe o que a máscara cobre, o que continua à vista e onde a tela cobre mais.

Para que serve: abrir o app em público, ou mostrar uma tela a alguém, sem revelar o tamanho da carteira. A explicação para quem usa está em [Privacidade](../../ajuda/privacidade.md#ocultar-valores).

## O que cobre

| Coberto | À vista |
|---|---|
| Dinheiro: saldo, custo, resultado em reais, provento | Percentual: peso, rentabilidade, desvio da meta |
| Quantidade de ações, cotas e unidades | Código, nome e data |
| Preço médio, escrito ou marcado numa faixa | Cotação e dado de mercado |
| | A forma de um gráfico de linha, sem o eixo em reais |

O percentual e a cotação pública permitem estimar o preço médio. Isso é sabido e aceito: a máscara protege o **tamanho** da posição.

## Onde a tela cobre mais

São três exceções, decididas pelo responsável pelo produto:

1. **O percentual do Magic Number.** O número de cotas necessárias é público. Com o percentual, qualquer um calcula quantas a pessoa tem.
2. **O prazo e a data de chegada da Independência financeira.** A frase de abertura sai, e a projeção mostra só a forma das curvas: sem meta, sem ano e com a escala fora do zero. Do zero, a altura da curva daria o prazo.
3. **A intensidade das cores do mapa de Proventos.** Todas as células ficam iguais, e a legenda some. O tom mais forte diria qual mês pagou mais.

Exceção nova só com decisão dele. A pergunta é: o que está à vista, junto com um dado público, revela quanto a pessoa tem?

Há um caso à parte: **texto livre que a API escreve** e que pode citar um valor. No Imposto de Renda, o detalhe do registro vira "Detalhes ocultos", os avisos do mês viram uma contagem, e copiar, editar e gerar arquivos ficam desligados até mostrar os valores.

## Como a máscara aparece

- São cinco pontos, sempre: "R$ •••••". A quantidade de pontos não diz se o valor é grande.
- Ocultar e mostrar não muda o tamanho da tela.
- O leitor de tela diz "valor oculto". Ele nunca lê o número.
- A tela mantém a estrutura. Não troque o bloco inteiro por uma frase, a não ser onde se edita um valor: ali vale o [vazio `masked`](../padroes/estados.md#vazio).
- Aviso flutuante também obedece: "Compra de ITSA4 registrada.", sem a quantidade.

## Como fazer

| Situação | Use |
|---|---|
| Dinheiro | [CntAmount](../componentes/dados/cnt-amount.md): já segue a preferência. Em preço de mercado, passe `masked: false` |
| Quantidade ou outro texto pessoal | [CntMaskedValue](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntmaskedvalue%2Festados), com `placeholder` |
| Marca pessoal numa faixa | `private: true` na marca de [CntRangeBar](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntrangebar%2Festados) |
| Frase de abertura | O parâmetro `masked` da função |

Confira também o que não se vê: o rótulo do leitor de tela, a dica do ponteiro, a tabela de um gráfico e o que vai para a área de transferência.

A preferência fica em `PrivacyCubit`. O teste que percorre as telas é [personal_figures_mask_test.dart](../../../test/features/privacy/personal_figures_mask_test.dart): bloco novo com valor pessoal entra nele.

Conferido em 2027-01-02.
