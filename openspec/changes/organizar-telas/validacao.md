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
