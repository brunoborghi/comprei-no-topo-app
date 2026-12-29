# Tarefas

## 0. Aprovação visual (antes de qualquer outra tarefa)
- [x] 0.1 Ler `../2026-12-29-travessia-1-motor-e-retrospectiva/direcao-visual.md` e `../2026-12-29-travessia-1-motor-e-retrospectiva/prototipo/Main.dc.html` (aba Hábitos).
- [x] 0.2 `CntYearRings` e `CntStepRail`, com história e imagens de referência (casos: 1 e 4 anos; 6 e 8 anos, que mostram só os 4 mais recentes; ano corrente incompleto; a versão em lista).
- [x] 0.3 Aba Hábitos e o roteiro do fechamento montados com os dados fictícios do protótipo, sem carteira e sem Firestore.
- [x] 0.4 Capturas em `evidencias/etapa-0/`: 390, 768 e 1440 px, claro e escuro, nas duas vozes, e a lista com escala de texto de 200%.
- [x] 0.5 **Parar e pedir a aprovação do responsável.** As tarefas 1 em diante só começam depois dela.

## 1. Constância
- [x] 1.1 `contribution_streak.dart` com as regras de `design.md` 1. Testes: folga única, duas folgas em 12 meses, dois meses seguidos sem aporte, mês corrente sem aporte, lacuna de um mês e de dois, retirada no mês.
- [x] 1.2 `JourneyKind.contributionStreak` no motor (teste dos limiares 6, 12, 24 e do passo de 12).

## 2. Fechamento
- [x] 2.1 Regra de situação do imposto movida para o domínio de `explore_fire_tax`, com a tela de IR inalterada (os testes atuais da tela passam sem mudança).
- [x] 2.2 Caso de uso `PrepareMonthClosing`: monta os quatro passos a partir da carteira e do relatório fiscal. Testes: sem metas por classe, a mesma situação da tela de IR, falha do relatório, mês fora da janela (M−2).
- [ ] 2.3 Contrato Firestore com `journey.closings`; as regras do repositório da API mudam conforme `regras-firestore.md`. Sem acesso a ele, parar e avisar o responsável.
- [x] 2.4 `closeMonth` no repositório e no adaptador. Testes: mês já fechado é recusado, `incomeSteps` preservado, corte em 60 meses, sem rede devolve falha, conta A → troca → conta B.
- [x] 2.5 Quatro `JourneyKind` de fechamento no motor (testes: nulo interrompe a sequência, Magic Number só no primeiro fechamento em que aparece).

## 3. Interface
- [x] 3.1 Roteiro do fechamento em painel, com os quatro passos e o resumo.
- [x] 3.2 Aba Hábitos: cartão do fechamento, constância com o calendário, sequências, e os estados de `design.md` 5. Filtro "Hábitos" na aba Linha, se existir.
- [x] 3.3 Aviso do fechamento na linha de lembrança, se `travessia-2` estiver aplicada.
- [x] 3.4 Textos nas duas vozes; `Semantics` do calendário; valores ocultos no passo de proventos.
- [x] 3.5 Testes de widget em 390, 768, 1200 e 1440 px, nos dois temas, com teclado no roteiro.
- [x] 3.6 Passos com detalhes: pagamentos e doze meses de proventos, doze meses de aporte, desvio por classe e tickers no Magic Number. Testes em 390 e 1440 px, com valores visíveis e ocultos.

## 4. Especificação e verificação
- [x] 4.1 `openspec validate travessia-4-habitos --strict` válido.
- [x] 4.2 `docs/arquitetura-e-design.md`: dono, custo e descarte da leitura fiscal do fechamento.
- [ ] 4.3 Comandos de `tool/contracts/README.md`, todos verdes.
- [ ] 4.4 Capturas em `evidencias/` e conferência manual: fechar um mês na Web e ver o mês fechado no celular.

## Critérios de aceite
- A constância aparece completa sem nenhum fechamento feito.
- Nenhum valor em reais nem quantidade é gravado em `journey`.
- Fechar o mesmo mês em dois aparelhos resulta em um registro só.
- O app não emite notificação do sistema por causa da Travessia.

## Desvios
Etapa 0:

- **0.2 já estava pronta.** `CntYearRings`, `CntStepRail`, as histórias e as imagens de referência vieram da onda 1 e não mudaram aqui.
- **Onde abrir.** O corpo da aba e o roteiro são composições da funcionalidade, e não componentes `Cnt*`. Por isso são casos em Telas, "Travessia: hábitos e nota (protótipo)", no Widgetbook, sem prancha nem imagem de referência.
- **Dados.** O protótipo não traz o conteúdo dos quatro passos. O total de novembro (R$ 236) é o da retrospectiva dele. Os 5 pagamentos, o desvio de 3,2 pontos e "Sem DARF" foram inventados na fixture. O roteiro também tem uma versão com passos sem dado ("Sem meta", "A conferir").
- **Título do bloco.** "Novembro está disponível", como no protótipo, e não "Fechamento de novembro disponível" da tabela de `design.md` 7. A legenda acima já diz "Fechamento mensal". O texto da tabela continua valendo para a lembrança da Visão geral.
- **Sequências na voz descontraída.** "Dentro da meta" usa algarismo ("4 meses no prumo"), como em `design.md` 7. O protótipo escreve "Quatro". "Em dia desde" leva o ano, que o protótipo só mostra na voz seca.
- **Empilhado.** Quando os anéis e o texto não cabem lado a lado, o texto vem antes do desenho. O protótipo põe os anéis primeiro.
- **Explicação.** O texto acompanha a apresentação: "Cada anel é um ano…" nos anéis e "Cada linha é um ano…" na lista.
- **Atalhos do roteiro.** Saem do roteiro e quem o abriu decide o destino. No catálogo, um aviso diz para onde iriam.
- **Estados que faltam.** Sem histórico, fechamentos não lidos, gravando, falha e mês fechado em outro aparelho são da tarefa 3.2.
- **Capturas.** Mostram só o corpo da aba, sem o cabeçalho, as abas e a moldura do app. As de 200% e as do roteiro estão só na voz seca.

Tarefas 1 a 4:

- **2.3 em aberto.** O contrato do app descreve `journey.closings`. As regras do banco estão especificadas, mas não publicadas na API: até lá a gravação é recusada, o roteiro mostra a falha e o mês continua aberto. A referência de `tool/contracts` mudou só nos resumos `users` e `store`, refeitos pela função do verificador.
- **4.3 em aberto.** `check.cjs --api` e a suíte `integration` não foram executados: dependem da API irmã, que está em outro branch.
- **4.4 em aberto.** As capturas estão em `evidencias/motor/`. A conferência manual entre Web e celular depende das regras publicadas.
- **Aporte zero e sem informação.** `WealthHistory` devolvia nulo nos dois casos, e a regra da lacuna precisa separá-los. Agora zero é um mês informado sem entrada (inclusive retirada), e nulo é falta de informação. Os gráficos do topo continuam sem marca nos dois casos.
- **Folga na contagem.** Entra na sequência quando vem outro aporte depois dela. Um marco que cairia na folga vale a partir desse aporte. Dois meses seguidos sem aporte desfazem a folga do primeiro.
- **Marco no mês corrente.** A data seria o fim do mês, no futuro: até lá, vale o dia de hoje.
- **Sem metas por classe.** Quem nunca gravou metas recebe as sugeridas do app. Elas não contam como metas da pessoa: valem só com `targetRevision` maior que zero ou valores diferentes dos sugeridos. Sem o preço de um ativo, os pesos ficam "A conferir".
- **Dois meses na janela.** O cartão oferece M e, em segundo plano, M−1. Um mês anterior ao começo da carteira não é oferecido. M−1 fechado depois de M entra na sequência, e o marco leva a última data.
- **Alocação e Magic Number de M−1.** São os do momento do fechamento, não os do fim do mês fechado.
- **Doze meses nos gráficos.** `CntMiniBars` e `CntMonthDots` só mostravam de janeiro a dezembro. Ganharam `endsAt`, opcional: a janela termina no mês fechado, que leva o destaque. Sem ele, nada muda. `CntMonthDots` também ganhou `unknown`, para meses sem informação.
- **Imposto sem detalhes.** O passo mostra a situação, a frase e o atalho. O relatório traz valores, mas eles são da tela de IR.
- **Pagamentos sem logotipo.** A imagem seria uma leitura de rede só para enfeitar.
- **Sem aportes no histórico.** Só o cartão da constância fica vazio. O fechamento continua disponível.
- **Leitura na Visão geral.** O aviso precisa saber se o mês foi fechado. A leitura da conta só acontece do dia 1 ao dia 10 e enquanto o aviso não foi dispensado. Se falha, não há aviso. O toque abre a aba Hábitos.
- **Avançar no passo Imposto** antes da resposta cancela a leitura e deixa "A conferir". Voltar ao passo lê de novo.
