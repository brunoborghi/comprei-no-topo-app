# Fonte oficial única · corte de 20/12/2026

**Atualização de escopo em 24/12/2026.** O [aceite gerencial mensal](gerencial-24.md) substitui as exigências anteriores de comprovantes para IRDM11 e PTAX. RDBs e informes por exercício ficam para outra etapa. Os resultados históricos e as restrições fiscais permanecem registrados abaixo.

## O que uma fonte comprova

Uma única fonte oficial competente para o fato basta. Não se exige concordância de dois calendários comerciais. Aceitar um documento de distribuição não dispensa verificar qual ativo gerou o direito ou qual foi seu preço de fechamento. Um preço na B3 não comprova crédito líquido na conta. Havendo fontes oficiais conflitantes para o mesmo fato, confirmar revisão, vigência e retificação antes de escolher.

| Fato | Evidência suficiente para esse fato | Controle mantido |
|---|---|---|
| Rendimento de FII | Informe vigente no [Fundos.NET, indicado pela CVM](https://cvmweb.cvm.gov.br/SWB/Sistemas/SCW/CPublica/CPublica.asp?SemFrames=True) | Bloco do ISIN, emissor, data-base, pagamento, multiplicidade e valor original. Recibo separado da cota. |
| Ação nacional | Comunicado do RI ou [acervo de companhias da CVM](https://dados.cvm.gov.br/dataset/cia_aberta-doc-ipe) | Protocolo ou conteúdo vinculado ao acervo, datas, valor, dividendo e JCP separados. |
| Identidade e preço | [COTAHIST da B3](https://www.b3.com.br/pt_br/market-data-e-indices/servicos-de-dados/market-data/historico/mercado-a-vista/cotacoes-historicas/) | Mercado à vista, ISIN, fechamento positivo e fator unitário. |
| Ausência de distribuição | Declaração explícita do emissor ou administrador para a competência completa e o instrumento | Ausência em página, lacuna de download ou calendário vazio não provam zero. |
| Crédito, principal de RDB, retenção e custo de conversão | Extrato ou comprovante da instituição com os campos necessários | Conciliar vínculo, titular, lote ou operação. Não imputar principal, imposto ou câmbio individual. |

## Universo público e implantação

O [gerador](../../../../tool/market14/official24.py) lê o acervo já capturado, sem consulta à carteira. Confere a cadeia G/H/J/K, a auditoria das revisões do inventário Fundos.NET, as correspondências XML, os hashes dos documentos e os fechamentos B3. Para as ações, reutiliza a extração anterior vinculada ao conteúdo arquivado. Não houve nova leitura manual de todos os comunicados nem atualização do inventário remoto. Os calendários internacionais de K continuam estimativas com o critério original. Não foram promovidos a fonte oficial.

| Competências com eventos e fechamento elegíveis | K | Candidata final | Novas |
|---|---:|---:|---:|
| FIIs | 895 | 1.338 | 443 |
| Ações nacionais | 19 | 203 | 184 |

Dos 321 pares de revisão da K, 320 passaram pela triagem documental da candidata, incluindo os 145 conflitos com calendários e 175 dos 176 casos com uma concordância secundária. IRDM11 em novembro de 2025 continua sem fechamento à vista. A triagem não significa 320 novos pagamentos conciliados. As outras 123 inclusões de FIIs vêm do acervo sem calendário coincidente nessa coorte. Os totais não incluem dezembro parcial. A candidata recusou cinco pares no conjunto fechado, três por fechamento, um por identidade na data-base e um por bloqueio ou mudança de identidade.

A primeira variante tinha 1.336 competências de fundos. Exigia negócio B3 na data-base mesmo para informe vigente e único do administrador. IRIM11 em setembro de 2021 exemplifica o problema. O [informe 212840](https://fnet.bmfbovespa.com.br/fnet/publico/downloadDocumento?id=212840) tem data-base anterior ao único negócio à vista encontrado naquele mês. A variante final aceita identidade documental única quando não houve negócio na data-base, recusa contradição e exige fechamento. As duas inclusões adicionais não alteraram o total de pontos na carteira.

Na raiz do app, executar python tool/market14/official24.py com o acervo reservado disponível. [Manifesto público](manifesto-oficial.json) com hashes e contagens. Os arquivos release24j.txt e release24k.txt ficam em build/market14. Para o ensaio local usar os respectivos conteúdos em RETURN_MONTH_SHA256 e RETURN_EQUITY_SHA256, mantendo G, H e I. Não misturar K nova com J anterior. Para voltar, restaurar ambos os pinos de 14, reiniciar e reconciliar. Os pinos históricos não foram sobrescritos. Sem implantação.

## Lacunas e risco de dupla contagem

O [comparador](../../../../tool/market14/compare24.py) lê localmente três pastas de replay na ordem K, candidata e repetição. Exige igualdade das 1.259 classificações, do conjunto de pontos, dos percentuais e da qualidade já disponíveis, além de igualdade entre relatórios da candidata. [Resultado agregado](resultado-k-24.json) por janelas de 1, 3, 6, 12, 24, 36, 60 e 82 competências, incluindo o mês parcial no fim. Os totais são pontos, não ativos únicos.

A primeira lacuna do agregado em 81 competências foi cobertura de renda. A outra, em dezembro de 2026, foi fechamento e coexistiu com 22 lacunas de renda, 12 de fechamento, três de baixa, uma de posição não suportada e uma de desdobramento por instrumento. Três pontos foram calculáveis nessa competência, ainda parcial. Abril, maio e junho de 2020 não têm sequer base para recorte mensal. Não interpolar esses meses. O recorte gerencial da candidata alcançou 79/82 competências. Em 78 há algum instrumento estimado. Os recortes têm composição variável e não formam taxa integral encadeável.

## RDB, fração e conversão

O [controle das baixas](../../../../tool/market14/withdrawals24.py) reutiliza a leitura do extrato reservado da rodada anterior. Verificou a aritmética de 617 resgates e confrontou 595 vendas do livro. Nas quatro baixas descobertas em três instrumentos, três coincidem com o conjunto dos brutos do mesmo instrumento e dia. Uma está fora da cobertura do extrato encerrada em março de 2026. A igualdade dos brutos não identifica o principal liberado nem o saldo por lote. Não utilizar os 97 pontos mensais afetados como se fossem 97 resgates distintos. Para encerrar, exigir o extrato por contrato e lote com saldo inicial, principal resgatado, saldo final, rendimento, tributo, tarifas e líquido.

A [demonstração do fundo, página 8](https://fnet.bmfbovespa.com.br/fnet/publico/downloadDocumento?id=1247180) confirma o fator de 0,884794245 e a parcela patrimonial de R$ 73,78706886. O [comunicado final do leilão](https://fnet.bmfbovespa.com.br/fnet/publico/downloadDocumento?id=1080455) confirma o parâmetro de R$ 67,9790661 por unidade fracionária, com pagamento anunciado para 14/01/2026. O replay validou o arredondamento a centavos. Não somar fração à renda, duplicar amortização ou considerar comprovado o crédito individual. Faltam o lançamento da custódia e o custo efetivamente transferido.

As 87 operações internacionais têm referência PTAX disponível, 86 no próprio dia e uma no dia útil anterior. Permanecem estimativas. O documento de câmbio por negócio precisa vincular data, moeda, valor, taxa e encargos. As 88 contribuições isoladas do relatório HTTP não representam operações de câmbio nem meses certificados.
