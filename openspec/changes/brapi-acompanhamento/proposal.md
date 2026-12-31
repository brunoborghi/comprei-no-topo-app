# Proposta: Acompanhamento pela BRAPI (app)

## Por quê

A API passa a servir, pela BRAPI Pro, notícias com tipo e relevância, agenda de resultados com estado da data, administradores e acionistas, opções e a curva de juros, e passa a avaliar os alertas no servidor. O estudo está na mudança `brapi-fonte-principal` de `comprei-no-topo-api`, em `estudo.md`; as rotas e formas, em `brapi-acompanhamento/design.md` do mesmo repositório.

Estado de hoje no app:

- A notícia é uma manchete com veículo e hora. Não há filtro por relevância nem ligação clara com o ativo.
- O calendário não diz se a data de um resultado é confirmada.
- O alerta só é avaliado com o app aberto, com os preços da carteira e da faixa de referência. Alerta em ativo fora delas nunca tem preço. Não há push.
- A curva de juros da aba Economia aparece como "indisponível".
- O Raio-X não tem administradores, acionistas nem opções.

## O que muda

- **Notícias.** Tipo de evento, relevância, resumo e fontes; filtro "Relevantes"; notícias do ativo no Raio-X.
- **Agenda.** Data confirmada ou estimada, estado do resultado, subscrições; próximo resultado no cabeçalho do Raio-X.
- **Controle.** Seção nova no Raio-X de ações: administradores e acionistas.
- **Alertas.** Avaliados no servidor; três regras novas; push em Web e Android; caixa de avisos com sino no cabeçalho, em todas as plataformas.
- **Opções.** Volatilidade implícita no Raio-X e a grade de opções em painel lateral.
- **Curva de juros.** A aba Economia passa a ter a curva, com a data de referência.

## O que não muda

- O alerta continua sendo criado em Explorar e guardado em `users/{uid}/priceAlerts`.
- Sem confete, sem modal de comemoração. O aviso lembra e fala pouco.
- Nenhuma recomendação de compra ou venda. Opções são leitura.
- Push e aviso só trazem dado público de mercado, então não dependem dos valores ocultos.

## Dependências

- Cada onda do app depende da onda de mesmo número da API publicada.
- Onda 0 do app depois da Onda 0 da API e da Onda 0 de `brapi-fundamentos` do app.
- Do titular, antes da Onda 3: a chave de Web Push criada no console. Feito em 31/12/2026.
- O push no iOS fica fora por decisão do titular em 31/12/2026: não há chave APNs. Quando houver, é uma mudança nova.

## Riscos

- **Texto gerado por IA.** Título e resumo das notícias da BRAPI são escritos por IA. O item diz isso e leva às fontes.
- **Permissão de notificação negada.** A caixa de avisos funciona sem push; o app não pede de novo sozinho.
- **Push na Web.** Depende de service worker e do navegador. No navegador do iPhone só funciona com a página instalada na tela de início; fora disso, vale a caixa de avisos.
- **Atraso.** O preço do alerta tem 15 minutos de atraso. O aviso mostra a hora do preço.
