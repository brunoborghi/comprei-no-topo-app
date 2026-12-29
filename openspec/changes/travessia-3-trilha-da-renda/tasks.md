# Tarefas

## 0. Aprovação visual (antes de qualquer outra tarefa)
- [x] 0.1 Ler `../travessia-1-motor-e-retrospectiva/direcao-visual.md` e, em `../travessia-1-motor-e-retrospectiva/prototipo/`, `Main.dc.html` (aba Renda) e `Lembranca.dc.html`.
- [x] 0.2 `CntIncomeStairs` e `CntProgressRing`, com história e imagens de referência (casos: 2, 7 e 12 degraus; nenhum coberto; todos cobertos).
- [x] 0.3 Aba Renda e cartão "Próximo degrau" montados com os dados fictícios do protótipo, sem carteira e sem Firestore.
- [x] 0.4 Capturas em `evidencias/etapa-0/`: 390, 768 e 1440 px, claro e escuro, com e sem valores ocultos, nas duas vozes.
- [ ] 0.5 **Parar e pedir a aprovação do responsável.** As tarefas 1 em diante só começam depois dela.

## 1. Contrato e regras (antes de qualquer tela)
- [ ] 1.1 No repositório da API: permitir, nas regras do Firestore, a escrita do campo `journey` de `/users/{uid}` pelo próprio titular, com os limites de `design.md` 5. Se este executor não tiver acesso a esse repositório, **parar aqui** e avisar o responsável. Não contornar com gravação local.
- [ ] 1.2 `openspec/contracts/firestore-contract.json`: campo `journey`. Rodar `node tool/contracts/check.cjs` e `node --test tool/contracts/check.test.cjs`.
- [ ] 1.3 Prova de escrita e leitura do campo no ambiente de teste, com conta de teste, antes da interface.

## 2. Domínio
- [ ] 2.1 `income_trail.dart`: média de 12 meses, situações dos degraus, próximo degrau. Testes: menos de 12 meses de história, mês corrente parcial, renda que cai depois de cobrir, degrau igual à média.
- [ ] 2.2 `IncomeStep`, escada padrão a partir de `FireGoal`, validação dos degraus próprios (12, rótulo duplicado, valor não positivo).
- [ ] 2.3 `JourneyKind.incomeStep` no motor (testes: primeira vez, degrau criado hoje com marco no passado, degrau apagado).
- [ ] 2.4 Leituras da bola de neve sobre `MagicNumberService`, sem recalcular (teste de igualdade com o valor exibido em Independência).

## 3. Dados
- [ ] 3.1 `JourneySettingsRepository`, o adaptador Firestore e o repositório com conferência de titular e geração. Testes: transação preserva outras chaves, item inválido descartado, conta A → troca durante a gravação → conta B.
- [ ] 3.2 Registro na DI e regeneração dos arquivos gerados.

## 4. Interface
- [ ] 4.1 Aba Renda: cabeçalho, trilha, bola de neve e os estados de `design.md` 6.
- [ ] 4.2 Editor de degraus (teste: falha de gravação mantém a edição e não mostra sucesso).
- [ ] 4.3 Cartão "Próximo degrau" em Proventos pela composição de `lib/app`.
- [ ] 4.4 Textos nas duas vozes; valores ocultos e `Semantics`.
- [ ] 4.5 Testes de widget em 390, 768, 1200 e 1440 px, nos dois temas.

## 5. Especificação e verificação
- [ ] 5.1 `openspec validate travessia-3-trilha-da-renda --strict` válido.
- [ ] 5.2 `docs/arquitetura-e-design.md`: a gravação de `journey` na seção "Sessão e dados".
- [ ] 5.3 Comandos de `tool/contracts/README.md`, todos verdes.
- [ ] 5.4 Capturas em `evidencias/` e conferência manual: a renda média bate com a soma dos 12 meses em Proventos dividida por 12.

## Critérios de aceite
- A escada padrão aparece sem nenhuma gravação.
- Um degrau próprio criado na Web aparece no Android depois de reabrir o app.
- A meta de independência não é alterada por nenhuma ação desta mudança.
- Com valores ocultos, nenhum valor de degrau aparece, e os percentuais aparecem.

## Desvios
Etapa 0:

- **Texto pequeno na história.** Era a história: um palco de 1200 px encolhido para a prancha de 800. A escada agora é mostrada no tamanho real e rola.
- **"Coberto · mar 2024" em duas linhas.** Era o componente: a coluna mínima não contava a situação. Agora conta, e a escada rola também quando as situações não cabem em uma linha, mesmo acima de 900 px e com até 8 degraus. O recuo depois do texto e a folga das bordas caíram um passo da escala, para os sete degraus do protótipo caberem ao lado da barra lateral em 1440 px.
- **Malha de pontos.** A escada usa `DotGridPainter`, o do palco. Só a troca não mudaria nada, porque a cor e o tamanho eram os mesmos (`borderFaint`): na escada, a cor passou a ser `borderStrong`. O palco da retrospectiva não mudou.
- **Rótulo da meta.** As telas usam "Independência", como o protótipo. `design.md` 2 diz "Meta de independência".
- **Renda média em cartaz.** Usa `posterSm` (60 e 44 px), o maior papel de dinheiro para um bloco. O protótipo usa 104 px.
- **Ajuda da altura.** É uma frase sempre visível abaixo da escada, e não um balão.
- **Todos os degraus cobertos.** `design.md` 8 não tem esse texto. Ficou "Todos os degraus cobertos", igual nas duas vozes.
- **Capturas.** Mostram só o conteúdo, sem a moldura do app, as abas e o cabeçalho da Travessia. As de 1188 px são a largura do conteúdo numa janela de 1440 px com a barra lateral aberta. O cartão não muda com os valores ocultos: só tem percentual.
