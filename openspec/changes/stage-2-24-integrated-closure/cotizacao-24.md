# Cotização diária e comparação externa

Ensaio privado de 24/12/2026. Comparação exploratória da série gerencial sem RDB da revisão 00033-h6n com a tabela geral do Investidor 10. Nenhum RDB na janela inicial. A referência externa tem duas casas decimais. Os retornos individuais, fluxos, identificadores e arquivos de origem ficam fora do repositório.

## Evidência e hipótese

Relatório de atendimento de 11/08/2026, páginas 3 a 6. O exemplo é de Stocks em USD, com início informado em outubro. Descreve cota inicial 1, variação diária, emissão e resgate a preço do dia, proventos, continuidade após vendas e razão entre cotas mensais. Aplicar à carteira geral em BRL em março é hipótese. O anexo não fixa a ordem intradiária, o tratamento do caixa, a primeira marcação ou os ajustes corporativos. Confirmar identidade e corte antes de usar os totais do anexo. A composição muda no tempo, portanto o intervalo dos acumulados individuais não é um limite geral do TWR.

## Como reproduzir

1. Usar as operações da importação reconciliada, em ordem de data, e os recebimentos líquidos exportados por data de pagamento, uma vez. Bloquear moeda diferente de BRL, taxas não tratadas, venda sem saldo ou dia de operação ausente. Não misturar proventos da exportação com os do motor.
2. Ler COTAHIST_A2020 da B3, mercado 010, fator 1, último preço em centavos. Usar PU Base Manhã do Tesouro por vencimento e data. Exigir marcação de cada posição aberta. Entre 25/03 e 31/08 foram 110 pregões, 69 operações e 17 instrumentos. A conferência de março a maio cobriu 310 pares de data e instrumento, incluindo dias anteriores à entrada.
3. Partir de cota 1 antes da primeira operação. Usar compras brutas como entradas no início e vendas como retiradas no final, sem saldo de caixa carregado. Multiplicar diariamente por (valor final + vendas + proventos líquidos) / (valor anterior + compras). Usar preços executados nos fluxos e fechamento nas posições. Incluir o retorno da primeira data. Dividir a última cota pela anterior ao mês e subtrair 1. Conferir produto dos fatores mensais contra a cota final sem arredondamento intermediário.
4. Recalcular Dietz com os mesmos insumos. Para mês de N dias e dia d, ponderar compras por (N−d+1)/N e vendas por (N−d)/N. Comparar separadamente a série publicada, que usa seu próprio livro de proventos e estimativas.

## Resultados em pontos percentuais

Erros absolutos médios contra a tela, março a agosto de 2020, com peso igual por mês.

| Cenário | Erro médio |
| --- | ---: |
| API publicada | 5,7154 |
| Dietz com insumos do ensaio | 5,7319 |
| Cotização diária com fluxos brutos | 0,3004 |
| Cotização com fluxos líquidos por dia | 0,9088 |
| Compras no fim do dia após a primeira data | 1,9334 |
| Controle sem proventos | 0,2837 |

Março tem sete operações, cinco pregões e nenhum pagamento registrado. O denominador mensal ponderado equivale a 27,24% do fluxo líquido. Restringir Dietz aos sete dias corridos reduz o desvio para 0,3124 p.p. A cotização diária reduz de 28,3319 para 0,2293 p.p. A troca entre PU base, compra e venda altera menos de 0,0002 p.p. Dividir pelas compras brutas aproxima março, mas falha em abril. Não aplicar exceção ao primeiro mês.

Abril e maio coincidem à precisão da tela na cotização bruta. Em maio o Dietz sem o recebimento exportado reproduz a API. Conferir vínculo, direito e data antes de atribuir causa. O controle sem proventos perde a coincidência de maio e não justifica suprimir pagamentos. Junho e julho conservam desvios de 0,7779 e 0,6588 p.p. Em julho e agosto a API publicada fica mais próxima da tela.

## Pendências de aceite

- Setembro isolado por falta de cota da previdência em 30/09. Usar custo apenas como sensibilidade nessa data deixa 0,1970 p.p. de diferença. Não incluir no erro médio.
- Obter cotas diárias da referência entre 25 e 31/03 e reconciliar o momento dos fluxos e o tratamento de caixa. Conferir eventos, proventos e preços por ativo em junho e julho.
- Para outubro em diante, tratar calendários distintos, posições internacionais, PTAX, operações fora de pregão e eventos. Exigir rastreabilidade de proxies e impedir encadeamento por lacunas. Comparar janelas iguais e isolar RDBs na referência.
- Manter a paridade de 82 meses em aberto. Sem troca do método em produção, alteração fiscal, contratual ou de interface.
