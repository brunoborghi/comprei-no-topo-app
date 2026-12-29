# Publicação gerencial de 24/12/2026

## API e manifesto

O [PR 27 da API](https://github.com/brunoborghi/comprei-no-topo-api/pull/27) foi integrado em 1dbfb66 após [CI aprovado](https://github.com/brunoborghi/comprei-no-topo-api/actions/runs/51589099500). O [deploy](https://github.com/brunoborghi/comprei-no-topo-api/actions/runs/51589642834) publicou 00037-pkm em us-west2. A revisão 00038-lrl ativou exclusivamente o novo hash do manifesto. Tráfego de 100%, sete hashes e duas montagens. Saúde regional HTTP 200 e carteira sem sessão HTTP 401. Para reversão da configuração, 00037-pkm mantém o manifesto anterior. A revisão anterior ao código é 00036-tnp.

O carregador da API confirmou o vínculo com o histórico privado da revisão 8, 1.259 pagamentos, cinco saldos e oito pernas projetadas em quatro pares. Upload sem sobrescrita no bucket privado com prevenção de acesso público. SHA-256 conferido na leitura de volta. A ativação não reescreve lançamentos. O recálculo requer uma sessão autorizada do titular.

## Flutter

[PR 27 do Flutter](https://github.com/brunoborghi/comprei-no-topo-app/pull/27) e [CI](https://github.com/brunoborghi/comprei-no-topo-app/actions/runs/51590022298). Na árvore isolada a migração parcial dos componentes de carregamento falhou em consumidores antigos. A revisão a2c9e65 inclui a migração dos consumidores, Widgetbook e testes. Análise limpa e 1.128 testes aprovados, com dois cenários condicionais da change 23 executados separadamente na árvore original.

O ensaio privado alimentou PortfolioApiDataSourceImpl com a reprodução offline do relatório de 82 competências, usando transporte simulado. Conferidos os valores mensais e acumulados do TWR e do Dietz com tolerância de 0,000001 p.p. O widget ManagementReturnsTable exibiu os 82 meses após seis expansões em 390 e 1.200 px. Nenhum dado privado foi incluído no repositório.

## Aceite integrado

Em 24/12/2026, o [CI final](https://github.com/brunoborghi/comprei-no-topo-app/actions/runs/51590820848) passou e o PR 27 do Flutter foi integrado em ca767cd. O [workflow do Flutter Web](https://github.com/brunoborghi/comprei-no-topo-app/actions/runs/51591509491) terminou com sucesso.

Após autorização regional, o GET inicial, o POST /api/v1/portfolio/reconcile, a releitura e o GET por returnsRevision retornaram HTTP 200. A cobertura passou da revisão 8 anteriormente homologada para a 9, lida em coverage.revision. O relatório da revisão selecionada coincidiu integralmente com o atual.

- Histórico idêntico antes e depois, comparado por conteúdo de cada operação independentemente da ordenação. 1.682 IDs únicos e 1.682 chaves externas distintas do Investidor 10, incluindo 1.091 operações de RDB. Cinco saldos de referência usados. As conversões continuam projetadas somente no cálculo gerencial.
- De março de 2020 a dezembro de 2026, 82 competências consecutivas estimadas sem bloqueadores, 81 fechadas e uma provisória. TWR diário principal e Modified Dietz de controle com RDB. Encadeamento geométrico conferido a cada mês para os dois métodos.
- O teste privado injetou a resposta autenticada de produção no transporte Dio de PortfolioApiDataSourceImpl. Conferiu revisão, IDs internos e externos, ativo, data, quantidade, preço unitário, total, taxas e estado das 1.682 operações. Verificou 328 valores mensais e acumulados dos dois métodos com tolerância de 0,000001 p.p. A tabela exibiu os 82 meses após seis expansões em cada largura, 390 e 1.200 px, sem exceções. Ensaio de widget com resposta real capturada, sem login em dispositivo físico.
- Em produção, última cotação usada em 22/12, CDI disponível até 23/12 e referência privada de pagamentos até 20/12. Em 24/12 houve uma data sem CDI com cinco produtos estimados. A comparação de pagamentos foi informada em 79 competências.

Permanece aberta a investigação da cobertura dos preços de 23/12 presentes na simulação local. Repetir a comparação com corte comum antes de atribuir a diferença a uma causa. O aceite de leitura não certifica paridade com o Investidor 10. A resposta e as taxas pessoais ficam fora do Git.
