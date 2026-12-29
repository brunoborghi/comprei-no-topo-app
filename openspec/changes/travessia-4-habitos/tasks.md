# Tarefas

## 0. Aprovação visual (antes de qualquer outra tarefa)
- [x] 0.1 Ler `../travessia-1-motor-e-retrospectiva/direcao-visual.md` e `../travessia-1-motor-e-retrospectiva/prototipo/Main.dc.html` (aba Hábitos).
- [x] 0.2 `CntYearRings` e `CntStepRail`, com história e imagens de referência (casos: 1 e 4 anos; 6 e 8 anos, que mostram só os 4 mais recentes; ano corrente incompleto; a versão em lista).
- [x] 0.3 Aba Hábitos e o roteiro do fechamento montados com os dados fictícios do protótipo, sem carteira e sem Firestore.
- [x] 0.4 Capturas em `evidencias/etapa-0/`: 390, 768 e 1440 px, claro e escuro, nas duas vozes, e a lista com escala de texto de 200%.
- [x] 0.5 **Parar e pedir a aprovação do responsável.** As tarefas 1 em diante só começam depois dela.

## 1. Constância
- [ ] 1.1 `contribution_streak.dart` com as regras de `design.md` 1. Testes: folga única, duas folgas em 12 meses, dois meses seguidos sem aporte, mês corrente sem aporte, lacuna de um mês e de dois, retirada no mês.
- [ ] 1.2 `JourneyKind.contributionStreak` no motor (teste dos limiares 6, 12, 24 e do passo de 12).

## 2. Fechamento
- [ ] 2.1 Regra de situação do imposto movida para o domínio de `explore_fire_tax`, com a tela de IR inalterada (os testes atuais da tela passam sem mudança).
- [ ] 2.2 Caso de uso `PrepareMonthClosing`: monta os quatro passos a partir da carteira e do relatório fiscal. Testes: sem metas por classe, relatório provisório, falha do relatório, mês fora da janela (M−2).
- [ ] 2.3 Contrato Firestore com `journey.closings`; as regras do repositório da API mudam conforme `regras-firestore.md`. Sem acesso a ele, parar e avisar o responsável.
- [ ] 2.4 `closeMonth` no repositório e no adaptador. Testes: mês já fechado é recusado, `incomeSteps` preservado, corte em 60 meses, sem rede devolve falha, conta A → troca → conta B.
- [ ] 2.5 Quatro `JourneyKind` de fechamento no motor (testes: nulo interrompe a sequência, Magic Number só no primeiro fechamento em que aparece).

## 3. Interface
- [ ] 3.1 Roteiro do fechamento em painel, com os quatro passos e o resumo.
- [ ] 3.2 Aba Hábitos: cartão do fechamento, constância com o calendário, sequências, e os estados de `design.md` 5. Filtro "Hábitos" na aba Linha, se existir.
- [ ] 3.3 Aviso do fechamento na linha de lembrança, se `travessia-2` estiver aplicada.
- [ ] 3.4 Textos nas duas vozes; `Semantics` do calendário; valores ocultos no passo de proventos.
- [ ] 3.5 Testes de widget em 390, 768, 1200 e 1440 px, nos dois temas, com teclado no roteiro.

## 4. Especificação e verificação
- [ ] 4.1 `openspec validate travessia-4-habitos --strict` válido.
- [ ] 4.2 `docs/arquitetura-e-design.md`: dono, custo e descarte da leitura fiscal do fechamento.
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
