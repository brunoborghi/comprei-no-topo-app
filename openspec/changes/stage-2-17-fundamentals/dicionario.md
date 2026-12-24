# Dicionário da change 17

A versão annual.v1 distingue os demonstrativos do emissor da cotação do instrumento. Vigência dos índices anuais pelo último exercício aceito, indicado por fiscalYear. updatedAt é a coleta, não a publicação contábil. A revisão da DRE por ano fica em revisions. Não presumir que um relatório coletado hoje já existia na data de uma operação antiga.

## Matriz

| Indicador | Base e denominador | Unidade e classe | Disponibilidade |
|---|---|---|---|
| P/L | Preço do papel dividido pelo lucro por ação da janela informada | vezes, ações | Múltiplo do provedor. Não dividir por zero nem premiar resultado não positivo |
| P/VP | Preço dividido pelo patrimônio por ação ou cota | vezes, ações e FIIs | Valor positivo do provedor. Não confundir com patrimônio do investidor |
| LPA | Lucro atribuível à classe dividido pela média ponderada de ações | moeda por ação | Perfil do papel, sem rateio estimado entre PETR3 e PETR4 |
| VPA | Patrimônio atribuível dividido pelas ações ou cotas da posição contábil | moeda por papel | Perfil, com base positiva |
| EV/EBITDA | Valor empresarial dividido por EBITDA positivo do mesmo período | vezes, companhias não financeiras | Indisponível sem EV e EBITDA compatíveis |
| ROE anual | Lucro líquido anual sobre patrimônio líquido positivo de encerramento do mesmo exercício | %, emissor BR | Política de patrimônio final, não médio. O ROE do perfil tem período próprio do fornecedor |
| ROIC | Resultado operacional após impostos sobre capital investido da janela | %, companhia operacional | N/D até existir base verificável de NOPAT e capital. Nenhum fator aplicado ao ROE |
| DY 12 meses | Soma positiva dos proventos por papel com data ex na janela móvel de 365 dias dividida pela cotação | %, instrumento | Depende da cobertura de eventos. Não representa fluxo pessoal ou certificação de proventos da 14 |
| Margem líquida | Lucro líquido anual sobre receita positiva | %, emissor | Zero e prejuízo preservados |
| Margem EBITDA | EBITDA anual sobre receita positiva | %, emissor | Ausência de EBITDA não implica zero |
| Dívida líquida/EBITDA | Dívida bruta menos caixa, sobre EBITDA anual positivo | vezes, emissor | Exige dívida e caixa explícitos, balanço do mesmo ano. Caixa líquido pode produzir valor negativo |
| Liquidez corrente | Ativo circulante sobre passivo circulante positivo | vezes, emissor | Pendente sem os dois saldos |
| Vacância física | Área vaga sobre área locável positiva na data do relatório | %, FII de imóveis | Não confundir com vacância financeira. Sem relatório compatível permanece N/D |
| Cap rate | Resultado operacional imobiliário anual sobre valor de referência dos imóveis | %, FII de imóveis | Sem substituição por DY ou valorização |
| CAGR de receita e lucro | 100 × ((final/inicial) elevado a 1/5 − 1) | % ao ano, emissor | Seis exercícios consecutivos. Cada série requer seis valores estritamente positivos |
| Volume de sessão | Unidades negociadas no pregão | unidades do papel | sessionVolumeUnits, sem conversão para reais |
| Liquidez média financeira | Média do volume financeiro em sessões documentadas | milhões da moeda por sessão | liquidezMediaM nulo até a fonte comprovar a janela |
| Máxima e mínima 52 semanas | Extremos do provedor, moeda do papel | preço | Não são retorno de 12 meses. Sem série não se cria curva sintética |
| Retorno de período | Variação entre pontos compatíveis com o mesmo ajuste e moeda | %, instrumento | Não derivar de extremos, cotação atual ou variação diária |
| Beta e volatilidade | Covariância com benchmark sobre variância positiva do benchmark, ou desvio dos retornos anualizado pela frequência | adimensional e % | Sem série, calendário e benchmark verificáveis ficam fora do Comparador |

## Política de entrada

* Demonstrações anuais brasileiras, números em BRL. O contrato normaliza unidades, milhares, milhões ou bilhões para bilhões antes das divisões entre demonstrações. Sem escala declarada assume reais. Sem marcador de periodicidade assume anual para compatibilidade com o conjunto anual. Conferir essas duas convenções antes de promover outro provedor.
* DRE e balanço são selecionados separadamente. Havendo mais de uma linha no ano, exige-se versão numérica em todas e uma única maior versão. Sem desempate confiável o ano não é escolhido por posição no arquivo. Não unir emissores conflitantes. Uma classe explícita incompatível bloqueia a DRE corporativa.
* O retorno das razões usa pontos percentuais ou múltiplos, arredondados a duas casas. Zero observado é distinto de null. Valores nulos podem ser omitidos pelo serializador. Os totais monetários da DRE não são preços por ação.
* Códigos em reasons incluem six_consecutive_years_required, ambiguous_revision, non_positive_series, missing_input, missing_nopat_or_invested_capital, issuer_conflict, not_applicable, reference, unverified_revision e disabled.
* A diretriz de não substituir ROIC por ROE é coerente com a distinção entre resultado operacional e patrimônio apresentada no [material de finanças corporativas da NYU](https://pages.stern.nyu.edu/~adamodar/podcasts/cfspr22/session12slides.pdf#page=19). A exigência de seis valores positivos é política conservadora do produto.
