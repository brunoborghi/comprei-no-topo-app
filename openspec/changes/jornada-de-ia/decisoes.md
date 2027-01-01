# Decisões

## Respondidas pelo titular em 01/01/2027

| # | Pergunta | Resposta |
|---|---|---|
| T1 | Como os achados nascem | O cálculo acha, a IA narra. A IA não procura padrão nem produz número. |
| T2 | Onde a jornada mora | Página própria, mais um achado em cada tela a que ele pertence. |
| T3 | Guarda do texto da IA | Por titular, na conta, sem valores em reais. A proibição de cache passa a valer só para cache compartilhado de resposta personalizada. |
| T4 | Dados enviados ao Gemini | Códigos de ativos, percentuais, datas e contagens. Sem reais e sem quantidades. |
| T5 | Ideias que entram | As oito: Achados, Carta da semana, Antes de comprar, Tese por ativo, Perguntas, Espelho, E se, Balanço em linguagem simples. |
| T6 | Aviso de novidade | Só dentro do app. Nenhuma notificação do sistema. |
| T7 | Escala | Até 10 pessoas na lista de acesso. |
| T8 | Nome da página | Bússola, rota `/bussola`. |
| T9 | Antes de comprar | Painel que acompanha o preenchimento, sem etapa a mais. |
| T10 | Conferência da tese | Uma vez a cada dado trimestral novo, ao abrir o Raio-X, mais o botão "Conferir de novo". |
| T11 | Aprovação visual contra o Cume | Duas paradas: no fim da onda 1, com as telas no Widgetbook e dados de exemplo, e na última onda, com o app real. |
| T12 | Entrega | Vira plano de implementação, como mudança OpenSpec nos dois repositórios. |

## Tomadas no plano e revistas pelo titular em 01/01/2027

O titular respondeu as dezesseis em questionário. Onze ficaram como propostas; cinco mudaram (P4, P12, P13, P15, P16).

| # | Decisão | Motivo ou consequência | Onda |
|---|---|---|---|
| P1 | Os detectores de achados rodam no app, em Dart puro, como o `JourneyEngine`. | A carteira já está carregada; não há requisição nova, e o resultado é imediato e testável. A API recebe um resumo e o saneia, como já faz com `JourneyDigest`. | 3 |
| P2 | O texto da IA fica no banco da API, e o app lê por rota. O banco nomeado e `firestore-contract.json` não mudam. | O cliente não escreve o que a IA produziu, e as regras do banco nomeado ficam como estão. | API 1 |
| P3 | Nada é agendado. A carta, a conferência da tese e o balanço são gerados na primeira abertura depois que o dado muda. | O executor de rotinas não recebe a chave do Gemini e não há lista geral de titulares. | API 2 |
| P4 | **Mudou.** "Novo" é o achado que a conta ainda não viu, em qualquer aparelho. | A API guarda os identificadores vistos e ganha duas rotas. O app lê uma vez por sessão e marca num pedido ao exibir a aba Achados. | API 1, 2, 3 |
| P5 | Teto de partida: 12 chamadas ao modelo por titular por dia e 100 no total por dia, na configuração da plataforma. | A tarefa 1.7 da API confere a cota gratuita publicada do modelo em uso e ajusta. | API 1 |
| P6 | Zerar a carteira apaga as cartas, as explicações e os achados vistos, e mantém as teses. | Carta, explicação e visto derivam da carteira apagada. A tese é texto da pessoa; tese de ativo fora da carteira fica guardada e oculta. | API 1 |
| P7 | O balanço em linguagem simples é compartilhado entre as contas. | Só usa dado público do emissor. A ligação com a carteira ("pesa 8%") é frase calculada no app. | API 2, 9 |
| P8 | Tese e balanço só são conferidos para Ações BR e FIIs; o balanço, só para Ações BR. | São as classes com demonstrativo ou informe público na API. Nas outras, a tese fica com "Sem dado para conferir", sem chamada. | API 2, 9 |
| P9 | Seis perguntas prontas, lista fechada no código. Sem campo de texto livre. | Pergunta livre gasta cota sem limite e abre espaço para texto fora dos dados. | 5 |
| P10 | A Bússola entra no grupo Carteira, logo depois de Visão geral, e é o primeiro item do "Mais" no celular. A barra inferior não muda. | É a segunda leitura da carteira. | 1 |
| P11 | Cinco abas: Achados, Carta, Perguntas, Espelho, E se. A tese mora no Raio-X e aparece em Achados quando muda de situação. | Seis abas não cabem em 390 px sem rolagem. | 1 |
| P12 | **Mudou.** Os textos calculados (achados, Espelho, E se) têm as duas vozes, seca e descontraída, já nesta entrega. | Dobra o texto a escrever e a revisar nas ondas 3, 6 e 7. A carta recebe o tom escolhido. | 3, 6, 7 |
| P13 | **Mudou.** Não há chave para esconder a página: ela aparece desde a primeira onda. | Aba ainda não ligada mostra "Esta aba ainda não está disponível". A aprovação visual da onda 1 vem antes do merge. Tirar a página do ar é reverter a onda 1. | 1 |
| P14 | Resposta da IA reprovada na conferência é descartada, sem segunda tentativa automática. | Repetir gasta cota e quase sempre reprova de novo. A pessoa pode pedir outra vez. | API 2 |
| P15 | **Mudou.** O "E se" tem dois cenários: CDI e Ibovespa. | "Sem o maior ativo" não pode ser calculado sem estimar, e o de inflação não entra. | 7 |
| P16 | **Mudou.** Há achado de vacância de FII em alta, lido ao abrir a aba Achados. | Uma requisição por fundo da carteira, três por vez, uma vez por sessão. Sem custo de IA. Os limiares de 2 e 5 p.p. são valores de partida do plano. | 3 |

## Diferenças na execução

O que as ondas 1 a 10 fizeram de modo diferente do plano. [design.md](design.md) já está atualizado.

| Tema | Como ficou | Motivo | Onda |
|---|---|---|---|
| Abas da página | `CntUnderlineTabs`, e não `CntSegmentedTabs` | É o componente de abas de página em `padroes.md`, seção 1.3 | 1 |
| Escopo dos achados | `AppFindingsScope` em `lib/app/app.dart`, com um `FindingsCubit` só | A navegação, a página e as outras telas precisam do mesmo estado | 1, 3 |
| Achado de setor | Só aparece depois de abrir Risco e metas na sessão | A exposição por setor é uma leitura daquela tela, e os achados não fazem requisição | 3 |
| Painel de compra | `preview` recebe moeda e preço na moeda do ativo, além do preço em reais | Sem isso, a máxima em dólar seria comparada com um preço em reais | 8 |
| Tese nos ativos sem Fundamentos | Fica acima das abas do Raio-X. **Decidido pelo titular em 01/01/2027** | Esses ativos não têm a aba em que o bloco entraria | 9 |
| Meta de classe | Só a meta gravada pela pessoa vira achado, entra na carta ou aparece no painel de compra | As sugeridas pelo app apareciam como "meta", enquanto Perguntas dizia que não havia meta | 10 |
| Nomes próprios na explicação | Só códigos de mercado vão à IA | T4 permite códigos, e o nome de um produto é texto da pessoa | 10 |
| Rascunho da tese | O texto não gravado fica em memória, por titular e ativo, até gravar, descartar ou sair da conta. Se a tese mudou em outro aparelho, o conflito aparece ao voltar. **Decidido pelo titular em 01/01/2027** | Trocar de aba no Raio-X descartava o texto | 10 |
| Carta e teses | A carta espera a primeira resposta da leitura das teses, com sucesso ou falha. **Decidido pelo titular em 01/01/2027** | Aberta por link, saía sem o achado de tese mudada | 10 |
| Painel de compra no computador | Continua depois dos campos. **Decidido pelo titular em 01/01/2027** | Mover para baixo de "Resumo" foi considerado e recusado | 10 |
| Janela do CDI | Os 12 últimos meses com o CDI publicado | O índice do último mês chega dias depois, e o achado sumia nesse intervalo | 10 |
