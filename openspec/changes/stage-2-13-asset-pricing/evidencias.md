# Change 13 · Avaliação por contrato e classe

Implementação local com aceite integrado pendente nos itens 2.3 e 3.4. Bases de trabalho API 5407c46, Flutter f13e7c0 e Web 99404cd, com alterações prévias preservadas. Dados sintéticos. Sem deploy, escrita na carteira real ou despesa contratada.

## Reprodução e memória de cálculo

[Oráculo em CSV](oraculo.csv) criado antes da execução. [Exemplos serializados pelo .NET](avaliacoes.json) mostram a mesma posição com e sem vencimento atingido. O primeiro ensaio após remover os substitutos apresentou oito divergências. Os testes que esperavam aportes como saldo passaram a exigir ausência explícita. Casos de rentabilidade que dependiam de taxas implícitas agora fornecem séries. O caso de GOOG compara dois valores em BRL e deixou de exigir a variação em USD para essa métrica.

| Caso sintético | Resultado e interpretação |
| --- | --- |
| CDB/RDB de 1.000 em 29/04/2025 | CDI sintético de 0,1% em 30/04 e 02/05, sem acumular 01/05. Resultado de 1.002,00. Ausência de série gera missing_rate. |
| Previdência | 1.000 no início e 500 depois do primeiro dia. Resultado de 1.502,50. Saldo informado de zero continua manual. Sem curva nem observação, missing_curve. |
| Resgate | Principal de 1.000, taxa prefixada zero e retirada de 200. Restam 800. |
| PU de resgate | Ausência de venda mesmo com PU base 1.400 e compra 1.500 não cria preço. Sem PU a posição não apresenta retorno. Vencimento informado atingido gera matured. |
| Ação americana | 10 × USD 10, aquisição a 5 e preço observado USD 12 com câmbio 6. Custo 500, saldo 720 e variação monetária 220. Sem base para o custo legado, o retorno fica ausente. |
| BDR | Compra de 200 mais 2 de taxa e observação de 220 em BRL. Ganho de 18. Preço zero sem observação não é custo. |
| Dois contratos do Banco | CDB-A e CDB-B, taxas de 10 e 12. Prévia do saldo zero não muda o saldo 500. Aplicação afeta A, B permanece igual. Restauração da versão 0 recupera 500 com duas revisões e dois lançamentos intactos. Versão desatualizada e valor negativo rejeitados. |

Tolerância de centavos nas comparações monetárias dos testes. A base de 252 dias úteis segue a [referência da B3](https://b3.com.br/pt_br/produtos-e-servicos/negociacao/juros/programa-de-treinamento-di/02-taxas-de-juros.htm). O calendário programado cobre fins de semana, feriados nacionais fixos e datas móveis selecionadas. Não certifica exceções de cada contrato ou suspensão extraordinária. IPCA e CDI usam séries do provedor existente. Não houve conferência externa da série por emissor. A captura de Tesouro exige preço de resgate e identifica o cache novo com redemption.v1.

## Contrato e consumidores

- 01 e 02. PUT /api/v1/portfolio/assets/{ticker}/valuation preserva a autorização AllowlistedInvestor e o corpo anterior. Parâmetros opcionais no OpenAPI. Leitura completa por titular e commit com controle de concorrência. Nenhuma nova rota ou coleção.
- 03 a 06. Nenhuma importação, exclusão ou restauração global. O histórico está no documento do ativo, sujeito ao ciclo de vida da posição. Não serve de arquivo permanente após encerramento. A gravação usa o commit existente das projeções, sem editar o livro de transações.
- 07 a 10. Identidade por ticker e produto. Dois IDs de produto no mesmo código bloqueiam avaliação e ajuste. Aquisição em BRL informada tem prioridade. Para o legado com valor aparentemente em USD utiliza-se câmbio mensal da aquisição. A identificação por proximidade de até 5% é heurística e exige conferência antes do uso fiscal. Preço de venda do Tesouro separado do preço de compra. O vencimento de contrato pode ser enviado por parâmetro na API. Não há migração automática dos contratos antigos.
- 11 e 12. Preservados resumo de renda, direitos e consulta do extrato. A avaliação não percorre as páginas do ledger. Não resolve o custo de releitura identificado na 12.
- pricing.v1 traz método, data da avaliação, valueBrl, costBrl, motivo, versão, vencimento e histórico. costBrl é custo da posição para análise. Não equivale a custo fiscal homologado. asOf pode representar data de cálculo, última atualização ou unknown, não garante data de publicação do PU. Campos numéricos legados obrigatórios ainda podem conter zero quando a avaliação está ausente. Leitores novos devem consultar o objeto pricing. Sem cobertura, a API suprime índices agregados opcionais e restringe o lucro comparável. Rever consumidores de agregados derivados na 14.
- O displayProfile continua definindo preço unitário, quantidade, gráfico e demais capacidades. O perfil fixed_income não exibe preço unitário. O Raio-X identifica a origem e suprime a faixa de retorno incompleta. Visão Geral avisa sobre cobertura parcial. Outros Ativos remove referências fixas de CDI/IPCA e mostra o parâmetro contratado e o método da posição correspondente. Cotações locais não sobrescrevem a projeção versionada. Atualização desses ativos depende de nova leitura da API.
- Flutter aceita pricing e pricingJson. O cadastro novo usa ID por código na conta e transação de criação. Códigos legados são conferidos na lista carregada. A edição versionada é da avaliação da posição, não do cadastro mestre. A Web legada não chama o PUT no inventário. Sem mudança em Node, sem regenerar sua superfície. Contratos de OpenAPI, Firestore, campos e referência da 01 revisados. Captura pública anterior preservada.

## Reversão e custo

Para simular, usar preview=true, expected igual à versão lida e maturity opcional AAAA-MM-DD. Repetir sem preview para persistir. Para voltar aos parâmetros da versão 0 com a posição em 1 usar restore=0&expected=1 e corpo vazio JSON. Conferir primeiro com preview=true. A restauração recalcula curvas no contexto atual. O valor observado anterior fica no histórico. Não congela uma cotação antiga como se fosse atual. Limite de 200 ajustes com rejeição sem descarte. Prévia e reversão disponíveis na API. O formulário Flutter permanece no fluxo de ajuste habitual.

Sem infraestrutura nova. O histórico serializado cresce por ajuste. A prévia ainda lê a carteira e consulta o contexto de mercado. O commit comum pode regravar documentos de projeção de outros ativos mesmo sem mudança de valores. Custos reais, bytes, duração e contenção em Firestore não medidos.

## Verificações e pendências

- dotnet build Release sem restore, 0 erros e 3 avisos preexistentes NU1510 e NU1903. dotnet test sem rebuild, 154 aprovados. PricingTests cobre memória de cálculo, versões, vencimento, cache de preços, conflito de código e reversão.
- flutter analyze --no-pub sem apontamentos. flutter test --no-pub --dart-define=PHASE2_LIMITS=true com 1.482 aprovações. Rodada dirigida de cache e cotações com 5 aprovações.
- check.cjs em modo workspace com captura anterior e no modo padrão, 73 rotas .NET, 41 operações publicadas e 24 rotas Node. Cinco testes de contrato aprovados. Validação strict de 01 e 13 e diff --check nos três repositórios.
- Homologar com aplicação autenticada em 360, 390, 1200 e 1440 nos dois temas. Confrontar antes e depois do reconcile, trocar de conta, testar máscara, teclado, erro, produto duplicado e recuperação. Não executar reconciliação persistente na conta pessoal para esta etapa. Conferir calendário excepcional, IPCA, vencimentos reais, observação de câmbio e custo operacional antes de publicar. Manter a validação tributária na 15.
