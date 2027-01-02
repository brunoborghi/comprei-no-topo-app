# Rentabilidade

Para quem usa o app e quer saber por que Resultado e Rentabilidade mostram números diferentes.

## Dois números, duas perguntas

| Número | Pergunta | Proventos | Aportes |
|---|---|---|---|
| **Resultado** | Quanto o que eu tenho vale a mais do que paguei? | Não entram | Mudam o custo |
| **Rentabilidade** | Quanto o investimento rendeu no período? | Entram os pagos | Não contam como ganho nem perda |

## Resultado, em palavras

Valor atual menos o custo. Em percentual, essa diferença dividida pelo custo. Só entram posições com preço e custo disponíveis.

## Rentabilidade, em palavras

O app usa a rentabilidade ponderada pelo tempo, chamada TWR. Ela funciona como a cota de um fundo:

1. A cota começa em 1.
2. A cada dia, ela sobe ou desce com os preços e com os proventos pagos.
3. Um aporte compra cotas novas, e uma retirada resgata cotas. Nenhum dos dois muda o valor da cota.
4. A rentabilidade do período é a variação da cota.

Os períodos se multiplicam. Eles não se somam.

## Exemplo

Números inventados. Você compra 10 unidades a R$ 10,00. O preço vai a R$ 12,00. Você compra mais 10 unidades a R$ 12,00. O preço cai a R$ 9,00.

- **Rentabilidade:** alta de 20% e depois queda de 25%. 1,20 × 0,75 = 0,90. A rentabilidade é de **−10%**.
- **Resultado:** o custo é R$ 100,00 + R$ 120,00 = R$ 220,00, e o valor é 20 × R$ 9,00 = R$ 180,00. O resultado é de −R$ 40,00, ou **−18,2%**.

O resultado é pior porque metade das unidades foi comprada no preço mais alto. A rentabilidade mede o ativo. O resultado mede o seu dinheiro nele.

## O segundo cálculo

A linha **Rentabilidade (Dietz)** usa outro método, mensal. Ela considera em que dia do mês cada aporte entrou e serve para conferência. Os dois números podem ser um pouco diferentes.

## Quando falta um dado

- **Estimado:** faltou uma cotação ou uma data, e a conta usou o último preço, o custo ou uma taxa de referência.
- **Traço:** não há base para calcular. O acumulado para no mês que falta, e o app não trata a falta como zero.

[Pendências](../telas/pendencias.md) lista esses meses e o motivo de cada um.

Conferido em 2027-01-02.
