# 5.3 · Conferência fiscal da API · 24/12/2026

**Atualização de escopo em 24/12/2026.** O [aceite gerencial mensal](gerencial-24.md) substitui as exigências anteriores de comprovantes para IRDM11 e PTAX. RDBs e informes por exercício ficam para outra etapa. Os resultados históricos e as restrições fiscais permanecem registrados abaixo.

**Executado em massa sintética. Aceite independente impedido.** Nos arquivos versionados dos três projetos, localizei [informes da 08](../2026-12-29-stage-2-08-tax-guardrails/informes.csv) e [exemplo da 15](../2026-12-29-stage-2-15-tax-reconciliation/informe.json). São artefatos de desenvolvimento. Nenhum informe independente de instituição foi usado e nenhuma carteira pessoal foi consultada.

## Critério de comparação

A [Lei 8.981, art. 65](https://www.planalto.gov.br/ccivil_03/leis/l8981.htm#art65) prevê incidência na fonte para rendimentos de aplicações financeiras de renda fixa. Esse dispositivo isolado não certifica alíquota vigente, isenção, modalidade, prazo, titularidade ou enquadramento de uma aplicação específica. A [Receita Federal, Perguntas e Respostas IRPF 2026](https://www.gov.br/receitafederal/pt-br/centrais-de-conteudo/publicacoes/perguntas-e-respostas/dirpf/p-r-irpf-2026-v1-00-2026-04-23.pdf) trata separadamente regimes como não residentes na questão 733. Esta rodada cobre o ano-calendário de 2025 e exercício de 2026, residência BR. Nenhuma regra nova de cálculo, alíquota, dispensa ou pagamento foi habilitada.

A quantidade de controle do livro não comprova o saldo monetário informado pela instituição. Omitir unidades internas do CDB é uma decisão de apresentação do contrato 08/15. Não houve validação do preenchimento oficial da declaração. O resumo mensal documental da 15 continua disponível para comparação, com indicação explícita na API, cópia e CSV de renda fixa e Tesouro de que a conferência não apura imposto mensal.

## Resultados

- 08, SeparateContractsNoUnitsOrPayment. O roteiro anual distingue baixas integrais e parciais e deixa vazias as colunas de quantidade e valor fiscal. Os dois CDBs do mesmo emissor ficam separados. O inventário mensal de vendas não recebe linhas de renda fixa. Não reproduzi um DARF calculado ou quantidade fiscal de CDB na saída testada.
- 15, SameIssuerCdbFullAndPartialRedemptionsRemainDocumentary. Dois contratos do mesmo emissor e intermediário, com R$ 100,00 de abertura cada. O primeiro baixa R$ 100,00 e o segundo R$ 40,00. Saldos documentais esperados e obtidos de R$ 0,00 e R$ 60,00. Rendimentos e IRRF sintéticos de R$ 10,00 e R$ 2,00 no primeiro e R$ 4,00 e R$ 0,80 no segundo. Valores fornecidos pela massa, sem inferir alíquota. Sem unidades na memória ou CSV e sem AmountBrl fiscal em nenhuma linha.
- Havia um caminho em que moeda diferente de BRL ignorava a conferência do valor bruto de operação doméstica. A API passa a exigir BRL para conciliar renda fixa doméstica e Tesouro. Ao trocar apenas o segundo lançamento para USD, o segundo saldo ficou pendente e o primeiro permaneceu conciliado. Para produtos sem unidades de custódia, a soma de unidades na reconciliação foi eliminada.
- MonthlyControlsNeverOffsetOtherModes e TwoBrokersDayTradeTransferAndClosure cobrem controles mensais duplicados, documentos insuficientes, negociação comum, day trade e transferência entre instituições. Não certificam compensação efetiva de prejuízos. PriorDocumentSurvivesNextYearsSale confirma que venda em 2026 preserva o fechamento de 2025.

Na raiz da API, dotnet test tests/CompreiNoTopo.Tests -c Release --no-restore -m:1 --filter 'TaxReportTests|TaxReconciliationTests' passou em 25 de 25 casos, sem ignorados, duração reportada de 747 ms.

## Pendências para o aceite

Solicitar informes independentes anonimizados por exercício, confirmar com revisor fiscal a vigência das normas e regimes e confrontar memória, cópia, máscara e arquivo exportado nas interfaces. Reproduzir a tela original de DARF e Bens e Direitos com versão, origem, produto, conta e competência identificados em ambiente isolado. Sem alterações de frontend. O CSV é auxiliar. Manter o bloqueio de atribuição de valor pagável e a separação entre estimativas gerenciais e apuração fiscal.
