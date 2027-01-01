# Design: Organizar telas (app)

Ler antes: `proposal.md`, `referencias.md` e `api.md` desta pasta; `docs/arquitetura-e-design.md`; `docs/design-system/padroes.md` (1.1, 1.2, 5, 6 e 10); `.agents/rules/07-performance-and-functional-parity.md`; `openspec/flutter-overrides.md`.

Prefixos: `F/` = `lib/features/`, `CW/` = `lib/core/widgets/`, `CP/` = `lib/core/preferences/`.

O levantamento do código foi feito em 01/01/2027 sobre `origin/main` (`a4350b5c`). Números de linha e contagens de blocos são daquele dia: conferir antes de usar.

## Decisões

Do titular, em 01/01/2027:

| # | Decisão |
|---|---|
| T1 | O investidor move, oculta e muda a largura dos blocos |
| T2 | Entram também: ordem das abas, dos indicadores da faixa de KPIs, das colunas da Tabela e a navegação |
| T3 | O arranjo fica na conta, um para celular e outro para tela larga |
| T4 | A visão (Técnica ou Fundamentos) é o ponto de partida: cada visão guarda o seu arranjo |
| T5 | Entrada por modo Organizar explícito |
| T6 | Larguras: terço, meia, dois terços e inteira |
| T7 | Fixos: avisos, frase de abertura e valor principal. IR e Pendências mantêm a sequência. Administração fica fora |
| T8 | O botão "Organizar" é discreto, só ícone, e não compete com o título da página (depois do protótipo). Abaixo de 768 px ele não aparece (depois da Onda 0) |

Do plano, confirmadas pelo titular em 01/01/2027, uma a uma, em questionário:

| # | Decisão | Motivo |
|---|---|---|
| P1 | Componente próprio em `core`, sem pacote novo | `referencias.md`, seção 3 |
| P2 | Mudanças em rascunho; gravação só no Concluir | Lei P4 da regra 07 e padrão dos painéis pesquisados |
| P3 | No modo, cada bloco aparece recortado a uma altura curta | Arrastar um bloco de 800 px de altura não é agradável. O conteúdo não é remontado |
| P4 | A coluna lateral das telas que a têm continua sendo uma região, com ordem própria | Manter o padrão idêntico ao de hoje (29% da área). Dissolver na grade mudaria a largura para 33% |
| P5 | Linha incompleta cresce na proporção até fechar 12 colunas, só com os blocos na largura padrão. Revista em 01/01/2027: a largura escolhida pela pessoa vale exatamente, e a sobra fica vazia | `padroes.md` 1.1 só permite 12, 8+4, 7+5, 6+6, 4+4+4 e 3+3+3+3 no padrão. Esticar a escolha parecia defeito: "Dois terços" continuava na linha inteira |
| P6 | Aba e indicador só mudam de ordem, não são ocultados. Item de navegação também não | Pedido foi "ordem". Ocultar destino deixaria tela sem caminho |
| P7 | As colunas escolhidas da Tabela migram das chaves locais para o arranjo da conta | Um só lugar para ordem e escolha |
| P8 | Visão geral é feita na Onda 0, como piloto | É a única tela que já reordena blocos; prova o "padrão idêntico" antes das trilhas |

## Regras gerais

1. **Padrão idêntico.** Sem arranjo gravado, cada tela renderiza como hoje. As imagens de referência existentes não são regeneradas. Uma tela que precise regenerar está errada. Exceção única, a partir de 768 px: o ícone "Organizar" na linha do título, se a imagem incluir o cabeçalho.
2. **Identificador estável.** Todo bloco, aba, indicador e coluna tem um `id` em kebab-case, de até 32 caracteres, que nunca muda nem é reaproveitado. É ele que vai para a conta.
3. **Bloco não é remontado ao mover.** Cada bloco tem `GlobalKey` e `RepaintBoundary`. O WebView ou iframe do TradingView nunca é recriado (lei P5).
4. **Nada de regra de negócio em `build()`.** Resolver e empacotar o arranjo são funções puras em `CP/`.
5. **Fronteira de `core`.** `CP/` e `CW/` não importam `shared_preferences`, Firestore nem features. Chaves e serialização ficam nos adaptadores.
6. **Literais.** Medidas, durações e cores do modo vêm de `lib/core/theme` (`CntArrange`, criado na Onda 0). O contrato visual é republicado só na Onda 0.
7. **Palavras.** Modo: "Organizar". Ações: "Mover para cima", "Mover para baixo", "Mover para o início", "Largura", "Ocultar", "Mostrar", "Desfazer", "Restaurar padrão", "Cancelar", "Concluir". Larguras: "Terço", "Meia", "Dois terços", "Inteira". Lista: "Ocultos". A unidade é "bloco". O conjunto é "organização" na interface e "arranjo" no código e nos documentos.

## Modelo

### D1 Superfície, variante e forma

Um arranjo é identificado por três partes:

| Parte | Valores | Exemplo |
|---|---|---|
| Superfície | `id` do destino, mais sufixo quando a tela tem abas ou listas próprias | `visao-geral`, `risco.risk`, `raio-x.price`, `ativos.tabela`, `visao-geral.kpis`, `proventos.abas` |
| Variante | `price`, `business` ou ausente | só nas superfícies que mudam com a visão |
| Forma | `phone` (menos de 768 px) ou `large` (768 px ou mais) | T3 |

Chave gravada: `<superfície>` ou `<superfície>--<variante>`, dentro de `phone` ou `large`. Caracteres permitidos: `a-z`, `0-9`, `-` e `.`.

A forma é decidida pela largura da janela, não do bloco. O tablet usa o arranjo `large` com a conversão de D4.

### D2 Declaração do bloco

`CP/screen_layout.dart`, Dart puro:

```dart
enum CntSpan { third, half, twoThirds, full }   // 4, 6, 8 e 12 colunas

class BlockSpec {
  final String id;
  final String title;          // nome no menu, na lista Ocultos e na busca
  final CntSpan span;          // largura padrão
  final Set<CntSpan> spans;    // larguras permitidas; contém [span]
  final double minWidth;       // menor largura útil, em px lógicos, com texto a 100%
  final bool hideable;         // padrão true
  final BlockRegion region;    // main ou side
  final bool sideable;         // pode ir para a coluna lateral
}
```

Cada superfície declara `List<BlockSpec> specs` e `List<String> defaultOrder(variant)`. A ordem e as larguras padrão reproduzem o desenho de hoje.

Três papéis não entram em `specs`:

| Papel | O que é | Comportamento |
|---|---|---|
| Fixo no topo | avisos, frase de abertura (`CntLeadLine`), valor principal | ficam como estão, fora do modo e dentro dele (T7) |
| Cauda | a lista ou tabela preguiçosa que ocupa o resto da tela (lista de Meus ativos, Extrato) | sempre inteira, sempre por último, não oculta. Continua sendo sliver preguiçoso |
| Sequência | passos do IR, itens de Pendências | a superfície declara `sequence: true`: não move nem oculta, só aceita largura onde fizer sentido. Na prática, essas duas telas só ganham o modo para os blocos que não são passo |

### D3 Arranjo gravado e resolução

```dart
class ScreenLayout {
  final List<String> order;            // ids, na ordem de leitura
  final Set<String> hidden;
  final Map<String, CntSpan> spans;    // as que a pessoa escolheu, mesmo iguais à padrão
  final Set<String> side;              // ids na coluna lateral
}

ScreenLayout resolve(List<BlockSpec> specs, List<String> defaults, ScreenLayout? stored);
```

Regras de `resolve`, cada uma com teste:

1. `stored == null` devolve o padrão.
2. Id gravado que não existe mais é descartado.
3. Bloco novo, que não está em `stored.order`, entra logo depois do vizinho anterior dele na ordem padrão que esteja presente; se não houver, no início.
4. Oculto que não é `hideable` volta a aparecer.
5. Largura fora de `spans` volta à padrão. Na coluna lateral a largura é ignorada.
6. `side` só vale para bloco `sideable`.
7. Bloco desligado pela plataforma (`RemoteSettings`: risco, fundamentos, IA, notícias) ou ausente para aquele ativo não aparece nem em Ocultos. A posição gravada dele é mantida para quando voltar.
8. `ScreenLayout` igual ao padrão é gravado como ausência (apaga a chave).

### D4 Empacotamento em linhas

`CP/layout_rows.dart`, função pura `pack(order, spans, minWidths, width, columns)`:

1. Colunas disponíveis: 1 no celular; 2 metades no tablet (`third` vira `half`, `twoThirds` vira `full`); 12 a partir de 1200 px.
2. Com texto acima de 130%, vale a regra do tablet mesmo em 1200 px ou mais. Acima de 150%, uma coluna.
3. Percorre a ordem somando larguras. Fecha a linha quando o próximo não cabe em 12.
4. Linha que soma menos de 12 cresce na proporção (P5), só com os blocos na largura padrão: 6 vira 12; 4+4 vira 6+6; 4+6 vira 5+7; 8 vira 12. Um bloco de largura escolhida (presente em `spans`) não cresce: 4 escolhido com 6 padrão vira 4+8, e 8 escolhido sozinho fica 8, com 4 vazias no fim da linha. A sobra conta como vizinho na conta das calhas, e 8 mede o mesmo com e sem um 4 ao lado.
5. Se, depois de 4, um bloco fica mais estreito que o `minWidth` dele, o último bloco da linha desce para a seguinte e a regra 4 se repete. Sozinho e ainda abaixo do `minWidth`, o bloco ocupa a linha toda, mesmo com largura escolhida.
6. Blocos da mesma linha têm a mesma altura (requisito "Equal-Height Side-by-Side Card Rows").

**Largura na linha.** Descontadas as calhas, a linha é repartida na proporção das colunas: 8+4 é 2:1, como os `flexes` de `CntEqualHeightRow`. A metade tem a mesma medida da grade de 12, e o padrão da Visão geral não muda.

**Largura escolhida igual à padrão (decisão de 01/01/2027).** Escolher no menu, pela alça ou pelo teclado a largura igual à padrão é gravado como escolha e fixa o bloco. Só "Restaurar" devolve o bloco ao crescimento automático. Os arranjos gravados antes não precisam de migração: tinham só as larguras diferentes da padrão, que passam a valer exatamente, e os demais blocos seguem automáticos.

**Grade da tela (`CntArrangeSurface.grid`).** As regras 1 e 2, a calha `sectionGap` e a coluna lateral do andaime não reproduzem telas que já dividiam as linhas de outro jeito. Nelas, quem nunca organizou veria outra tela. `CntArrangeGrid` diz o que difere; o que fica nulo segue a regra geral, e sem `grid` nada muda:

| Campo | Nulo | Quem usa |
|---|---|---|
| `gap`: calha na linha e até a coluna lateral | `sectionGap` | Proventos, Extrato e Risco (24), Hábitos (16) |
| `rowGap`: respiro entre linhas | `sectionGap` | Hábitos (16) |
| `columns`: 1, 2 ou 12 | regras 1 e 2 | Proventos e Extrato (8+4 em 1920 px com texto a 150% e em 2560 px a 200%), Risco (duas colunas em 2560 px a 200%) |
| `side`: largura da coluna lateral; zero, sem coluna agora | regra do andaime (D5) | Hábitos, que decide pela área e pelo texto |

A página resolve os valores na área em que está. O `minWidth` continua valendo, e um bloco da lateral sem coluna não perde a região gravada.

O par "Renda passiva" e "Risco" da Visão geral é o caso de teste da regra 5: `minWidth` de 840 px (Fundamentos) e 1072 px (Técnica), hoje em `OverviewBlock.threeWide` e `fourWide`. O cenário "sem espaço lado a lado" da especificação continua passando.

**Montagem ao rolar (`CntArrangeSurface.lazy`).** O quadro monta todos os blocos ao abrir, como a Visão geral já fazia. Uma tela que era uma lista preguiçosa (Proventos) declara `lazy: true`, e fora do modo o quadro só monta as linhas que se veem ao abrir e, ao rolar, mais 250 px, como as listas do Flutter. O bloco montado não é desmontado ao sair da vista: nenhuma tela perde estado. As linhas por montar ocupam a altura média das outras. No modo, todos são montados, porque o arraste precisa das medidas. Uma tela com bloco que carrega dados ou guarda edição ao ser montado só liga o campo se hoje já o monta ao rolar.

### D5 Coluna lateral (P4)

A região `side` existe só onde `CntPageScaffold` recebe `aside` hoje, a partir de 1200 px e com texto até 130%. Mantém a largura atual. Os blocos dela são empilhados. Abaixo de 1200 px entram no fluxo no ponto em que entram hoje.

No modo, a pessoa arrasta um bloco `sideable` para dentro ou para fora da coluna, ou usa "Mover para a coluna lateral" e "Mover para a área principal" no menu. Se a coluna ficar vazia, a área principal ocupa a largura toda.

O inverso também vale (decisão do titular, 01/01/2027): sem bloco visível na área principal, os da coluna ocupam a largura toda, um por linha. A região gravada não muda: quando um bloco principal volta, a coluna volta. No modo, um bloco da coluna erguido abre as duas áreas de novo.

### D6 Onde fica guardado

Perfil `/users/{uid}`, campo novo `layout` (contrato em `api.md`):

```json
{
  "layout": {
    "v": 1,
    "phone": { "visao-geral--business": { "o": ["monthly-income", "income"], "h": ["health"] } },
    "large": { "visao-geral--business": { "o": ["..."], "h": [], "s": { "returns": "two-thirds" }, "a": ["market"] } },
    "nav":   { "order": ["visao-geral", "proventos"], "bar": ["visao-geral", "ativos", "proventos", "mercado"] }
  }
}
```

`o` ordem, `h` ocultos, `s` larguras (`third`, `half`, `two-thirds`, `full`), `a` coluna lateral. Limites: até 64 superfícies por forma, até 40 ids por superfície.

- **Escrita:** pelo SDK, como as demais preferências (`F/auth/data/datasources/auth_remote_datasource.dart`), com `updateDoc` por caminho de campo (`FieldPath('layout', forma, chave)`), para o celular e o desktop não se sobrescreverem. Toda gravação leva também `layout.v` e `updatedAt`: as regras exigem `v` (`api.md`). `layout` não entra na criação do perfil. Última escrita vence por superfície.
- **Cópia local:** chave `comprei_no_topo_layout_<uid>` em `DevicePreferences`, JSON com o mesmo formato. É por titular. A tela abre com a cópia local, sem esperar a nuvem.
- **Entrada na conta:** o perfil da nuvem sobrepõe a cópia local, como as outras preferências (`lib/app/auth_profile_sync.dart`).
- **Sem rede:** grava local e o Firestore envia quando voltar. Falha de escrita não desfaz o arranjo na tela; mostra o aviso de sincronização que o perfil já usa.
- **Versão:** `v` diferente de 1 é ignorado e o padrão vale. O app não apaga o que não entende.

### D7 Estado

| Peça | Onde | Papel |
|---|---|---|
| `LayoutStore` (contrato) | `CP/layout_store.dart` | `read(key, form)`, `write(key, form, layout?)`, `watch`, `resetAll()` |
| Adaptador | `lib/core/data/` | junta cópia local e perfil |
| `LayoutCubit` | `lib/core/presentation/cubit/layout_cubit.dart` | `@lazySingleton`. Estado: mapa de arranjos do titular. Provido em `lib/app/app.dart` |
| `ArrangeCubit` | `lib/core/presentation/cubit/arrange_cubit.dart` | um por tela em modo Organizar. Estado: rascunho, bloco em arraste, pilha de desfazer (até 20 passos) |

As telas leem o arranjo com `BlocSelector` na chave delas. Trocar de visão troca a chave.

## Modo Organizar

### D8 Entrada e saída

| Entrada | Onde |
|---|---|
| Botão "Organizar": só o ícone (`LucideIcons.layoutDashboard`, conferir o nome no pacote), sem rótulo e sem moldura, na cor de texto de apoio | na linha do título da página, depois dele e dos controles da tela, em toda tela com superfície declarada, a partir de 768 px |
| Comando "Organizar esta tela" | `lib/app/cnt_command_bar.dart` |
| Toque longo de 400 ms no título de um bloco | só em aparelho de toque; entra no modo já com o bloco erguido |

O botão é discreto por decisão do titular em 01/01/2027, depois do protótipo: ele não compete com o título da página. Regras:

- `CntIconButton`, alvo de 44×44, sem rótulo visível, sem borda e sem preenchimento em repouso; realce só ao passar o mouse e no foco.
- Abaixo de 768 px não há botão, por decisão do titular em 01/01/2027: o título fica em uma linha, como antes. Ali se entra segurando o título de um bloco ou pela busca.
- Nunca quebra para uma linha própria abaixo do título.
- Nome acessível e dica ao passar o mouse: "Organizar esta tela".
- Some enquanto o modo está aberto; a barra do modo assume.
- Quem não percebe o ícone tem outros três caminhos: a barra de comandos, o toque longo e a dica única (Onda 2, item 2).

A barra do modo fica presa no topo do conteúdo: "Organizando {tela} · {visão} · {Celular ou Tela larga}", Desfazer, Restaurar padrão, Cancelar e Concluir. No celular, Cancelar e Concluir ocupam o lugar da barra inferior enquanto o modo dura.

- **Concluir** grava (D6) e sai.
- **Cancelar** descarta o rascunho e sai.
- **Restaurar padrão** troca o rascunho pelo padrão. Só grava no Concluir. Entra na pilha de desfazer.
- Sair da tela, fechar o painel ou voltar com rascunho alterado pede confirmação, com o mesmo padrão `unsaved` de `showCntRightDrawer`. Vale para o voltar do navegador, um endereço digitado, os links da página e "Sair da conta Google" (Onda 2, itens 7 e 8).
- Num painel estreito, "Desfazer" e "Restaurar padrão" ficam só com o ícone, para as quatro ações caberem na mesma linha.
- `Esc` cancela o arraste em curso; sem arraste, equivale a Cancelar.

O modo vale para a tela e a forma atuais. Redimensionar a janela cruzando 768 px com o modo aberto sai do modo como Cancelar, depois da confirmação.

**Painel ao lado ou por cima de uma tela** (decisão do titular em 01/01/2027: cada um com o seu). `CntArrangeHost(panel: true)` diz que o anfitrião é um painel.

- O botão do cabeçalho e o comando da busca organizam sempre a tela de trás (`ArrangeHubState.host`). O painel traz a própria entrada, que chama `ArrangeHubState.panel`.
- Um modo por vez. Com um deles aberto, as entradas do cabeçalho e da busca somem. Entrar no outro tira o primeiro do modo, com a confirmação se houver mudança, e o toque longo no outro não ergue bloco.
- Sair da tela pelo menu lateral ou pela busca pergunta a quem estiver no modo. Quando a sessão termina sozinha, os dois rascunhos são descartados sem pergunta: não há mais conta onde gravar.
- "Mostrar bloco" vale para qualquer superfície à vista, tela ou painel.

### D9 O bloco no modo

- Conteúdo inerte: não recebe toque nem foco, e o leitor de tela lê só o título e os controles do modo.
- Recortado à altura `CntArrange.preview` (200 px na tela larga, 120 px no celular), com esmaecimento na base (P3). O conteúdo continua montado com a mesma chave.
- Alça de arraste à esquerda do título, de 44×44.
- Selo com a largura atual ("Meia"), só na tela larga. No tablet, o selo e a leitura de tela dizem a largura convertida (terço aparece como "Meia"); o menu marca a escolhida.
- Menu (`CntActionMenu`): Mover para cima, Mover para baixo, Mover para o início, Largura (só as permitidas), Mover para a coluna lateral (quando couber), Ocultar.
- Alça de largura na borda direita, só na tela larga e só se o bloco permite mais de uma largura.
- Sem animação em laço (nada de tremor). `padroes.md` 5 ganha a linha do arraste na Onda 2.

### D10 Arrastar

| Momento | Comportamento |
|---|---|
| Pegar | Mouse: arrasta ao pressionar a alça. Toque: arrasta ao tocar a alça; fora dela o gesto rola a tela. `CntHaptics.medium` |
| Erguido | O bloco segue o ponteiro numa camada flutuante, com sombra de `CntElevation`. No lugar de origem fica o marcador |
| Marcador de destino | Contorno tracejado na cor da marca, com o tamanho que o bloco terá ao soltar. É o mesmo traço do "nível do topo" de `CntPinChart` |
| Vizinhos | Acomodam-se em até `CntMotion` curto (resposta em até 140 ms). Com movimento reduzido, trocam direto. `CntHaptics.selection` a cada troca de posição |
| Bordas | A 80 px do topo ou da base da área de rolagem, a tela rola sozinha |
| Soltar | O bloco assenta no marcador. `CntHaptics.light`. Fora de área válida, volta à origem |
| Largura | Arrastar a alça da borda mostra as guias das 12 colunas e prende em 4, 6, 8 e 12, só nas permitidas |

Valor do arraste fica em `ValueNotifier` local; o `ArrangeCubit` só recebe a posição final (lei P4). Com overlay ou modo aberto, o gráfico de velas fica com `pointer-events: none` (lei P5).

### D11 Sem arrastar (WCAG 2.5.7 e `padroes.md` 6)

- Tudo o que o arraste faz está no menu do bloco, com um clique ou toque por ação.
- Teclado: Tab chega à alça; Espaço ou Enter ergue; setas movem (para os lados mudam a largura quando a alça de largura está em foco); Espaço ou Enter solta; Esc devolve.
- Leitor de tela: ações personalizadas no `Semantics` do bloco (mover para cima, para baixo, ocultar) e anúncio a cada mudança: "Rentabilidade, posição 3 de 9, largura meia".
- Alvos de 44×44. Foco com o desenho único do sistema.

### D12 Ocultos

- No modo, a lista "Ocultos" fica no fim da tela: uma linha por bloco, com "Mostrar". Arrastar um bloco até ela também oculta.
- Fora do modo, se houver ocultos, a tela termina com uma linha discreta: "3 blocos ocultos", com a ação "Organizar".
- A busca global acha o bloco oculto pelo título e oferece "Mostrar bloco". Exceção: os do Raio-X, que não é rota, aparecem só pela linha de ocultos.
- Um caminho (`CntPathList`) ou link interno que aponta para um bloco oculto mostra o bloco naquela visita, com a faixa "Oculto na sua organização" e a ação "Mostrar sempre".
- Todos os blocos ocultos: a tela mostra os fixos e o vazio "Todos os blocos estão ocultos", com "Organizar" e "Restaurar padrão".
- A máscara de valores não muda no modo.

## Além dos blocos (T2)

### D13 Abas

`CntSegmentedTabs` e as abas presas do andaime recebem `order` e, no modo Organizar, viram arrastáveis na horizontal, com "Mover para a esquerda" e "Mover para a direita" no menu de cada aba. Superfície `<tela>.abas`, com variante onde a visão já muda a ordem (Raio-X).

- A aba continua na URL. Sem `?tab=`, abre a primeira da ordem da pessoa.
- No Raio-X, a visão define a ordem padrão e a aba inicial, como hoje.
- Aba desligada pela plataforma não aparece.

### D14 Indicadores

As faixas de KPIs (Visão geral, Proventos, Risco e as demais que usarem o componente de faixa) recebem `order`. Superfície `<tela>.kpis`. O valor principal da tela é fixo. No modo, a faixa mostra alças e os indicadores trocam de lugar na horizontal (na vertical, no celular).

### D15 Colunas da Tabela

`F/assets/domain/services/bench_positions.dart`: `chosen(lens, stored)` passa a respeitar a ordem de `stored`. No modo Organizar, as colunas aparecem numa faixa acima do cabeçalho, com alça e menu (1A, item 2; não há arraste no próprio cabeçalho), e o seletor de colunas (`_ColumnPicker` em `assets_bench.dart`) ganha alças na lista.

- Superfície `ativos.tabela`, com variante da visão, só na forma `large` (a Tabela existe a partir de 1200 px).
- Migração (P7): na primeira leitura, se houver `bench_columns_price` ou `bench_columns_business` locais e nenhum arranjo na conta, eles viram `o` (na ordem do enum, que é a de hoje) e as demais colunas viram `h`. As chaves antigas não são apagadas.
- A coluna do ativo é fixa à esquerda.

### D16 Navegação

`layout.nav` (D6), fora de `phone` e `large`:

- `order`: ordem dos destinos **dentro de cada grupo** (Carteira, Mercado e notícias, Planejamento). Vale na barra lateral, no trilho e na folha "Mais". Grupos não mudam de ordem e destino não muda de grupo. Administração fica por último.
- `bar`: as quatro telas da barra inferior do celular. A primeira é sempre Visão geral ("Início"). As outras três são escolhidas entre os demais destinos. Padrão: Ativos, Proventos, Mercado.
- Entrada: "Organizar menu" no rodapé da barra lateral e no topo da folha "Mais". Mesmas alças, menu e teclado dos blocos.
- A folha "Mais" também ganha "Organizar esta tela", que abre o modo de D8 na tela em exibição: no celular o cabeçalho não tem o botão. Só aparece em tela com superfície declarada.
- `lib/core/navigation/app_destination.dart` continua sendo a ordem padrão e a dos ramos do roteador. O arranjo muda só a ordem de exibição; os índices do `StatefulShellRoute` não mudam.

Como ficou na trilha 1G:

- `lib/core/navigation/nav_arrangement.dart` resolve `layout.nav` para a barra lateral, o trilho, a barra inferior e "Mais". `CW/cnt_nav_arrange.dart` é o painel "Organizar menu" (folha no celular), com o `ArrangeCubit` da Onda 0 no rascunho.
- `order` guarda só os grupos que diferem do padrão. Sem isso, mexer em Planejamento mudaria a ordem de Carteira em "Mais", onde hoje Pendências vem antes de Risco e, na barra lateral, depois. Num grupo organizado, as duas seguem a ordem da pessoa.
- Na barra inferior, um destino desconhecido, repetido ou desligado na plataforma dá lugar ao primeiro do padrão que estiver fora dela. Trocar uma tela é pelo menu dela, em "Trocar por".
- As entradas aparecem só com a organização da conta ligada (`LayoutCubit`), como as da Onda 0. O ponto de aviso de Explorar e da Bússola acompanha o destino que vai para a barra inferior.

## Donos dos arquivos

### Pronto para todas (Onda 0)

`CP/screen_layout.dart`, `CP/layout_rows.dart`, `CP/layout_store.dart`, adaptador em `lib/core/data/`, `LayoutCubit`, `ArrangeCubit`, `CntArrange` em `lib/core/theme`, `CW/cnt_arrange_board.dart` (grade, arraste, marcador, alça de largura, teclado), `CW/cnt_arrange_bar.dart` (barra do modo), `CW/cnt_arrange_hidden.dart` (lista e linha de ocultos), suporte a `order` nas abas e na faixa de KPIs, e `CntPageScaffold` com o parâmetro novo:

```dart
CntPageScaffold(
  arrange: CntArrangeSurface(id: 'risco.risk', specs: ..., defaults: ...),
  blocks: { 'indicadores': widget, 'grade': widget, ... },   // no lugar de body
  tail: ...,                                                 // opcional
)
```

`body`, `aside` e `after` continuam funcionando para as telas ainda não convertidas.

### Encaixes (criados vazios na Onda 0)

| Arquivo | Dono depois |
|---|---|
| `lib/app/arrange.dart`: registro das superfícies para a busca e para a tela de Conta. Já importa os oito arquivos abaixo | Onda 0; ninguém mais edita |
| `F/<feature>/presentation/<feature>_surfaces.dart`, um por feature, com lista vazia | a trilha da feature |
| `lib/widgetbook/stories/arrange_<feature>.dart`, um por feature | a trilha da feature |

### Quem mexe em quê

| Onda | Arquivos de `lib/` |
|---|---|
| 0 | `lib/core/**`, `lib/app/app.dart`, `lib/app/arrange.dart`, `lib/app/cnt_command_bar.dart`, `lib/app/portfolio_overview.dart`, `F/portfolio/presentation/pages/portfolio_overview_page.dart`, `F/portfolio/presentation/widgets/overview_*`, `F/auth/data/**` e `F/auth/domain/**` (campo `layout`), injeção gerada, contratos |
| 1A | `F/assets/**` |
| 1B | `F/dividends/**` |
| 1C | `F/risk_cerrado/**` |
| 1D | `F/market_news/**` |
| 1E | `F/explore_fire_tax/**` |
| 1F | `F/journey/**`, `lib/app/journey.dart`, `F/portfolio/presentation/pages/portfolio_issues_page.dart` |
| 1G | `CW/app_shell.dart` e os widgets de navegação que ele usa, `lib/core/navigation/**`, `lib/app/router/**` |
| 2 | `F/auth/presentation/**`, documentos, limpeza |

### Podem correr juntas?

As sete trilhas da Onda 1 não têm arquivo de `lib/` em comum. 1G é a única que edita `lib/core`, e só os arquivos da navegação, que a Onda 0 não deixa pendentes. Se uma trilha precisar mudar `CW/cnt_arrange_*` ou `CP/`, ela para e abre um PR próprio contra `main`, que as outras incorporam. O contrato visual gerado (`design-tokens.json`) e a injeção gerada só mudam nas Ondas 0 e 2.

## Onda 0 · Fundação e Visão geral (sozinha; produção só depois da tarefa 0.5 da API)

### D0.1 Protótipo

Antes de tudo, `CW/cnt_arrange_board.dart` numa história do Widgetbook com seis blocos falsos de alturas diferentes, um deles com um `fl_chart` e outro com o gráfico de velas. Critérios para seguir com P1:

- mover, mudar largura e ocultar com mouse, toque (Android e iOS) e teclado;
- o gráfico de velas não recarrega ao mover;
- perfil de quadros no Chrome e num Android intermediário: sem quadro acima de 16 ms durante o arraste com seis blocos.

Se algum falhar e não houver correção em dois dias de trabalho, parar e levar ao titular a alternativa: `reorderables` para o celular e componente próprio só para a tela larga.

### D0.2 Contratos

`openspec/contracts/firestore-contract.json`: campo `layout` em `/users/{uid}`, versão 1.10.0, conforme `api.md`. Captura e SHA-256 pelo verificador (`tool/contracts/check.cjs`). `openapi.yaml` não muda.

### D0.3 Modelo, guarda e estado

D1 a D7. Testes de `resolve` (oito regras), `pack` (seis regras, nas larguras 390, 768, 1200, 1440, 1920 e 2560, com texto a 100%, 130%, 150% e 200%), serialização, versão desconhecida, cópia local por titular e sobreposição pela nuvem.

### D0.4 Componentes

D8 a D14, com história e imagem de referência para cada `Cnt*` público, nos dois temas: bloco em repouso no modo, erguido, marcador, alça de largura com guias, lista de ocultos, linha de ocultos, barra do modo (tela larga e celular), abas e faixa de KPIs no modo.

### D0.5 Visão geral (piloto)

`overview_lens_blocks.dart` deixa de decidir a ordem sozinho: `OverviewBlock.order(lens)` vira o `defaultOrder` da superfície `visao-geral`, e `rows`, `isChart`, `isStrip` são substituídos por `BlockSpec` (gráficos: padrão `half`; faixas: padrão `half`, com os `minWidth` de D4; alocação e posições: como estão hoje). Ids: o `name` do enum em kebab-case (`monthly-returns`, `risk-return`...). Gráfico de patrimônio, prioridades e mercado passam a ser blocos declarados, com a posição de hoje como padrão. A faixa `ExecutiveKpiStrip` ganha a superfície `visao-geral.kpis`.

Aceite específico: `overview_lens_test.dart` e `cume_visao_geral_test.dart` passam sem mudar as expectativas de ordem e de pares; as imagens de referência da Visão geral não mudam.

### D0.6 Busca

Comando "Organizar esta tela" e resultado "Mostrar bloco" para ocultos, lendo `lib/app/arrange.dart`.

### D0.7 O que a Onda 0 acrescentou ao desenho

Peças que as trilhas usam e que as seções acima não previam:

- **`specsBy`** em `CntArrangeSurface`: blocos, larguras e `minWidth` por visão e forma. Na Visão geral, a largura padrão de um gráfico e a menor largura das faixas mudam com a visão.
- **`beside`**: quantos blocos do começo ficam ao lado da coluna lateral (D5). Na Visão geral, dois.
- **`parts`**: as superfícies de abas e de indicadores da mesma tela. "Desfazer", "Restaurar padrão" e "Concluir" valem para todas.
- **`CntArrangeLive` e `CntArrangeInert`**: o topo fica inerte no modo. A parte com abas ou indicadores organizáveis entra em `CntArrangeLive`, e quem a escreve desliga o resto com `CntArrangeInert`.
- **`CntTabOrder` e `firstArrangedTab`**: ordem das abas, e a aba que abre sem `?tab=`.
- **`ArrangeHub`**: liga o cabeçalho, a busca e a tela em exibição.
- Com uma coluna só, "Mover para cima", "para baixo" e "para o início" ignoram a região: ali os blocos da lateral seguem a mesma ordem dos outros.
- Onde o sistema não aceita anúncio (Android 16), o bloco movido vira região viva.

### Decisões do titular depois da Onda 0 (01/01/2027)

1. **Voltar do navegador e links da página com rascunho: perguntar, na Onda 2.** O voltar do Android, `Esc`, a barra lateral, a barra inferior e a busca já perguntavam antes de sair. Feito no fecho (Onda 2, item 7).
2. **Título no celular: tirar o ícone.** Com o sino de avisos, o botão levava "Visão geral" a duas linhas entre 360 e 390 px. Abaixo de 768 px ele deixa de existir (T8, D8), e a folha "Mais" ganha a entrada na trilha 1G (D16).

## Onda 1 · Sete trilhas em paralelo (depois da Onda 0)

Roteiro comum de cada trilha:

1. Ler a página e listar os blocos de hoje, por aba e por visão. Dar `id` e título a cada um. Onde já existe chave (`ValueKey('paths')`, `'indicadores'`...), o `id` aproveita o nome.
2. Medir o `minWidth` de cada bloco: a menor largura em que título, ação e conteúdo cabem sem corte, com texto a 100%. Declarar as larguras permitidas. Tabelas e o gráfico de velas: só `full`.
3. Declarar a superfície em `<feature>_surfaces.dart`, com o padrão igual ao de hoje.
4. Trocar `body`/`aside` por `blocks`. Onde a página junta tudo num só item para não perder estado, manter essa garantia: teste que move um bloco com estado (meta em edição, conferência em andamento, ampliação das velas) e confere que o estado ficou.
5. Abas e faixa de KPIs da tela, se houver.
6. Testes de tela em `testCume` (390, 768, 1200, 1440, 1920, 2560), dois temas: padrão idêntico; um arranjo alterado por forma; todos ocultos; valores ocultos; texto a 150% e 200%.
7. Imagem de referência de cada bloco em cada largura permitida.

| Trilha | Telas e superfícies | Atenção |
|---|---|---|
| 1A · Ativos | Meus ativos (`ativos`; a lista é cauda), Tabela (`ativos.tabela`, D15), Raio-X (`raio-x.abas` e uma superfície por aba: `raio-x.price`, `raio-x.business`, `raio-x.income`, `raio-x.moves`) | O Raio-X não é rota e abre em painel: o modo vive dentro do painel. O arranjo é por tipo de aba, não por ativo; blocos que o ativo não tem seguem a regra 7 de D3. Renda fixa, Tesouro e cripto não têm variante |
| 1B · Proventos | Proventos (`proventos.abas`, `proventos.analise`, `proventos.kpis`), Extrato (`extrato`; a tabela é cauda) | `_Reflow.full/.pair` é substituído pelo empacotamento de D4 com o mesmo resultado padrão |
| 1C · Risco | `risco.abas`, `risco.risk`, `risco.targets`, `risco.notes`, `risco.stress`, `risco.kpis` | Metas em edição não podem perder o que foi digitado ao mover |
| 1D · Mercado | Mercado (`mercado`), Panorama (`noticias.abas` e uma superfície por aba) | Mercado tem ordem diferente no celular e no desktop hoje: vira o padrão de `phone` e de `large`. O gráfico de velas é `full`, não é recriado e, por `MarketFillColumn`, ocupa a altura que sobra só enquanto for o último bloco visível da primeira dobra; senão usa a altura fixa de hoje do celular. Override M-04 vira o padrão, não uma trava |
| 1E · Explorar | Explorar (`explorar.abas` e uma superfície por aba), Independência (`fire`), Imposto de Renda (`ir`) | Independência usa andaime próprio (`_FireFrame`, exceção M-08): embrulhar com o mesmo `CntArrangeBoard`. No IR os passos 1 a 3 são sequência (T7); movem-se só período, caminhos e recursos |
| 1F · Travessia | Travessia (`travessia.abas` e uma superfície por aba), Pendências (`pendencias`) | Travessia usa `slivers` e mantém abas vivas com `SliverVisibility`. Em Pendências os itens são sequência; movem-se as três seções |
| 1G · Navegação | D16, com "Organizar esta tela" na folha "Mais" | Não mexer nos índices dos ramos. Testar retorno à origem da busca e os redirecionamentos antigos |

### 1A · Ativos: decisões e desvios

Respostas do titular em 01/01/2027. Os itens 2, 3 e 4 foram confirmados no fecho.

1. **Resumo de Meus ativos.** O saldo é fixo (T7). "Alocação por classe" e "Último pregão" são blocos da superfície `ativos`, que se movem e se ocultam. A tela tem dois quadros dessa superfície: um ao lado do saldo, com os dois, e outro abaixo, com "Caminhos". Um bloco muda de lugar dentro do quadro dele, e no modo cada quadro tem a própria lista "Ocultos". No celular o pregão não existe, como antes, e não aparece entre os ocultos.
2. **Alças das colunas da Tabela: desvio de D15.** As colunas têm de 64 a 132 px, e duas ações de 44 px não cabem no cabeçalho junto do nome. No modo, as colunas à vista aparecem numa faixa acima do cabeçalho, com alça e menu, e a tabela acompanha o rascunho. Não há arraste no próprio cabeçalho.
3. **Busca e blocos ocultos do Raio-X.** O Raio-X não é rota, e a busca só abre rotas. Um bloco oculto dele é mostrado pela linha de ocultos, sem "Mostrar bloco" na busca.
4. **Entrada do modo no Raio-X.** O painel cobre o cabeçalho do app e tem um ícone "Organizar" próprio, a partir de 768 px, visível para todos.
5. **Raio-X ao lado da Tabela (a partir de 1440 px): cada um com o seu.** O botão do cabeçalho do app organiza a tela de trás, também com o painel aberto, e o ícone do painel organiza o Raio-X. As regras estão em D8. Com a Tabela no modo, o painel fica inerte. Na página do celular o Raio-X é a tela à vista, e a busca o organiza.
6. **Tese e último balanço (PR 192).** São blocos da aba Fundamentos, `thesis` depois de Valuation e `earnings-note` antes do checklist, nas posições em que chegaram. Nos ativos sem essa aba, a tese fica acima das abas e é fixa. Oculto, o bloco não é montado e não pede nada à IA.

### 1B · Proventos: o que foi feito

Larguras padrão por área, medida no tamanho do texto: abaixo de 1040, de 1040 a 1559 e a partir de 1560.

| Superfície | Bloco | Padrão | Aceita | `minWidth` |
|---|---|---|---|---|
| `proventos.analise` | `paths` Caminhos | inteira | inteira | 0 |
| | `monthly` Proventos mensais | inteira / inteira / meia | meia, ⅔, inteira | 460 |
| | `annual` Proventos anuais | inteira / ⅔ / meia | meia, ⅔, inteira | 460 |
| | `classes` Proventos por classe | inteira / ⅓ / ⅓ | todas | 320 |
| | `payers` Maiores pagadores | inteira / inteira / ⅔ | ⅔, inteira | 1024 |
| | `reconciliation` Conferência com o arquivo | meia | meia, ⅔, inteira | 560 |
| | `stocks` Proventos de stocks | meia | meia, ⅔, inteira | 560 |
| `extrato` | `summary` Resumo do extrato | inteira; ⅔ a partir de 1200 | meia, ⅔, inteira | 320 |
| | `receivables` A receber | inteira; ⅓ a partir de 1200 | todas | 320 |

Fixos: avisos, frase de abertura, "Recebido no ano", próximo passo da Travessia e, no Extrato, busca e filtros. Os realizados são a cauda. `proventos.abas` ordena Análise e Mapa anual; `proventos.kpis`, A receber, Média mensal e Rendimento sobre o custo.

Decisões do titular (01/01/2027):

1. **Mapa anual: oferecer o modo**, só para a ordem das abas, como Metas, Notas e Simulações em Risco. A superfície é `proventos.mapa`, com um bloco só (`map`), que não se oculta nem muda de largura. Feito no fecho.
2. **Cenário "Primeira aba": citar "Mapa anual".** Extrato é uma tela à parte desde antes desta mudança. Texto corrigido no fecho.

**Abertura da Análise a 390 px.** O quadro montava os sete blocos de uma vez, e a abertura passava de 31 ms para 84 a 88 ms. Com `lazy` na Análise (D4, "Montagem ao rolar"), o maior quadro da abertura é de 25 ms, igual ao da `main` na mesma sessão de medição. O Extrato não precisa: são dois blocos. Falta medir em celular.

### 1C · Risco: o que a trilha definiu

Inventário, na ordem de hoje. "Terço", "meia", "dois terços" e "inteira" são as larguras permitidas.

| Aba | Bloco | Larguras | Menor largura útil |
|---|---|---|---|
| Risco | `queda`, `indicadores` | meia, dois terços, inteira | 438 |
| Risco | `caminhos` | todas | 320 |
| Risco | `exposicoes`, `desvio`, `exposicao-real`, `amostras` | todas | 438 |
| Risco | `correlacao` | todas | a da matriz, pelo número de classes |
| Metas | `metas` | inteira | não se oculta |
| Notas | `notas` | inteira | não se oculta |
| Simulações | `simulador` | inteira | não se oculta |

- A largura padrão dos blocos da grade vem da área (`RiskGrid`): terço em três colunas, meia em duas. A calha é 24 e as colunas vêm da mesma conta, por `CntArrangeGrid`. Uma largura escolhida igual ao padrão da janela em que a pessoa conclui também é gravada, desde 01/01/2027, e vale em qualquer janela. Antes ela se perdia: em outra janela voltava o padrão dela.
- `indicadores` é um bloco, e a ordem dos indicadores (`risco.kpis`) muda na faixa "Ordem dos indicadores", no topo do modo: o bloco fica inerte enquanto se organiza. Cada indicador só muda de lugar dentro do próprio grupo, e os grupos não mudam de ordem. Retorno ajustado ao risco tem um indicador só e não entra na faixa. Um arranjo gravado que misture grupos é lido grupo a grupo. A concentração é o valor principal e não muda de lugar.
- Metas em edição seguem montadas fora do quadro nas outras abas. No modo, o rodapé de salvar some e volta ao sair.
- `?tab=risco` passa a valer: a busca abre a aba certa quando a primeira aba da pessoa é outra.

Decisões do titular (01/01/2027):

1. **Indicadores: mover só dentro do grupo.** Os títulos de grupo ficam.
2. **Organizar em Metas, Notas e Simulações: manter**, mesmo que ali só a ordem das abas mude.

### 1D · Mercado e Panorama: inventário e decisões

Larguras: terço (1/3), meia (1/2), dois terços (2/3) e inteira. A primeira é a padrão. Entre parênteses, o `minWidth`.

| Superfície | Blocos (`id`), na ordem padrão | Fixo |
|---|---|---|
| `mercado`, celular | `chart` (inteira), `search`, `watchlist`, `references`, `paths`, `abroad` | frase de abertura |
| `mercado`, tela larga | `references` (inteira, 1/2, 2/3; 440), `paths` (todas; 272), `search` (inteira, 1/2, 2/3; 400), `chart` com a carteira (inteira), `abroad` (inteira, 1/2, 2/3; 440) | frase de abertura |
| `noticias.abas` | `noticias`, `economia`, `mercados`, `calendario` | não se ocultam |
| `noticias.noticias` | `list` (2/3, 1/2, inteira; 440), `briefing` (1/3, as demais; 272), ausente com a IA desligada | frase de abertura |
| `noticias.focus` | `projections` (1/3, as demais; a largura da tabela), `charts` (2/3, 1/2, inteira; `mediumWidth`) | sub-abas e frase |
| `noticias.indicadores` | `rates` (1/3, as demais; 272), `curve` (2/3, 1/2, inteira; `mediumWidth`) | sub-abas e frase |
| `noticias.tesouro`, `noticias.fluxo`, `noticias.calendario` | `treasury`, `flow`, `agenda` (inteira), não se ocultam | sub-abas e frase |

`paths` só existe quando há caminho e ele não cabe ao lado da busca. As velas vão até o fim da janela enquanto só "Brasil no exterior" vier depois delas; senão ficam com 380 px. A linha entre a busca e as velas só aparece com as duas vizinhas. Reordenar as abas não troca a que está aberta: a nova primeira vale na próxima abertura sem `?tab=`. Com Notícias fora do começo, o endereço dela é `/noticias?tab=noticias`.

Decisões do titular (01/01/2027), todas como recomendado: manter.

1. **A carteira anda com as velas na tela larga.** Ali ela é a coluna ao lado do gráfico e acompanha a altura dele. A grade só tem coluna lateral no alto da página. A alternativa, não escolhida, era a grade aceitar uma coluna lateral por linha.
2. **O par do Panorama muda poucos pixels ao ser organizado.** No padrão de hoje o apoio tem no mínimo 320 px e o principal cede a diferença. A grade reparte 1/3 e 2/3, com a mesma calha de 24 px (`grid.gap`). Quem nunca organizou continua com `PanoramaSplit`; no modo e com arranjo próprio vale a grade.
3. **As sub-abas não mudam de ordem.** Boletim Focus e Indicadores, Tesouro e Fluxo B3 ficam como estão: T2 fala das abas da página.
4. **Escolher em "Brasil no exterior" com arranjo próprio** rola até as velas, onde estiverem; com elas ocultas, não rola. No padrão continua indo ao alto.

### 1E · Explorar, Independência e Imposto de Renda: como ficou

- **Explorar:** só Comparador e Alertas de preço têm blocos. Em Buscar ativos e Fundos imobiliários, a busca, os filtros e a lista são uma coisa só: ali se organizam apenas as abas. Sem aba na URL, a tela abre na primeira da pessoa; um código sem aba continua sendo uma busca. Um alerta que já chega preenchido mostra o formulário oculto naquela visita.
- **Independência:** a resposta, os avisos e os indicadores (`fire.kpis`) ficam no alto. Os blocos são Caminhos, "Parâmetros e projeção", "Resultado, renda e composição" e o Magic Number. A linha que separa as seções acompanha o bloco.
- **Imposto de Renda:** `sequence` de D2 não existe no núcleo. Os três passos ficam num bloco só, "Passos da declaração", em largura total e sem "Ocultar". Mover esse bloco dá os mesmos arranjos que mover os outros três. A seção, o mês e os itens conferidos ficam no estado da página, fora dos blocos. Num arranjo próprio, o aviso de valores ocultos vai para o topo.

Decisões do titular (01/01/2027):

1. **Independência: manter os quatro blocos.** Separar em cinco ("Parâmetros", "Projeção", "Resultado", "Renda", "Composição") mudaria o padrão ou pediria mais do núcleo: os blocos de hoje têm 24 px entre si, também empilhados, e "Resultado" e "Renda" dividem uma coluna ao lado de "Composição". `CntArrangeGrid` tem um respiro só por tela (aqui há 24 e 32), e uma coluna com dois blocos não cabe em linhas.
2. **Imposto de Renda: o bloco dos passos mantém a alça.** Os passos, dentro dele, não têm alça nem ação. `BlockSpec.movable` não entra no núcleo.

### 1F · Travessia e Pendências: inventário e decisões

| Superfície | Blocos (`id`) e larguras | Fixo |
|---|---|---|
| `travessia.abas` | `linha`, `topos`, `renda`, `habitos`, `retrospectiva` | não se ocultam |
| `travessia.linha` | `chart` (inteira) | marcos, cauda |
| `travessia.topos` | nenhum | as duas coleções, cauda |
| `travessia.renda` | `stairs` (1/2, 2/3, inteira; 900 px), `snowball` (1/3, 1/2, inteira; 480 px) | frase de abertura e "Editar degraus" |
| `travessia.habitos` | `constancy` (1/2, 2/3, inteira; 528 px), `closing` (todas; 320 px), `streaks` (1/3, 1/2, inteira; 320 px; começa na lateral) | nada |
| `travessia.retrospectiva` | `stage` (inteira): o palco e o índice dele | ano e "Compartilhar"; marcos, cauda |
| `pendencias` | `review` (1/2, 2/3, inteira; 600 px), `updates` (1/3, 1/2, inteira; 320 px; começa na lateral), `history` (inteira) | frase de abertura |

O alto da Travessia (resumo, nota da IA e próximos passos) é comum às cinco abas e fica fixo. Reordenar as abas não troca a que está aberta: a nova primeira vale na próxima abertura sem `?tab=`. Com o gráfico da Linha oculto, a lista ignora o filtro, que só se troca nele.

Decisões:

1. **Topos fica como cauda** (titular, 01/01/2027; D2). "Em travessia" e "Topos superados" têm uma peça por compra, sem teto, e são montadas conforme a rolagem. Em `CntArrangeBlocks` seriam montadas inteiras. A alternativa, não escolhida, era o quadro aceitar blocos em sliver.
2. **Só a coluna lateral à vista: resolvido no PR 198.** Com todos os blocos da área principal ocultos, os da lateral ocupam a largura toda (D5).
3. **Toque longo com o dedo parado: resolvido no PR 198.** Em tela curta, a rolagem não alcança o dedo quando os blocos encolhem, e o quadro escolhia outra posição (Renda, 390 px, "Bola de neve"). Agora a posição só é escolhida depois do primeiro movimento.

### 1G · Navegação

O que a trilha definiu está em D16.

## Onda 2 · Fecho (sozinha)

1. **Conta:** seção "Organização das telas" em Conta e preferências: lista das telas com arranjo próprio em cada forma, "Restaurar" por tela e "Restaurar tudo". Mesma seção no celular a partir de "Mais".
2. **Primeira vez:** uma dica única no botão "Organizar", na primeira tela aberta depois da atualização, pelo mecanismo `CntMoment`. Sem modal. No celular não há botão: definir ali onde a dica aparece.
3. **Medição:** perfil de quadros do arraste na Visão geral, no Mercado e no Raio-X, em Chrome, Android e iOS. Registrar em `validacao.md`. Chrome medido em 01/01/2027: a abertura não mudou em relação à versão anterior à Onda 0. `lazy` fica só na Análise de Proventos, porque nas outras telas quebra testes existentes; a Visão geral merece uma mudança própria. Faltam Android e iOS.
4. **Documentos:** `AGENTS.md` (Visões: "a visão não esconde dado; a pessoa pode"), `.agents/rules/03` e `07`, `docs/design-system/padroes.md` (1.1: larguras escolhidas; 5: linha do arraste; 6: alternativa ao arraste), `docs/design-system/componentes.md`, `openspec/flutter-overrides.md` (ordens registradas passam a ser "padrão").
5. **Limpeza:** remover `body`/`aside` de `CntPageScaffold` se nenhuma tela usar; remover `rows`, `isChart`, `isStrip` se sobrarem.
6. `openspec validate organizar-telas --strict` e arquivamento.
7. **Saída no roteador:** com rascunho alterado, o voltar do navegador e os links dentro da página perguntam antes de sair, com a mesma confirmação de D8.
8. **Saída da conta:** avaliar se "Sair" pergunta antes quando há rascunho alterado, na tela ou no painel. Hoje ele é descartado sem pergunta, porque o aviso chega com a sessão já terminada.

### Como ficou a Onda 2

Decisões do titular em 01/01/2027, além das que estão em cada trilha.

1. **Conta.** A seção fica no fim de "Preferências", em "Minha conta", que no celular também se abre por "Mais". Só existe para quem tem algo organizado. Cada tela é uma linha por forma, com "Restaurar": abas, indicadores, colunas e as duas visões dela voltam juntos. O menu tem uma linha própria. "Restaurar" e "Restaurar tudo" pedem confirmação, porque não há "Desfazer" ali. Um arranjo de tela que este app não conhece só sai com "Restaurar tudo".
2. **Dica única** (`ArrangeTipCubit`, no registro de `CntMoment`, uma vez por aparelho). A partir de 768 px, um balão no ícone "Organizar": "Mude a ordem dos blocos desta tela, ou oculte o que não usa." Não tira o foco e fecha ao tocar fora, com `Esc` ou ao entrar no modo. Abaixo de 768 px, em aparelho de toque, uma linha discreta acima do primeiro bloco: "Segure o título para organizar". Ela fica acima, e não dentro do bloco, porque o toque longo vale só nos 44 px do alto dele. Conta como vista ao chegar à tela e some ao trocar de tela ou ao entrar no modo. Quem já organizou alguma tela não vê a dica.
3. **Limpeza.** `aside` e `after` saíram de `CntPageScaffold`: nenhuma tela os usava. `body` fica, porque Explorar, Bússola, Travessia e Extrato o usam. `rows` já não existia. `isChart` e `isStrip` ficam: a Visão geral depende deles.
4. **Saída no roteador.** `lib/app/router/arrange_exit.dart` é o `redirect` do `GoRouter`. Fora do modo responde na hora, e a navegação continua síncrona. Trocar só a consulta da mesma tela (`?tab=`) não pergunta. `leaveTo` pergunta antes de fechar as camadas abertas.
5. **Sair da conta.** Coube no botão: com rascunho alterado, "Sair da conta Google" faz a pergunta de D8 antes de encerrar a sessão.

Pergunta aberta:

1. **Título de grupo cortado na Tabela.** Um grupo com uma coluna estreita só, como "Fundamentos" sobre uma coluna de 64 px, corta o título. Pelo cálculo das larguras, acontece também no padrão, com o Raio-X ao lado e janela de cerca de 1456 a 1524 px. Corrigir muda o que vê quem nunca organizou, por isso ficou como está. Opções: (a) o título usa o espaço livre à direita, quando houver; (b) a coluna sozinha no grupo tem a largura do título, e a Tabela mostra menos colunas em algumas janelas; (c) título curto ("Fund."), só quando não couber. Recomendação: (a), que não muda nenhuma coluna de lugar.

## Retorno

Cada onda é um PR revertível. Reverter a Onda 0 exige reverter antes as trilhas já integradas. O campo `layout` no perfil é ignorado por versões sem o recurso, e as regras da API continuam aceitando-o.

## Validação

Aceite comum de toda onda:

- `flutter analyze` sem erro nem aviso; `flutter test --exclude-tags integration` verde; imagens de referência.
- `tool/architecture/check.cjs`, `tool/design/literals_check.cjs` (inventário não cresce), `catalog_check`, `material_check`, `widget_tokens`, `tool/contracts/check.cjs`.
- Cada `#### Scenario:` dos deltas com teste ou item de roteiro manual.
- Padrão idêntico: nenhuma imagem de referência de tela regenerada (regra geral 1).
- Teclado: o roteiro de D11 feito à mão na tela da onda. Leitor de tela: TalkBack e VoiceOver na Onda 0 e na Onda 2.
- Troca de titular: conta A organiza, sai, conta B entra e vê o padrão; A volta e vê o arranjo.
- Reabertura: arranjo presente ao reabrir o app, com e sem rede.
