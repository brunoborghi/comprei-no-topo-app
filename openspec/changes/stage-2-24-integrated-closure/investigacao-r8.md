# Revisão 8 · investigação de 24/12/2026

Somente leitura da carteira persistida. O [aceite da revisão 8](publicacao-twr-26.md) continua válido. Nenhuma implantação, nova reconciliação ou edição de lançamentos. Os percentuais individuais, o arquivo de movimentos e os ensaios ficam fora do Git.

## Reprodução e critérios

Reprodução das 82 taxas TWR da projeção 8 com a mesma implementação de domínio, posição inicial, referência privada até 20/12 e quatro pagamentos do livro posterior ao corte. O teste incluiu duas taxas de CDI após o corte. Desvio zero na precisão do CSV de produção. Foram executados 84 cenários incluindo o controle. Comparação contra a tabela mensal geral do Investidor 10 arredondada a duas casas. O limiar de 1 p.p. serve à triagem. Não substituir séries para minimizar o erro. Deltas abaixo são em pontos percentuais.

| Competência | TWR da revisão 8 menos tela | Ensaio e interpretação |
| --- | ---: | --- |
| Out/20 | +1,0565 | 21 entradas em USD. Usar fluxos líquidos no dia muda o mês em +0,0454 e deslocar aportes para o fim do dia em +0,0823. Postergar os fluxos de outubro em um dia, exceto 31/10, muda −0,0404. Os testes isolados não explicam a diferença. Conferir cotas diárias e preço de entrada internacional. |
| Dez/21 | +1,9673 | Fechar os preços em 29/12 muda −0,5060. Transferir a bonificação de ITSA4 para 03/01 muda −0,2458. |
| Jan/22 | −2,0199 | Os mesmos ensaios mudam janeiro em +0,5005 e +0,2427. No bimestre encadeado o desvio é só −0,0333. A concentração na virada sugere revisar a data da marcação. Não demonstra qual fonte está errada. |
| Dez/25 | +1,3110 | Usar somente os direitos pagos no lugar dos pagamentos exportados altera −1,0640. Corrigir só o grupo das conversões altera +0,1102. São testes independentes. |
| Dez/26 | −1,5995 | Com preços disponíveis até 23/12 e uma taxa diária adicional, o desvio simulado cai para −0,5817. Mês provisório. |

## Conversões e pagamentos

A comparação por externalId identificou oito pernas de conversão marcadas como Negociação no histórico persistido. O ZIP indica Conversão em tipo_operacao e Compra ou Venda em tipo_ordem_original. Pares em 23/11/20, 22/07/25, 02/12/25 e 10/12/25. O replay com apenas o grupo corrigido altera novembro de 2020 em +0,00594, julho de 2025 em +0,00267 e dezembro de 2025 em +0,11015. Os 92 totais com diferenças de arredondamento têm efeito menor que 0,0001 nos cinco meses. A API de importação infere Negociação quando group está vazio. A etapa exata da perda não foi demonstrada. Conferir o mapeamento e a carga de origem antes de corrigir. Mudança no histórico invalida o manifesto e exige regeneração e nova reconciliação.

Dos 1.259 pagamentos, nenhuma linha integralmente repetida. As 203 chaves exclusivas do Investidor 10 representam 226 parcelas, 154 chaves de símbolos sem histórico no livro. As duas chaves exclusivas do livro têm correspondência de parcela com data-base e valor coincidentes a um dia de distância. VRTA11 em 14/11/24 no livro e 15/11 na referência. Uma parcela de BBAS3 em 21/03/25 no livro e 20/03 na referência. Conferir as parcelas adicionais antes de fechar o confronto agregado. Permanecem 33 chaves comuns divergentes em valor.

Em dez/25 há seis chaves exclusivas da referência (IRS, IRDM11, GOOG, IRIM15, UNIP6 e META) e uma parcela adicional em EGIE3. A amortização de IRDM11 de 09/12 e o dividendo de IRIM15 de 16/12 têm natureza e datas-base diferentes. UNIP6 tem duas parcelas distintas. Retirar isoladamente pagamentos de IRDM11, UNIP6 e IRS muda o retorno em −0,5060, −0,3605 e −0,1237. Não há justificativa para exclusão automática.

## Dezembro e atualização de mercado

- [SGS 12 do BCB](https://api.bcb.gov.br/dados/serie/bcdata.sgs.12/dados?formato=json&dataInicial=17/12/2026&dataFinal=24/12/2026) consultada na manhã de 24/12. Taxas de 0,050788% nos dias 21, 22 e 23. Dia 24 ainda não constava. Dez ocorrências na revisão são pares produto-dia. Os ensaios com taxas em 21 e 22 ou em 21 e 23 reproduzem o mesmo TWR. Não é possível apontar univocamente a data ausente com os contadores atuais. O cache de 12 horas é uma hipótese, sem prova de falha específica. Acrescentar uma taxa reduz a contagem de dez para cinco e altera +0,01081.
- [COTAHIST de 22/12](https://bvmf.bmfbovespa.com.br/InstDados/SerHist/COTAHIST_D22122026.ZIP) e [23/12](https://bvmf.bmfbovespa.com.br/InstDados/SerHist/COTAHIST_D23122026.ZIP). Os 46 preços de controle no dia 22 coincidem com o arquivo instalado. Conferidos data, segmento 010, fator, faixa e unicidade. Aplicar o dia 23 altera +0,87426. Os maiores efeitos positivos são PMLL11, XPLG11, HGRU11 e VGIP11.
- Dez séries públicas Yahoo Finance chart com fechamento em USD de 21 a 23/12 e [PTAX SGS 1](https://api.bcb.gov.br/dados/serie/bcdata.sgs.1/dados?formato=json&dataInicial=18/12/2026&dataFinal=24/12/2026). Controle de 18/12 coincidente nas dez séries à precisão usada. As 30 marcações em BRL acrescentam +0,13273 sobre o cenário B3 e CDI. Fonte secundária gerencial.
- Efeito combinado de +1,01781 no TWR e +1,02119 no Dietz. Redução de 63,6% na diferença de dezembro. Quatro competências continuariam acima do limiar. Nenhuma mudança na revisão publicada.
- A foto de 20/12 tem 34 posições fora de RDB. A base publicada termina em 22/12 para 21 delas e 18/12 para dez. Previdência, BTC e ANT seguem sem série. O custo da previdência é 76,78% do saldo da foto. Não lançar a defasagem patrimonial como ganho mensal. Investigar cotas históricas e identificadores de DOC e BPYU para posições encerradas.

## Encaminhamento

Versionar a atualização de mercado separadamente do manifesto, conferir o CDI por data e revalidar com corte comum. Distinguir data de corte, última observação por fonte, datas sem CDI e taxas ainda não publicadas. No Flutter, consumir primaryManagement, dietzLinkedPct e sinais de qualidade sem misturar o escopo sem RDB. Não apresentar contagens de produto-dia como dias corridos. Nenhum código de interface alterado.
