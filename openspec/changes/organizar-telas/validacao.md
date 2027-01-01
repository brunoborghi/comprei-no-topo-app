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
