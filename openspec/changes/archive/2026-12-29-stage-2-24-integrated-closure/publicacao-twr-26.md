# Publicação do TWR gerencial

24/12/2026. [PR 26](https://github.com/brunoborghi/comprei-no-topo-api/pull/26) integrado na main pelo commit [33603ed](https://github.com/brunoborghi/comprei-no-topo-api/commit/33603edec71ac58c5159fb1578240a77e48cb6fa) após [CI aprovado](https://github.com/brunoborghi/comprei-no-topo-api/actions/runs/51580054222). [Workflow de publicação](https://github.com/brunoborghi/comprei-no-topo-api/actions/runs/51580573122). Revisão de reversão 00034-jvx, região us-west2.

## Preparação dos dados

Antes da reconciliação, revisão 7 da projeção. Conferidas 1.682 chaves do Investidor 10, titular único, tipos, datas, ativos, quantidades, taxas de curva, moedas, fatores e valores dentro da tolerância de centavos. A leitura local precisou preservar caracteres Unicode das oito bonificações. Nenhum documento foi regravado nessa etapa.

Manifesto gerado sobre os campos econômicos persistidos e validado pelo carregador da API. Referência com cinco saldos de RDB em 20/12 e 1.259 pagamentos. Replay local da base persistida com 82 competências encadeadas em TWR e Dietz. Preços e referência enviados para buckets separados com acesso uniforme e prevenção de acesso público. SHA-256 conferido após leitura remota em ambos os casos. Mantidas permissões padrão do projeto, sem alteração de IAM. O manifesto e seu conteúdo permanecem fora do Git.

## Estado da publicação

O workflow concluiu build, testes e saúde na revisão 00035-c2k. Configuração ativada na 00036-tnp, 100% do tráfego, duas montagens somente leitura, sete hashes configurados e os dois novos valores iguais aos artefatos verificados. Mantidos recover e escala a zero. Saúde HTTP 200 e carteira sem sessão HTTP 401. Nenhuma transferência ativa observada na pré-verificação.

## Aceite da reconciliação em produção

Em 24/12/2026 o fluxo autenticado executou um POST /api/v1/portfolio/reconcile com HTTP 200. O GET anterior e os dois posteriores retornaram 200. A consulta pela revisão selecionada reproduziu o relatório corrente. Histórico idêntico antes e depois, com 1.682 movimentações, incluindo 1.091 de RDB. A projeção passou de 7 para 8. Leitura independente do documento Brotli no Firestore confirmou a mesma revisão no resumo e no relatório separado.

- TWR diário principal, escopo portfolio_including_rdb, fonte investidor10 e comparação modified_dietz_monthly. A série legada sem RDB conserva 82 competências. O retorno canônico integral continua nulo.
- De março de 2020 a dezembro de 2026, 82 meses consecutivos estimados sem bloqueadores. Os 82 retornos e 82 acumulados de cada método foram conferidos por produto geométrico, com tolerância de 0,000001 p.p. As 81 taxas encerradas de cada método coincidiram com o replay dos dados persistidos preparado para a publicação.
- A simulação exploratória [anterior](twr-principal-24.md) usava a importação original. A maior diferença mensal do TWR frente àquela simulação nos meses fechados foi 0,110154 p.p. em dezembro de 2025. Na comparação com a tabela arredondada do Investidor 10, erro médio absoluto de 0,2428 p.p. nos 81 meses fechados e 0,2594 p.p. com dezembro parcial. 77 de 82 dentro de 1 p.p.
- Referência de pagamentos sinalizada nos 82 meses e cinco saldos de RDB aplicados em dezembro. Permanecem quatro excessos de resgate sobre o saldo modelado em out/22, nov/23, ago/24 e mai/26. Conferir com Nubank quando disponível.
- Somente dezembro de 2026 é provisório. Dez ocorrências de missing_cdi em instrumento-dia nesse mês. O corte da referência privada é 20/12 e o da API é 24/12. Revalidar o mês após atualização de preços e CDI. O aceite cobre o cálculo gerencial e sua persistência, sem certificação fiscal ou paridade integral com a plataforma externa.

Os percentuais individuais foram entregues em CSV privado fora do repositório.
