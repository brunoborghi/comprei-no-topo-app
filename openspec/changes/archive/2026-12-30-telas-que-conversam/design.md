# Desenho

## 1. Fonte

[auditoria.md](auditoria.md) traz os achados, com arquivo de cada texto. Os caminhos de arquivo são da `main` em `3ae4e3c9`: confira no código atual antes de mudar. As decisões estão em [decisoes.md](decisoes.md).

## 2. As três peças novas do núcleo

Tudo em `lib/core`, sem importar funcionalidade.

### 2.1 `CntLeadLine` (`lib/core/widgets/cnt_lead_line.dart`)

A frase de abertura da página.

- Recebe um `CntReadout` (o tipo que `lib/core/utils/cnt_readouts.dart` já usa para a frase dos gráficos) e um rótulo opcional acima dela.
- Estilo `lead` de `context.cntText`, o mesmo da nota da Travessia (`journey_note_header.dart`). O rótulo usa `label`. Nenhum estilo novo (Q-03).
- `Semantics(header: true)`, uma linha de leitura só: rótulo e frase juntos.
- Largura máxima de leitura: a que a nota da Travessia já usa. Sem animação própria.
- Aparece sempre. Não lê `CntReadings`.
- Com `CntReadout` vazio, não ocupa espaço.
- A quebra não separa um valor da unidade nem uma data, e não deixa uma palavra sozinha na última linha (T-26).
- `CntLeadLine.waiting()` guarda a altura de uma linha enquanto a tela carrega (T-24).
- A página a coloca como **primeiro item de `CntPageScaffold.lead`**. `cnt_page_scaffold.dart` não é editado.

### 2.2 `CntPathList` (`lib/core/widgets/cnt_path_list.dart`)

A lista de caminhos: texto e seta, uma linha por caminho.

- Sai de `journey_note_header.dart`, que hoje desenha "Próximos passos" com esse mesmo desenho. A Travessia passa a usar `CntPathList`, sem mudar de aparência: as imagens de referência da Travessia não podem mudar.
- Recebe o título (`'Caminhos'` nas telas, `'Próximos passos'` na Travessia) e até três itens `(texto, destino)`.
- Lista vazia não ocupa espaço.
- Cada linha é um alvo com o respiro de `cume-movimento` (P-05 a P-07): use `CntDataRow` ou o que a Travessia já usa, sem alvo novo.

### 2.3 Destino sem acoplar funcionalidades

Uma funcionalidade não importa outra nem o roteador. O caminho carrega um destino do núcleo:

- `CntPathTarget`, em `lib/core/navigation/`, selado: `destination(AppDestination, {String? tab})` e `asset(String ticker)`.
- `CntPathOpener`, um `InheritedWidget` do núcleo com `void open(CntPathTarget)`. Ele é fornecido uma vez em `lib/app` (junto de `AppShell`, em `app_router.dart`), que traduz para `context.go` ou para a abertura do Raio-X que `lib/app/market_actions.dart` já faz.
- Sem `CntPathOpener` na árvore (teste de widget isolado), o caminho não aparece: nenhum botão morto.
- Rode `node tool/architecture/check.cjs`. Se o verificador recusar o desenho, a tarefa para e vira pergunta.

### 2.4 As frases (`lib/core/utils/cnt_leads.dart` e `lib/core/copy/cnt_voice.dart`)

- Uma função pura por tela, que recebe valores primitivos e devolve `CntReadout`, com `masked` quando a frase tem dinheiro ou quantidade.
- O texto que tem versão descontraída mora em `CntVoiceCopy`, como os marcos. A versão seca é o padrão.
- A função é chamada por seletor de BLoC ou por modelo de apresentação. Nada de cálculo dentro de `build()`.
- Teste de unidade para cada função: caso normal, cada reserva, valores ocultos e plural.

## 3. A frase de cada tela

Regras comuns:

- Calculada pelos dados que o estado da tela já tem. **Nenhuma rota nova.** Dado ausente leva à reserva; sem reserva, a tela fica sem frase.
- Descreve e nunca aconselha. Não comemora dinheiro nem resultado.
- Com valores ocultos, sai da frase só o que é dinheiro ou quantidade de cotas. Percentual, data, contagem de ativos e de movimentações ficam.
- Uma frase, no máximo duas orações. Termina com ponto.
- Enquanto a tela carrega, o esqueleto reserva uma linha em toda tela em que a frase é esperada (T-24), também no celular, onde a frase pode ocupar mais (T-30). O Extrato mostra "Carregando extrato". Em falha e em carteira vazia, vale o estado que a tela já tem, sem frase.

A coluna "Dado" diz de onde vem. Os textos foram aprovados pelo responsável (T-05, com as mudanças de T-07 a T-30); mudar um deles vira pergunta.

| Tela | Frase | Reserva | Dado |
|---|---|---|---|
| Visão geral | A de `highWaterReadout`: "2,7% abaixo do topo de R$ 440,6 mil, há 61 dias." ou "No topo desde 12 de dezembro." | Sem série: sem frase | `CntSummitChart.highWater` da série do patrimônio |
| Pendências | "2 itens a conferir e 1 em atualização automática." | "Nada a conferir." | Contagens da página |
| Meus ativos | "Ações BR é a maior classe, com 43,5% da carteira." | Uma classe só: "Toda a carteira está em Ações BR." | Alocação por classe do resumo |
| Raio-X, ativo na carteira | "Sua posição está 7,9% abaixo do topo, há 91 dias." ou "Sua posição está no topo desde 30 de novembro." Havendo compra em travessia, uma segunda frase, a de `CntVoiceCopy.crossingFor` para a mais antiga: "Em travessia há 3 meses." No topo, só esta segunda (T-20) | Sem série da posição: sem frase | `position_summit.dart`, `purchase_crossings.dart` |
| Raio-X, ativo fora da carteira | Sem frase | | |
| Proventos | "Renda em todos os meses de 2026, 23,5% acima de 2025." Com meses sem pagamento: "Renda em 9 de 12 meses de 2026, …" Com um ou dois meses contados: "Renda em 1 mês de 2027, …" | Sem ano anterior comparável: só a primeira oração. Ano sem renda de quem já recebeu: "Nenhum provento em 2027 até agora." ou, no ano que acabou, "Nenhum provento em 2024." Quem nunca recebeu: `CntVoiceCopy.noIncomeYet` | Série mensal do ano e a comparação anual que a tela já mostra |
| Extrato | "102 movimentações: 8 compras, 91 proventos, 1 aporte e 2 a receber." A parte que é zero não aparece. Bonificação, desdobramento, grupamento, amortização e taxa fecham a soma no fim: "105 movimentações: 8 compras, 91 proventos, 1 aporte, 2 a receber e 3 outras." (T-27) | Com filtro ativo: "12 movimentações neste filtro." | Totais do resumo do extrato |
| Risco e metas | "Concentração moderada: três posições somam 67% da carteira." O adjetivo é a leitura em palavras de `CntTerm.diversificacao` | Menos de três posições: "Toda a carteira está em N posições." | HHI e peso das três maiores |
| Mercado | "VALE3 é 12,8% da sua carteira." | Ativo fora da carteira ou índice: sem frase | As posições. A máxima de 52 semanas entra com a mudança da Brapi (T-12): "VALE3 está 4,2% abaixo da máxima de 52 semanas, e é 12,8% da sua carteira." |
| Panorama, Notícias | A manchete do "Resumo do dia" que o painel já mostra, com a marca "Gerado por IA" e ponto final. O painel não a repete (T-14) | Sem resumo: "4 notícias, 2 sobre ativos da sua carteira." | Resumo existente e lista |
| Panorama, Boletim Focus | "O Focus projeta Selic de 14,00% e IPCA de 4,30% para 2026." | Sem frase | Projeções do boletim |
| Panorama, demais abas | Sem frase | | |
| Explorar, Buscar | "9 ativos encontrados, ordenados por DY." | "Nenhum ativo neste filtro." | Lista carregada |
| Explorar, Fundos | Com filtro: "3 de 40 fundos, ordenados por DY." Sem filtro: "40 fundos, ordenados por DY." | Total desconhecido: "3 fundos carregados, ordenados por DY." Sem resultado: "Nenhum fundo neste filtro." | Lista carregada |
| Explorar, Comparador | "PETR4 tem o maior DY entre os 4 comparados." Faltando o DY de algum: "PETR4 tem o maior DY entre os 3 com DY." Menos de dois com DY, ou empate: sem frase | Vazio: o estado vazio atual | Ativos comparados |
| Explorar, Alertas | "5 alertas, 1 disparado." A contagem é de todos os alertas | Vazio: o estado vazio atual | Lista de alertas |
| Independência | A de `cnt_readouts.dart`: "Você chega lá em 2040." (T-06). A idade não entra: o app não a guarda. Com valores ocultos, sem frase (T-21) | A reserva que a função já tem | Simulação |
| Imposto de Renda | "Em 2025, 1 mês com DARF a pagar e 1 a conferir." | "Em 2025, nenhum mês com DARF a pagar." | Situação dos meses |

A única frase que vem de IA é a de Notícias, que já existe na tela e já traz a marca. Nenhuma outra usa IA.

## 4. Ordem de abertura

Do alto para baixo: **aviso, abas, frase, número principal e indicadores, busca e filtros, conteúdo.** É a ordem que `CntPageScaffold` já dá a `notice`, `tabs`, `lead` e `controls`. O que precisa mudar:

- **Mercado:** a busca de ativo sai de cima da faixa de índices e fica depois dela. O caminho fica ao lado da busca a partir de 1200 px (T-28) e antes dela abaixo disso.
- **Extrato:** a linha "102 movimentações · Todos os períodos" vira a frase. O período continua visível no filtro.
- **Explorar:** a linha "9 ativos encontrados" vira a frase.
- **Risco e metas, Pendências, Panorama:** ganham `lead`, que hoje não têm.
- **Independência:** "Prazo estimado" sai da tela, em qualquer largura, e dá lugar a `CntLeadLine`; a linha de premissas abaixo continua. No celular a frase não se repete junto dos parâmetros (T-29).
- **Visão geral, Meus ativos, Proventos:** a frase entra acima do bloco do número, que não muda (T-02). O patrimônio não se repete em destaque: a frase da Visão geral cita a distância e o valor do topo, não o saldo.
- **Travessia:** não muda. O título em cartaz é a abertura dela.

Em 390 px a frase ocupa até três linhas e nada mais muda de ordem.

## 5. Caminhos de cada tela

Até três, nesta prioridade, e só os que têm dado. Tela sem nenhum não mostra o bloco. Texto só com percentual, data e código.

O bloco fica logo depois dos indicadores, na largura de leitura (`CntReadingWidth`), em todas as telas (T-25). A exceção é o Mercado a partir de 1200 px: o caminho é um `CntActionLink` ao lado da busca, para não tirar altura do gráfico (T-28). O bloco entra e sai com os dados: o que vem depois dele tem chave, para não perder o estado.

| Tela | Caminho | Destino |
|---|---|---|
| Visão geral | Não ganha o bloco: os cartões laterais já são os caminhos dela | |
| Meus ativos | "N compras em travessia" | Travessia, aba Topos |
| | "ITSA4 é 34% da carteira" (a maior posição, a partir de 25%) | Raio-X do ativo |
| Raio-X | A linha "Em travessia há N meses" de `purchase_crossings.dart` vira link | Travessia, aba Topos |
| Proventos | O cartão "Próximo degrau" que já existe continua sendo o caminho para a Renda. A data do próximo pagamento não vira caminho: o indicador A receber já a mostra (T-15) | |
| | "FIIs pagam 58% da renda" (a classe que mais paga, a partir de 50%) | O bloco Proventos por classe, na mesma tela |
| Extrato | Nenhum: a seção A receber já está na tela (T-16) | |
| Risco e metas | "Ações BR está 9 p.p. acima da meta" (o maior desvio, a partir de 5 p.p.) | Aba Metas |
| | "N compras em travessia" | Travessia, aba Topos |
| | "ITSA4 é 34% da carteira" (a partir de 25%) | Raio-X do ativo |
| Mercado | "VALE3 está na sua carteira". A partir de 1200 px, ao lado da busca (T-28) | Raio-X do ativo |
| Independência | "Faltam 20% para o próximo degrau" | Travessia, aba Renda |
| Imposto de Renda | "Dezembro tem DARF a pagar" | O mês, na mesma tela. Some quando ele já está à vista (T-23) |

Os limites (25%, 50%, 5 p.p.) são desta mudança. Se a tela já tem um limite para o mesmo sinal, vale o da tela, e o executor registra.

"Compras em travessia" precisa da contagem que hoje vive em `JourneyTopsCubit`. Meus ativos e Risco e metas a recebem por `lib/app`, como `AppJourneyNextStep` faz com Proventos. Sem a contagem pronta, o caminho não aparece e não reserva espaço.

## 6. A maior queda em Risco e metas

Um cartão novo, logo depois da frase, antes de "Concentração":

- Título: `CntTerm.quedaMaxima`. Subtítulo: o período analisado, como hoje.
- Frase do cartão, em `title`: "A maior queda foi de 9,1%, de fevereiro a abril de 2026." Com queda zero: "Nenhuma queda no período analisado."
- Um número só: o gráfico não traz percentual próprio (T-18).
- Desenho: a linha do patrimônio no período, o alfinete no topo de onde a queda partiu, o nível tracejado e o vão hachurado, com `CntSummitChart` ou `CntCrossingFrame`. O executor escolhe o que já recebe esses dados prontos e registra. Nenhum pintor novo.
- Dados: `snapshot.maxDrawdown` (`peakDate`, `troughDate`, `pct`) e a série do patrimônio que a Visão geral usa. Os dois vêm do mesmo estado da carteira que `risk_cerrado_page_layout.dart` já lê. Sem a série, o cartão mostra só a frase e as datas.
- O indicador "Queda máxima" sai do cartão "Volatilidade", para o número não aparecer duas vezes. O requisito `Volatilidade ao lado da concentração` continua valendo com os dois indicadores restantes.
- Com valores ocultos: a escala em reais some, como no gráfico da Visão geral; percentual e datas ficam.
- `RepaintBoundary`, sem animação além da entrada única de `CntChartFrame`.

## 7. Um nome por grandeza

Em `lib/core/copy/cnt_terms.dart`, e nas telas por referência ao termo, nunca por texto solto.

| Ideia | Nome | O que muda |
|---|---|---|
| Distância do topo | Rótulo "Distância do topo", forma curta "Do topo" | `CntTerm.distanciaDoPico` passa a ter o rótulo que as telas já escrevem. Meus ativos, Raio-X e Tabela usam o termo. Na frase, sempre "X% abaixo do topo" |
| Queda máxima | Fica | A ajuda do termo passa a dizer que a queda é medida a partir de um topo |
| Patrimônio | "Patrimônio" (`CntTerm.patrimonio`), a soma do saldo dos ativos | Substitui "Patrimônio total", "Saldo em ativos" e "Saldo da carteira". Variações: "parcial" (falta preço), "filtrado" (com filtro) e "simulado" (modo manual). Na Travessia, o último ponto mensal é "Patrimônio no último fechamento" (T-07) |
| Renda média | "Média mensal", com o recorte no complemento ("últimos 12 meses", "em 2026") | Travessia troca "Renda mensal média" por "Média mensal"; o recorte já está no rótulo |
| Independência | "Independência financeira" | "Progresso FIRE" na Visão geral vira "Independência financeira". FIRE continua na busca e na ajuda |

## 8. Ondas e paralelo

A onda 1 roda sozinha: cria as peças do núcleo, muda `CntTerm` e fornece `CntPathOpener` em `lib/app`. As ondas 2 a 7 rodam em paralelo depois dela, cada uma num ramo e num PR próprios, sem arquivo de `lib/` em comum. A onda 8 roda por último, sozinha.

| Onda | Dona de |
|---|---|
| 1 | `lib/core/**`, `lib/app/router/app_router.dart`, `lib/app/journey*.dart`, `lib/features/journey/**`, `docs/design-system/**`, as histórias dos componentes novos |
| 2 | `lib/features/portfolio/**`, `lib/app/portfolio_overview.dart`, `lib/app/overview_income.dart`, `lib/widgetbook/stories/screens/visao_geral.dart` |
| 3 | `lib/features/assets/**`, `lib/app/journey_asset.dart`, `lib/app/position_chart.dart`, `lib/widgetbook/stories/screens/ativos.dart`, `raio_x.dart` |
| 4 | `lib/features/dividends/**`, `lib/widgetbook/stories/screens/proventos_extrato.dart` |
| 5 | `lib/features/risk_cerrado/**`, `lib/app/risk_cerrado.dart`, `lib/widgetbook/stories/screens/risco.dart` |
| 6 | `lib/features/market_news/**`, `lib/app/market_actions.dart`, `lib/widgetbook/stories/screens/mercado.dart`, `panorama.dart` |
| 7 | `lib/features/explore_fire_tax/**`, `lib/widgetbook/stories/screens/explorar.dart`, `independencia.dart`, `imposto.dart` |
| 8 | `test/widgetbook/**` compartilhado, `docs/**`, `openspec/**` |

Regras do paralelo:

- **O núcleo fecha na onda 1.** Uma onda do meio que precise mudar `lib/core` ou `app_router.dart` para e registra a pergunta. Por isso a onda 1 entrega as funções de frase de **todas** as telas, com teste, e o que as ondas 3 e 5 precisam de `lib/app` para receber a contagem de compras em travessia.
- **Imagens de referência** vêm do CI Linux. Cada onda atualiza só as imagens das telas dela.
- **`design-tokens.json` não muda.** Se mudar, é fora do trecho paralelo.
- `lib/widgetbook/catalog_fixtures.dart` e `screens.dart` são da onda 1; as ondas do meio só editam o arquivo da própria área.

## 9. O que só se vê na tela

A onda 8 refaz as 109 capturas e olha cada tela principal, em 1440 e 390:

- se a frase quebra bem em três linhas no celular e não empurra o número principal para fora da primeira dobra (`primeira_dobra_test.dart`);
- se a frase e o número não dizem a mesma coisa duas vezes;
- se a tela com frase, número, indicadores e caminhos não ficou mais pesada que a de hoje. Onde ficou, vira achado, e não correção sem decisão;
- quadros na Web em 2560 da Visão geral e de Risco e metas, com o roteiro da tarefa 16.5 de `cume-todas-as-telas`, antes e depois.

## 10. Como reverter

`git revert` do merge de cada PR. As ondas 2 a 7 dependem da 1: para reverter a 1, reverta antes as outras.
