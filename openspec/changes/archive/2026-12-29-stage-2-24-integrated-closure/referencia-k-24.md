# Referência K · rodada privada de 24/12/2026

**Atualização de escopo em 24/12/2026.** O [aceite gerencial mensal](gerencial-24.md) substitui as exigências anteriores de comprovantes para IRDM11 e PTAX. RDBs e informes por exercício ficam para outra etapa. Os resultados históricos e as restrições fiscais permanecem registrados abaixo.

**5.1 executada localmente. Aceite financeiro bloqueado.** O replay privado reconferiu 1.682 movimentos e 1.259 pagamentos com corte em 20/12/2026. Na primeira rodada foram executadas duas importações limpas com K e uma com a candidata de fonte oficial única para J e K. O comparador externo permaneceu fora das fórmulas e das tolerâncias. Nenhuma alteração foi publicada remotamente.

## Controle dos pagamentos

O vetor da primeira rodada K e o da candidata coincidem com o controle anterior em identificador, mês, classificação e indicador de líquido. Foram 980 compatíveis em bruto e líquido e 279 pendentes. Os pendentes se repartem em 131 fora da fonte nacional, 99 sem evento datado, 31 com tributação em análise, 14 ambíguos, três diferenças brutas e uma amortização. O controle de PTAX conta 86 referências do mesmo dia e uma do dia útil anterior. A revisão histórica de 321 pares ISIN e competência, com 145 conflitos e 176 casos de um único calendário, pertence a outro universo. Não somar aos pagamentos nem deduzir encerramento pelo aumento de pontos.

## Cobertura mensal comparada

| Série | Total | K verificados | K estimados | Candidata verificados | Candidata estimados | Ainda indisponíveis na candidata |
|---|---:|---:|---:|---:|---:|---:|
| Instrumentos | 2.760 | 35 | 663 | 35 | 918 | 1.807 |
| Classes | 473 | 35 | 7 | 35 | 69 | 369 |
| Carteira | 82 | 0 | 0 | 0 | 0 | 82 |

O cruzamento por série e competência não perdeu nem rebaixou pontos disponíveis. Os 255 novos pontos de instrumento e 62 de classe são estimativas. Persistem 81 primeiras lacunas de proventos e uma de fechamento no agregado. Contagem exploratória de competências com ao menos uma série individual com retorno disponível, resultado, base positiva e sem lacuna encontrou 73 em K e 79 na candidata. Essa contagem não atesta a resposta HTTP do recorte gerencial nem substitui a taxa da carteira.

## Precisão e incidente de reprodutibilidade

O controle JSON usual com números de dupla precisão não detectou diferenças nos retornos já publicados. A comparação dos literais decimais com inteiros de escala comum encontrou uma diferença de 10⁻²⁸ ponto percentual em uma taxa compartilhada entre K e a candidata. Duas importações independentes do próprio K também diferiram em uma taxa por 10⁻²⁸ ponto percentual, 55 capitais e 30 fluxos ponderados, máximos absolutos de 3 × 10⁻²⁴ e 2 × 10⁻²⁴ nas duas últimas medidas. O identificador de revisão variou. A mesma execução manteve a revisão entre cálculo, releitura e GET. O desempate por ID de documento aleatório foi reproduzido em dois dos seis casos sintéticos de negociações no mesmo dia. ObservedReturns agora considera a chave estável da origem antes do ID gerado para compras, aportes, vendas e retiradas. A ordem por data e prioridade de tipo foi mantida. Os seis casos passaram sem arredondamento artificial.

## Confirmação após a correção

Foram repetidos K e a candidata, preservando as saídas iniciais. Duas novas execuções da variante final de [fonte única](fonte-oficial.md) produziram relatórios e revisões idênticos. A comparação decimal exata contra K com o mesmo desempate não perdeu nem modificou percentual disponível. O [resultado](resultado-k-24.json) registra 73 meses gerenciais no controle e 79 na candidata pelo próprio ManagementComparison.Build, com 78 meses contendo estimativas nesta última. Não houve reclassificação de pagamento. A série agregada permanece indisponível. A garantia de reprodução cobre os movimentos com chaves externas estáveis ensaiados.

## Execução e reprodução restrita

Windows, .NET 10 Release, Firestore Emulator 1.19.8 exclusivo em loopback 18614, Kestrel local 18615, sem sessão de interface. InvestorHistoryReplay.LocalOnly comparou a entrada CSV ao payload local, importou em cinco lotes de até 400 com repetição do recibo, releu o livro, reconferiu a revisão e exercitou a API autenticada. Com K passaram qualidade.cjs, p0.cjs e mensal-k.cjs da 14e. Com a candidata passaram qualidade.cjs e p0.cjs. O comparador histórico de J para K pertence aos artefatos anteriores.

| Execução | Leitura ms | Persistência ms | Releitura ms | Snapshot bytes | Resumo bytes | Série separada bytes |
|---|---:|---:|---:|---:|---:|---:|
| K após correção | 199 | 200 | 200 | 3.082.136 | 568.268 | 310.300 |
| Candidata final 1 | 269 | 213 | 192 | 3.106.110 | 568.272 | 348.470 |
| Candidata final 2 | 221 | 245 | 221 | 3.106.098 | 568.260 | 348.470 |

Uma amostra por linha, sem inferência de SLA ou custo remoto. Para repetir nesta estação, compilar a API em Release e usar o auxiliar local ignorado da pasta build do app. Os parâmetros 14 e 24 preservam G, H e I, alternando apenas os pinos J e K. Cada execução exige uma etiqueta inédita. O auxiliar usa os insumos locais reservados, define INV14_UI=0, executa o teste com emulador novo e encerra apenas esse emulador. O verificador local imprime agregados. Não transmitir os arquivos de build ou logs. Na raiz da API

~~~powershell
& ../comprei-no-topo-app/build/replay-k24.ps1 -Release 24 -Tag rodada2
node ../comprei-no-topo-app/build/check-k24.cjs k24-replay-24-rodada2
~~~

Para reproduzir a confirmação final na raiz do app, executar python tool/market14/compare24.py build/k24-replay-14-stable1 build/k24-replay-24-final1 build/k24-replay-24-final2. Os arquivos de origem privados não fazem parte do repositório. O roteiro público anterior permanece em [mensal K](../2026-12-29-stage-2-14e-financial-acceptance/mensal-k.md). A decisão de aceite continua dependendo da verificação independente das lacunas e de cada janela.
