# Change 08 · Evidências e limites do aceite

Base local com alterações das changes anteriores preservadas. API 5407c46, Flutter f13e7c0 e React 99404cd. Sem deploy, consulta a dados fiscais reais ou alteração do Firestore.

## Decisão e reprodução

Antes da mudança, o Flutter calculava localmente em TaxCalculatorService, MonthlySalesBand e tax_csv. O React mantinha computeBrazilianTaxReport, entradas manuais de perdas e classificação própria. A fase 3 já limitava a exposição da renda fixa no Flutter. Nenhuma estratégia local garantia uma versão comum por exercício. O levantamento anterior foi por inspeção de código e testes existentes. Não houve captura visual prévia dos dois contratos.

A 08 substitui as duas calculadoras por uma única resposta privada. [Matriz](matriz-fiscal.md), [entradas sem dados pessoais](informes.csv) e [saída esperada](esperado.csv). Os exemplos são roteiros sintéticos de movimentação e não contêm comprovantes bancários. A apuração definitiva está reservada à 15.

| Dependência | Tratamento |
|---|---|
| 01 | Nova operação, política, DTOs, captura de runtime, clientes, inventário e referências revistos juntos. |
| 02 | ReadCompleteAsync, RequireComplete e RequireCurrent. Conferência dos titulares de ativos, lançamentos e produtos. Projeção divergente, rejeição ou cobertura parcial abortam a consulta. |
| 03 | Identidade do token, resposta privada no-store. Sem dados em IA, armazenamento local ou log adicionado. Máscara impede leitura de linhas, cópia e exportação no cliente. |
| 04 | Leitura sem gravação. Não cria recibo de alteração nem reexecuta lançamento. Flutter descarta respostas antigas e React cancela requisições ao desmontar. |
| 05 | CSV exclusivo de conferência. Não é backup, arquivo de importação da Receita ou comprovante. Nenhuma alteração de restauração. |
| 06 | Não aceitar arquivo ou lista de transações do cliente no relatório. A integridade técnica de um lote não atesta completude fiscal. |
| 07 | Não presumir cobertura de proventos por sucesso do cache. Usar somente o extrato do titular e exigir conferência da fonte pagadora. |

## Contrato

GET /api/v1/portfolio/tax-report?year=2025 sob AllowlistedInvestor. O servidor escolhe por padrão o último ano encerrado em São Paulo. O ano corrente é parcial. O corte exclui lançamentos futuros. Não reutilizar posição de hoje como saldo histórico. Exercícios sem matriz explícita continuam bloqueados. Erros de parâmetro, autenticação, autorização e conflito são 400, 401, 403 e 409. A resposta não aceita UID, perdas ou base calculada pelo frontend.

Exemplo reduzido da forma serializada, omitindo demais seções e CSV para leitura.

~~~json
{"year":2025,"exercise":2026,"version":"IRPF-08.v1","revision":1,"sections":[{"title":"Renda variável","rows":[]},{"title":"Bens e Direitos","rows":[{"title":"Renda Fixa · CDB · CDB · Banco X · B","status":"incomplete","detail":"Saída parcial registrada. Confira contrato, emissor, CNPJ da instituição, saldos e retenções no informe. Sem saldo declaratório.","amountBrl":null}]}]}
~~~

A descrição alimenta a tela e o arquivo, e a cópia adiciona o título. Separador ponto e vírgula, UTF-8, escape de aspas, quebras de linha e prefixos de fórmula. Campos de quantidade e valor fiscal vazios. Não há formatação de quantidade ou preço médio pelo cliente. A opção de copiar é uma referência para revisão.

## Resultados observados

* TaxReportTests.SeparateContractsNoUnitsOrPayment — sete referências anuais, duas saídas para conferência de renda, zero linhas mensais. Compra A de 10 com saída de 10 e compra B de 10 com saída de 4 no mesmo banco. O primeiro zera unidades registradas e o segundo mantém posição. Entrada original intacta. Sem inferência de vencimento pela venda.
* AmbiguousContractCannotConfirmZero — sem vínculo comprovado a posição fica em revisão. NoPresumedExemptionOrZero cobre ações, FIIs, ETFs e BDRs, lançamento futuro e exercício sem regra. EscapeCsvAndKeepUnknownOutsideMonthly cobre classe não reconhecida e texto de planilha. RejectForeignIncompleteStaleAndMalformed testa titular, revisão, cobertura e data. ReportRequiresAuthentication confirmou 401.
* dotnet build CompreiNoTopo.sln -c Release --no-restore e dotnet test CompreiNoTopo.sln -c Release --no-build passaram com 129/129. A primeira captura acusou a rota nova e a política esperada. Após revisão e promoção, zero divergências. NU1510 e NU1903 em Microsoft.OpenApi 2.0.0 continuam registrados.
* flutter analyze --no-pub passou. flutter test --no-pub --dart-define=PHASE2_LIMITS=true passou 1465/1465. Os testes que exigiam cálculo local foram substituídos por contrato remoto e guardas no servidor. A contagem difere da 07. A primeira rodada revelou teste de faixa obsoleta e estouro de 2,9 px em 360. Corrigidos também os marcadores antigos do Widgetbook. Widgets com resposta simulada em 360 e 390 × 844, 1200 e 1440 × 900 nos dois temas. Verificados retorno, máscara, troca de seção, erro e descarte de resposta antiga. Sem comprovação de download nativo ou clipboard real.
* Web npm run lint passou e node --test tools/portfolio-coverage.test.mjs tools/private-insights.test.cjs passou 6/6. São regressões gerais, sem renderização autenticada de React. A tela usa a origem .NET fixa do projeto. Validar CORS, autenticação e correspondência da carteira sincronizada antes de publicar. Uma carteira só local do protótipo não é remetida à API.
* node tool/contracts/check.cjs, --workspace build/stage01-public.json e 5/5 testes do verificador passaram. 72 rotas .NET locais, 41 operações na captura pública anterior e 24 rotas Node. Não há nova rota Node ou alias anterior. Sem mudança do contrato Firestore pois a leitura é a existente. OpenSpec strict 01 e 08 passaram. git diff --check sem erros.

## Custo e implantação

Uma leitura lógica completa por carregamento, troca de ano, mudança da carteira ou nova tentativa. Sem gravações, provedor externo ou chamada por contrato. Uma leitura lógica pode consumir múltiplas páginas do Firestore. A resposta inclui as três seções e textos duplicados para CSV e cópia. Medir bytes, latência, custo por documento e volume de carteiras grandes na 12. Sem contratação nova.

Publicar API antes dos clientes, conferir sessão, revisão, privacidade e disponibilidade na origem real. Na indisponibilidade, manter falha explícita. O ensaio automatizado de erro limpa o último resultado. Preservar esta versão bloqueada como retorno seguro para a 15. Não republicar os binários antigos que inferiam isenção. Sem ensaio de rollback em servidor implantado.

## Pendências

1. Validar por responsável fiscal as regras, fontes por dispositivo e vigências. A versão 08 não libera nenhuma conclusão de imposto. Para a 15 faltam identificação de contrato, emissor, intermediário, CNPJ, regime, data e causa de saída, saldo anterior e final, amortização, cupom, modalidade, execuções, notas, custos, IRRF, prejuízos, pagamentos, câmbio e comprovantes.
2. Repetir com aplicação autenticada, protótipo sincronizado e informes independentes. Comparar arquivo salvo, detalhe e clipboard reais, exercício, titular e revisão nos dois temas. Não usar o relatório como documento para transmissão.
3. Registrar custo observado e reversão em homologação isolada. Não houve execução de CI, publicação ou alteração de carteira.
