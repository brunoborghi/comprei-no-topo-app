# Tarefas

## 0. Aprovação visual (antes de qualquer outra tarefa)
- [x] 0.1 Ler `../2026-12-29-travessia-1-motor-e-retrospectiva/direcao-visual.md` e, em `../2026-12-29-travessia-1-motor-e-retrospectiva/prototipo/`, `Main.dc.html` (aba Renda) e `Lembranca.dc.html`.
- [x] 0.2 `CntIncomeStairs` e `CntProgressRing`, com história e imagens de referência (casos: 2, 7 e 12 degraus; nenhum coberto; todos cobertos).
- [x] 0.3 Aba Renda e cartão "Próximo degrau" montados com os dados fictícios do protótipo, sem carteira e sem Firestore.
- [x] 0.4 Capturas em `evidencias/etapa-0/`: 390, 768 e 1440 px, claro e escuro, com e sem valores ocultos, nas duas vozes.
- [x] 0.5 **Parar e pedir a aprovação do responsável.** As tarefas 1 em diante só começam depois dela.

## 1. Contrato e regras (antes de qualquer tela)
- [ ] 1.1 No repositório da API: permitir, nas regras do Firestore, a escrita do campo `journey` de `/users/{uid}` pelo próprio titular, com os limites de `design.md` 5. Se este executor não tiver acesso a esse repositório, **parar aqui** e avisar o responsável. Não contornar com gravação local.
- [x] 1.2 `openspec/contracts/firestore-contract.json`: campo `journey`. Rodar `node tool/contracts/check.cjs` e `node --test tool/contracts/check.test.cjs`.
- [ ] 1.3 Prova de escrita e leitura do campo no ambiente de teste, com conta de teste, antes da interface.

## 2. Domínio
- [x] 2.1 `income_trail.dart`: média de 12 meses, situações dos degraus, próximo degrau. Testes: menos de 12 meses de história, mês corrente parcial, renda que cai depois de cobrir, degrau igual à média.
- [x] 2.2 `IncomeStep`, escada padrão a partir de `FireGoal`, validação dos degraus próprios (12, rótulo duplicado, valor não positivo).
- [x] 2.3 `JourneyKind.incomeStep` no motor (testes: primeira vez, degrau criado hoje com marco no passado, degrau apagado).
- [x] 2.4 Leituras da bola de neve sobre `MagicNumberService`, sem recalcular (teste de igualdade com o valor exibido em Independência).

## 3. Dados
- [x] 3.1 `JourneySettingsRepository`, o adaptador Firestore e o repositório com conferência de titular e geração. Testes: transação preserva outras chaves, item inválido descartado, conta A → troca durante a gravação → conta B.
- [x] 3.2 Registro na DI e regeneração dos arquivos gerados.

## 4. Interface
- [x] 4.1 Aba Renda: cabeçalho, trilha, bola de neve e os estados de `design.md` 6.
- [x] 4.2 Editor de degraus (teste: falha de gravação mantém a edição e não mostra sucesso).
- [x] 4.3 Cartão "Próximo degrau" em Proventos pela composição de `lib/app`.
- [x] 4.4 Textos nas duas vozes; valores ocultos e `Semantics`.
- [x] 4.5 Testes de widget em 390, 768, 1200 e 1440 px, nos dois temas.

## 5. Especificação e verificação
- [x] 5.1 `openspec validate travessia-3-trilha-da-renda --strict` válido.
- [x] 5.2 `docs/arquitetura-e-design.md`: a gravação de `journey` na seção "Sessão e dados".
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
- **Rótulo da meta.** O último degrau se chama "Independência" nas telas e em `design.md` 2, como o protótipo.
- **Renda média em cartaz.** Usa `posterSm` (60 e 44 px), o maior papel de dinheiro para um bloco. O protótipo usa 104 px.
- **Ajuda da altura.** É uma frase sempre visível abaixo da escada, e não um balão.
- **Todos os degraus cobertos.** `design.md` 8 não tem esse texto. Ficou "Todos os degraus cobertos", igual nas duas vozes.
- **Capturas.** Mostram só o conteúdo, sem a moldura do app, as abas e o cabeçalho da Travessia. As de 1188 px são a largura do conteúdo numa janela de 1440 px com a barra lateral aberta. O cartão não muda com os valores ocultos: só tem percentual.

Motor (seções 1 a 5):

- **Regras do Firestore (1.1 e 1.3): pendentes, e bloqueiam a publicação.** `tools/firestore/named.rules`, no repositório da API, ainda recusa o campo: `journey` falta na lista de chaves de `isValidUserProfile` e em `affectedKeys` da atualização. O código do app foi escrito antes disso, a pedido da coordenação. Até as regras saírem, ler funciona, e gravar um degrau mostra a falha e mantém a edição. A prova de escrita e leitura com conta de teste não foi feita.
- **Texto seco nos degraus da meta.** O domínio, os marcos e a situação na escada respeitam. A frase do próximo degrau lê `JourneyNextStep.fromGoal`. O texto descontraído "Chegou. Pode avisar o chefe" de `design.md` 8 não é usado, pela decisão da seção 9 da direção visual.
- **Já coberto, no tom descontraído.** A situação na escada é "Já pagou. Deu uma escorregada · n%": a especificação exige o percentual de hoje.
- **Dois aparelhos.** A gravação aplica só o que mudou desde a leitura, sobre o que está no servidor. Se o resultado passar de 12 degraus ou repetir um nome, é conflito e nada é gravado.
- **`read` e `changes`.** O repositório guarda a leitura da sessão, aceita `refresh` e avisa as outras telas abertas, para o cartão de Proventos acompanhar a edição.
- **Nome reservado.** Um degrau próprio não pode repetir o nome de um degrau da meta.
- **Mês corrente.** O marco de um degrau coberto no mês corrente leva a data de hoje, como o recorde de proventos.
- **Bola de neve.** Fica de fora o ativo elegível sem rendimento, preço ou saldo conhecido: não há Magic Number a mostrar. Com a lista de proventos cortada em 500, o total recebido por ativo é o que a API informa.
- **Edição com valores ocultos.** O formulário não mostra os valores: oferece "Mostrar valores".
- **Contrato.** A referência em `tool/contracts/reference.json` mudou só em `users` e `store`. `campos.csv` não foi regravado: já estava defasado em campos de outras mudanças.
- **5.3 e 5.4.** Faltam a suíte de integração, o modo `--api` e a conferência com uma carteira real. As capturas com a página ligada estão em `../2026-12-29-travessia-1-motor-e-retrospectiva/evidencias/ligacoes/`.

Ligação:

- **Uma forma só.** A aba Renda é a da página, por `JourneySources.income`. `JourneyIncomePane` saiu; os estados e a abertura do editor estão em `journey_live_sources.dart`, e `JourneyNextStepSlot` ganhou arquivo próprio.
- **Marcos dos degraus próprios.** A página refaz a leitura da jornada e a dos topos quando os degraus mudam, sem pedir velas de novo.
- **Cartão em Proventos.** Fica abaixo dos indicadores, só na aba Análise. Falha na primeira leitura dos degraus: some, sem aviso. Falha numa releitura: continua com os confirmados.
