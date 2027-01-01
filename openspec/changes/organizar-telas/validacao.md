# Validação: Organizar telas (app)

## Protótipo de `CntArrangeBoard` (tarefa 0.1, D0.1)

Feito em 01/01/2027. Página "Organizar telas (protótipo)" do catálogo (`lib/widgetbook/arrange_prototype.dart`): seis blocos de alturas diferentes, um com `fl_chart` e um com o gráfico de velas de verdade (`CntTradingViewChart`, quadro embutido).

**Resultado: segue com P1 (componente próprio).** Nenhum critério medido falhou. Falta medir em aparelho (ver "Não medido").

### Medido

Chrome do Windows, build `--profile` (dart2js), tela de 60 Hz, com eventos de ponteiro enviados pelo protocolo de depuração do navegador. O intervalo é o de `requestAnimationFrame` durante o arraste.

| Critério | Como | Resultado |
|---|---|---|
| Mover, mudar largura e ocultar com mouse | testes de widget e arrastes no Chrome | passa |
| Idem, com toque | testes de widget e toque simulado no Chrome, 390 px | passa. Fora da alça, o dedo rola |
| Idem, com teclado | testes de widget: Espaço, Enter, setas e Esc | passa |
| Velas não recarregam | contagem do aviso "ready" que a página do gráfico manda ao carregar | 1 carga, do início ao fim: entrar no modo, três arrastes, concluir |
| Quadros no arraste com seis blocos | três arrastes de 2,5 s com mouse, três começando por um bloco de texto e dois com toque | intervalo mediano de 16,7 ms, p95 de 16,8 ms |

**Ressalva.** O primeiro arraste com mouse de cada sessão tem um quadro lento no instante em que o bloco é erguido: 83 ms numa execução e 33 ms em outra. Não se repete nos arrastes seguintes, nem apareceu no toque. Deve ser preparo de desenho e de código na primeira vez, mas a causa não foi isolada. Depois dele, o pior intervalo foi de 18,5 ms.

### Não medido

- Perfil de quadros em Android e iOS de verdade. O toque acima é simulado no Chrome do computador e não substitui um aparelho intermediário. A página do protótipo mostra os tempos ao tocar em "Concluir", para fazer essa conferência.
- Velas em WebView nativo (Android e iOS). O "não recarrega" foi conferido só na Web.
- TalkBack e VoiceOver. Os textos e as ações são conferidos em teste, não com o leitor ligado.

### O que o protótipo ensinou

- Mover muda a posição, e não o lugar na árvore. Um objeto de desenho próprio posiciona os blocos, que ficam sempre na mesma ordem na árvore.
- O recorte do bloco existe também fora do modo, folgado. Se ele entrasse e saísse, o número de recortes em volta do quadro embutido mudaria, e o navegador poderia recriá-lo.

## Gravação no perfil (tarefa 0.5)

Em 01/01/2027, no emulador do Firestore 1.23.0, com as regras da PR 156 de `comprei-no-topo-api` (commit `7217f9e`). Nada foi gravado no banco de produção.

O formato de cada gravação de `FirestoreLayoutRemote` é conferido em teste com dublês. As mesmas gravações foram repetidas no emulador pelo SDK de JavaScript, e não pelo app:

| Gravação | Regras |
|---|---|
| Criação do perfil, sem `layout` | aceita |
| Primeira superfície sem `layout.v` | recusada |
| Primeira superfície com `layout.v`, tela larga | aceita |
| Outra superfície, celular | aceita, e as duas convivem |
| `nav` só com `order`, e com `bar` de quatro telas | aceita |
| Voltar uma superfície ou `nav` ao padrão (apaga a chave) | aceita |
| Tema do perfil depois de `layout` | aceita |
| Restaurar tudo (apaga `layout`) | aceita |

## Padrão idêntico (tarefa 0.13)

Em 01/01/2027, a Visão geral foi desenhada no commit de base (`18bedb08`) e neste código, em 164 combinações: as duas visões, onze larguras de 320 a 2560 px, texto em 100%, 130%, 150% e 200%, dois temas, densidade compacta e as dez situações do catálogo.

- Os 40.954 textos comparados têm a mesma posição e o mesmo tamanho. O maior desvio foi de 4 × 10⁻¹² px.
- 68 imagens são idênticas byte a byte. Nas outras 96, mudam de 1 a 4.336 pixels por imagem, quase sempre em 1 ou 2 níveis de cor de 255, e até 61 em alguns contornos. É arredondamento de pintura: os blocos passaram a ter camada própria. Não há bloco fora do lugar.
- `overview_lens_test.dart` e `cume_visao_geral_test.dart` passam sem nenhuma alteração.
- Nenhuma imagem de referência existente foi gerada de novo. No Windows, 92 delas falham também no commit de base, porque são desenhadas pela CI, no Linux. As 92 imagens produzidas pelos dois códigos são idênticas byte a byte.

A comparação cobre o conteúdo da página. A partir de 768 px, o cabeçalho ganhou o botão "Organizar", que é a exceção prevista. Abaixo disso não há botão: em 320, 390 e 767 px, com texto a 100%, 150% e 200%, cada texto e ícone do cabeçalho fica no mesmo lugar com e sem o modo disponível.

## Roteiro de teclado (D11)

Em 01/01/2027, na Visão geral do catálogo, com a moldura do app, no Chrome do Windows a 1440 px, build `--profile`, com a árvore de leitura ligada e teclas enviadas pelo protocolo de depuração:

| Passo | Resultado |
|---|---|
| Tab até "Mover Evolução do patrimônio" | o elemento em foco tem nome |
| Espaço e três setas para baixo | o bloco anda três posições, e o foco continua na alça |
| Esc | o bloco volta à origem, sem pergunta, e o modo continua |
| Espaço, duas setas, Espaço | o bloco fica, e "Desfazer" é ligado |
| Esc | "Descartar organização?" |
| Esc na pergunta | continua no modo, com a mudança |

O roteiro achou dois defeitos que os testes não pegavam, corrigidos e agora com teste: a alça em foco não tinha nome, e o navegador tirava o foco do bloco a cada passo, o que o soltava.

O Tab alterna entre a barra lateral e o conteúdo, pela posição na tela. Não foi comparado com o app de antes.

## Não verificado na Onda 0

- **TalkBack e VoiceOver.** O texto dos anúncios, as ações do bloco e a região viva do Android 16 são conferidos em teste. Ninguém ouviu o leitor.
- **Aparelho Android ou iOS**, inclusive o perfil de quadros.
- **O app inteiro ligado à conta.** A gravação foi conferida com dublês e, no emulador, pelo SDK de JavaScript.

## Aceite comum

Em 01/01/2027, no Windows: 8.004 testes passaram, sem falhas, fora os de integração e os de imagem. As 12 imagens novas conferem no Windows. `flutter analyze` e os verificadores de arquitetura, literais, catálogo, componentes, widget e contratos passaram.

Na CI, em Linux, sobre a junção com `main`: nenhuma imagem de referência que já existia mudou. Das 12 novas, cinco diferiam de 8 a 33 pixels das geradas no Windows e foram trocadas pelas da CI.

## Onda 2 · Medição no Chrome (tarefa 2.3)

01/01/2027, Chrome no Windows, `flutter build web --profile`, telas do catálogo com dados fictícios. Mesmo método dos PRs 196 e 198: versões alternadas, três rodadas de oito aberturas por versão, mediana do maior quadro de cada abertura. "Antes" é a `main` anterior à Onda 0 (`18bedb08`).

### Abertura, em ms

| Tela | Largura | Antes | Agora | Com `lazy` |
| :--- | :--- | ---: | ---: | ---: |
| Visão geral | 390 | 193 | 193 | 62 |
| Visão geral | 1440 | 205 | 208 | 105 |
| Mercado | 390 | 63 | 64 | 48 |
| Mercado | 1440 | 64 | 72 | 62 |
| Raio-X, Fundamentos | 390 | 110 | 116 | 50 |
| Raio-X, Fundamentos | 1440 | 108 | 119 | 51 |

- A Visão geral abre no mesmo tempo de antes da Onda 0. As medianas das três rodadas vão de 192 a 198 antes e de 192 a 201 agora, a 390 px. Os 130 ms medidos no PR 198 e os 193 ms de hoje são de sessões diferentes da máquina: só vale comparar dentro da mesma sessão.
- Mercado e Raio-X a 1440 px mostram de 8 a 11 ms a mais. As rodadas quase se tocam (60 a 69 contra 69 a 77; 105 a 119 contra 112 a 122): é uma diferença pequena, perto do ruído.
- Entre as duas versões há também mudanças que não são do modo Organizar. A tabela mede o app, não só o quadro.

### Arraste

Seis arrastes por tela e largura. Intervalo entre quadros, em ms.

| Tela | Largura | Mediana | p95 | p99 | Maior | Quadros acima de 20 ms |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: |
| Visão geral | 1440 | 16,7 | 16,9 | 17,5 | 25 | 1 de 906 |
| Visão geral | 390 | 16,7 | 16,8 | 17,0 | 18 | 0 de 905 |
| Mercado | 1440 | 16,7 | 16,8 | 17,0 | 100 | 4 de 893 |
| Mercado | 390 | 16,7 | 16,8 | 17,4 | 50 | 6 de 902 |
| Raio-X, Fundamentos | 1440 | 16,7 | 17,4 | 20,4 | 26 | 11 de 905 |
| Raio-X, Fundamentos | 390 | 16,7 | 16,8 | 16,9 | 67 | 1 de 905 |
| Raio-X, Técnica | 1440 | 16,7 | 17,7 | 23,6 | 168 | 25 de 1.345 |
| Raio-X, Técnica | 390 | 16,7 | 16,9 | 17,2 | 34 | 2 de 906 |

O arraste corre a 60 quadros por segundo. A meta de nenhum quadro acima de 16 ms não é cumprida por inteiro: há engasgos isolados, de um quadro, no Mercado e no Raio-X. A causa deles não foi investigada. A linha da Técnica a 1440 px é de uma segunda medição, com nove arrastes: na primeira foram 40 quadros em 760, com um intervalo de 96 ms.

### `lazy` em mais telas

Não foi ligado. A regra era ligar só onde o padrão idêntico e os testes existentes valessem, e eles não valem:

- Visão geral e Mercado: 38 testes falham com `lazy` (ordem dos blocos por visão, pares lado a lado, rolagem mantida na troca de visão, gráfico de velas no celular). Sem `lazy`, a suíte do CI passa.
- Raio-X: 9 testes falham (ordem por visão, indicadores de fundo, valores ocultos).

Boa parte das falhas é de teste que procura um bloco ainda não montado; não foram analisadas uma a uma. Recomendação:

1. **Visão geral:** vale uma mudança própria. No celular a abertura cai de 193 para 62 ms. Antes é preciso adaptar os testes, conferir a rolagem ao trocar de visão e os links que levam a um bloco.
2. **Raio-X:** o mesmo, depois da Visão geral. O ganho é de 116 para 50 ms.
3. **Mercado:** não compensa. O ganho é de cerca de 10 a 16 ms, e o gráfico de velas passaria a montar ao rolar.

### Não medido

- Android e iOS, em aparelho. Nenhum número acima vale para eles.
- Conta real, com a carteira do titular, e outros navegadores.

## Onda 2 · Roteiro no navegador (tarefa 2.6, a parte possível)

01/01/2027, Chrome, com o roteador, a moldura, o modo e a cópia do aparelho de verdade, e a nuvem e as páginas simuladas.

| Passo | Resultado |
| :--- | :--- |
| A dica aparece no botão "Organizar" a 1440 px, fecha ao clicar fora e não volta ao reabrir | Passa |
| A 390 px com toque, a linha "Segure o título para organizar" aparece acima do primeiro bloco | Passa |
| Teclado: Tab até "Organizar esta tela", Enter, Tab até a alça, Espaço, setas, Esc devolve, Espaço solta | Passa |
| "Concluir" grava a ordem na tela e na nuvem | Passa |
| Troca de titular: a conta B vê o padrão; a conta A revê o seu arranjo | Passa |
| Reabertura com rede e sem rede, pela cópia do aparelho | Passa |
| Voltar do navegador com rascunho pergunta. "Continuar organizando" fica no modo, com o endereço certo | Passa |
| Voltar de novo pergunta de novo. "Descartar" sai | Passa |
| Endereço mudado à mão com rascunho pergunta. "Descartar" vai ao endereço | Passa |
| Conta: "Organização das telas" lista celular, tela larga e menu | Passa |

"Sair da conta Google" com rascunho está coberto por teste de widget, não por este roteiro.

## Onda 2 · Roteiro do titular (tarefas 2.3, 2.6 e 0.15)

Anote, em cada passo, o aparelho e se passou. Ao terminar, marque a tarefa em `tasks.md`.

### Conta real e dois aparelhos (2.6)

1. No computador, entre na conta. Abra **Visão geral** e clique em "Organizar".
2. Leve o último bloco para o início, oculte um bloco e conclua.
3. Recarregue a página. A ordem e o bloco oculto continuam como você deixou.
4. No celular, entre na mesma conta. A Visão geral está na ordem padrão: o arranjo do computador não muda o do celular.
5. No celular, segure o título de um bloco, mude a ordem e conclua.
6. No computador, recarregue. A ordem do passo 2 continua.
7. No celular, ative o modo avião, feche o app e abra de novo. A ordem do passo 5 aparece.
8. Ainda sem rede, mude a ordem de **Mercado** e conclua. Volte a ter rede, espere um minuto e abra **Conta › Organização das telas** no computador. Mercado aparece em "Celular".
9. Saia da conta e entre com outra conta liberada. As telas estão no padrão. Volte à sua: a sua ordem volta.
10. Comece a organizar uma tela, mude um bloco e toque em "Sair da conta Google". O app pergunta antes.
11. Em **Conta › Organização das telas**, restaure uma tela e depois use "Restaurar tudo". As telas voltam ao padrão nos dois aparelhos, e a seção some.

### TalkBack, no Android (2.6 e 0.15)

1. Ligue o TalkBack e abra **Mais › Organizar esta tela**, na Visão geral.
2. Passe pelos blocos. Cada alça diz "Mover" e o nome do bloco.
3. Com o foco na alça, abra as ações do TalkBack. Mova o bloco para baixo. A nova posição é anunciada.
4. Oculte um bloco e traga-o de volta pela lista de ocultos.
5. Conclua. O fim do modo é anunciado e o foco não se perde.

### VoiceOver, no iPhone (2.6 e 0.15)

Os mesmos cinco passos. No passo 3, deslize para cima ou para baixo com o foco na alça para escolher a ação, e toque duas vezes.

### Quadros em aparelho (2.3)

1. Gere a versão de medição e abra no aparelho: `flutter run --profile`.
2. Abra o DevTools, aba Performance.
3. Abra Visão geral, Mercado e Raio-X e anote o maior quadro da abertura.
4. Em cada uma, arraste um bloco do início ao fim da tela e anote os quadros acima de 16 ms.
