# Decisões

## Do titular (questionário de 01/01/2027)

| # | Pergunta | Decisão |
|---|---|---|
| D1 | O que o painel responde | As quatro frentes: uso por área, ativação e retenção, adoção de recursos, qualidade percebida |
| D2 | Propriedade GA4 | Não existe. Criar pelo projeto Firebase `manifest-camera-vlhpf`, com fluxos Web, Android e iOS |
| D3 | Dado do ativo que pode sair | Ticker em tudo, inclusive nas telas da carteira e nos lançamentos. Dinheiro, quantidade, e-mail e nome nunca |
| D4 | Controle da pessoa | Ligada por padrão, aviso único na primeira entrada, chave "Ajudar a melhorar o app" |
| D5 | Identidade entre aparelhos | UID do Firebase como `user_id` |
| D6 | Cobrança da obrigação | Catálogo em `openspec/contracts` e CI que bloqueia o PR |
| D7 | Onde fica o painel | GA4 (coleção de relatórios e Explorações) mais exportação para o BigQuery |
| D8 | Desenvolvimento e testes | Só produção envia, por `--dart-define=ANALYTICS=on`. Uma propriedade só |
| D9 | Alcance da chave | Pela conta, com campo novo no perfil (`users/{uid}`) |
| D10 | BigQuery | Mudada em 01/01/2027. O projeto Firebase está no plano Blaze, onde o sandbox não existe. Fica a exportação diária no próprio projeto, sem expiração das tabelas, dentro da cota gratuita do BigQuery (10 GB guardados e 1 TB de consulta por mês) |
| D11 | Widget do Android | Medir no Kotlin: adicionado, removido, troca de cartão e abertura do app |
| D12 | Vigência da regra | O texto (AGENTS.md, regra 10, modelo de PR, project.md) vale desde esta proposta. O bloqueio no CI entra na onda 1 |

Consequência de D3 com D5, dita ao titular na pergunta: o GA passa a guardar quais ativos cada identificador de conta registra e consulta. Por isso D4 e o texto do aviso dizem isso com todas as letras, e o plano inclui como apagar os dados de uma conta (design.md, seção 8).

## Técnicas, revistas pelo titular (segundo questionário de 01/01/2027)

Propostas no plano e levadas ao titular uma a uma. Ele manteve oito e mudou três: T8, T9 e T10.

| # | Decisão | Motivo |
|---|---|---|
| T1 | Nomes de evento e de parâmetro em inglês, `snake_case`. Valores são os identificadores que o app já usa (`visao-geral`, `achados`, `acoesBr`) | Os eventos recomendados e automáticos do GA são em inglês (`login`, `screen_view`); misturar idiomas no mesmo relatório atrapalha |
| T2 | Sucesso e falha são eventos separados: `<objeto>_<particípio>` e `<objeto>_failed` | Evento-chave do GA4 é por nome. Com um evento só e um parâmetro `result`, o sucesso não poderia ser marcado |
| T3 | Eventos de resultado saem de um `BlocObserver` com tradutores por área, não de chamadas dentro dos Blocs | Os Blocs não mudam, as ondas paralelas não se pisam e cada tradutor é uma função pura, testável |
| T4 | `surface` obrigatório nas camadas e `track` obrigatório em `CntSegmentedTabs` | Quem criar camada ou aba nova não compila sem decidir a medição |
| T5 | Contagens vão em faixas (`0`, `1`, `2-5`, `6-20`, `21-100`, `101+`), nunca o número | Número de linhas importadas ou de posições aproxima tamanho de carteira |
| T6 | Texto digitado nunca é enviado. A busca envia o grupo do resultado escolhido, o ticker escolhido e o tamanho do texto | Campo livre pode conter qualquer coisa. O evento recomendado `search`, que exige o termo, não é usado |
| T7 | Falha vai como o tipo (`failure`), nunca a mensagem | Mensagens de erro carregam ticker, valor e às vezes resposta do servidor |
| T8 | **Mudada.** Um evento por controle local: `wealth_period_change`, `tax_year_change` e os outros 25, todos com o parâmetro `value` | O titular quer o nome legível direto no relatório. O plano propunha um evento genérico `option_change`. Custo aceito: 27 eventos a mais no catálogo e um novo a cada controle criado. As dimensões não crescem, porque todos usam `value` |
| T9 | **Mudada.** A API envia eventos ao GA pelo Measurement Protocol, neste plano, na mudança de mesmo nome em `comprei-no-topo-api` | O titular quer ver no GA o que acontece sem o app aberto (aviso enviado, rotinas, conteúdo de IA gerado). O plano propunha deixar fora. Custo aceito: um segredo novo no Cloud Run, código .NET e dependência de deploy da API para a parte de servidor do painel |
| T10 | **Mudada.** Crashlytics neste plano, em Android e iOS, na onda de Qualidade | O titular quer o rastro completo do erro. O plano propunha só a contagem. Na Web o Crashlytics não existe: lá fica `app_exception`. O relatório leva o tipo do erro e o rastro, nunca a mensagem (design.md, seção 7.1) |
| T11 | Telas do Admin medem só `screen_view` e `admin_action` | Quem usa é o próprio titular |
