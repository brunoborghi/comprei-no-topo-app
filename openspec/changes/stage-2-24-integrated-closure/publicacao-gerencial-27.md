# Publicação gerencial de 24/12/2026

## API e manifesto

O [PR 27 da API](https://github.com/brunoborghi/comprei-no-topo-api/pull/27) foi integrado em 1dbfb66 após [CI aprovado](https://github.com/brunoborghi/comprei-no-topo-api/actions/runs/51589099500). O [deploy](https://github.com/brunoborghi/comprei-no-topo-api/actions/runs/51589642834) publicou 00037-pkm em us-west2. A revisão 00038-lrl ativou exclusivamente o novo hash do manifesto. Tráfego de 100%, sete hashes e duas montagens. Saúde regional HTTP 200 e carteira sem sessão HTTP 401. Para reversão da configuração, 00037-pkm mantém o manifesto anterior. A revisão anterior ao código é 00036-tnp.

O carregador da API confirmou o vínculo com o histórico privado da revisão 8, 1.259 pagamentos, cinco saldos e oito pernas projetadas em quatro pares. Upload sem sobrescrita no bucket privado com prevenção de acesso público. SHA-256 conferido na leitura de volta. A ativação não reescreve lançamentos. O recálculo requer uma sessão autorizada do titular.

## Flutter

[PR 27 do Flutter](https://github.com/brunoborghi/comprei-no-topo-app/pull/27) e [CI](https://github.com/brunoborghi/comprei-no-topo-app/actions/runs/51590022298). Na árvore isolada a migração parcial dos componentes de carregamento falhou em consumidores antigos. A revisão a2c9e65 inclui a migração dos consumidores, Widgetbook e testes. Análise limpa e 1.128 testes aprovados, com dois cenários condicionais da change 23 executados separadamente na árvore original.

O ensaio privado alimentou PortfolioApiDataSourceImpl com a reprodução offline do relatório de 82 competências, usando transporte simulado. Conferidos os valores mensais e acumulados do TWR e do Dietz com tolerância de 0,000001 p.p. O widget ManagementReturnsTable exibiu os 82 meses após seis expansões em 390 e 1.200 px. Nenhum dado privado foi incluído no repositório.

## Aceite integrado

Pendente a autorização regional para o POST de reconciliação, a releitura pela revisão e o ensaio do Flutter com a resposta dessa revisão. A ativação da configuração e o ensaio offline não comprovam a atualização da carteira.
