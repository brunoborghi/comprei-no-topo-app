# Tarefas

## 0. Aprovação visual (antes de qualquer outra tarefa)
- [ ] 0.1 Ler `../travessia-1-motor-e-retrospectiva/direcao-visual.md` e `../travessia-1-motor-e-retrospectiva/prototipo/Main.dc.html` (aba Hábitos).
- [ ] 0.2 `CntYearRings` e `CntStepRail`, com história e imagens de referência (casos: 1 e 4 anos; 6 e 8 anos, que mostram só os 4 mais recentes; ano corrente incompleto; a versão em lista).
- [ ] 0.3 Aba Hábitos e o roteiro do fechamento montados com os dados fictícios do protótipo, sem carteira e sem Firestore.
- [ ] 0.4 Capturas em `evidencias/etapa-0/`: 390, 768 e 1440 px, claro e escuro, nas duas vozes, e a lista com escala de texto de 200%.
- [ ] 0.5 **Parar e pedir a aprovação do responsável.** As tarefas 1 em diante só começam depois dela.

## 1. Constância
- [ ] 1.1 `contribution_streak.dart` com as regras de `design.md` 1. Testes: folga única, duas folgas em 12 meses, dois meses seguidos sem aporte, mês corrente sem aporte, lacuna de um mês e de dois, retirada no mês.
- [ ] 1.2 `JourneyKind.contributionStreak` no motor (teste dos limiares 6, 12, 24 e do passo de 12).

## 2. Fechamento
- [ ] 2.1 Regra de situação do imposto movida para o domínio de `explore_fire_tax`, com a tela de IR inalterada (os testes atuais da tela passam sem mudança).
- [ ] 2.2 Caso de uso `PrepareMonthClosing`: monta os quatro passos a partir da carteira e do relatório fiscal. Testes: sem metas por classe, relatório provisório, falha do relatório, mês fora da janela (M−2).
- [ ] 2.3 Contrato Firestore com `journey.closings`; conferir os limites nas regras do repositório da API. Sem acesso a ele, parar e avisar o responsável.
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
(preencher na execução)
