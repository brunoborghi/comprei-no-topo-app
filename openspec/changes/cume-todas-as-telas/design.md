# Desenho da mudança

Este documento traz as decisões do planejador, o que foi descartado, os riscos e como as ondas rodam em paralelo. Os valores concretos por tela estão em [inventario/](inventario/README.md). O que depende do responsável está em [decisoes.md](decisoes.md).

## 1. Fontes e precedência

| Assunto | Vale |
|---|---|
| Valor de token | O código (`lib/core/theme`) e o contrato gerado dele |
| Composição, hierarquia e conteúdo das telas com prancha | A direção visual (Visão geral, Meus ativos, Tabela, Raio-X nas duas visões, Risco) |
| Composição das telas sem prancha | [telas.md](../archive/2026-12-28-ds-cume/telas.md) e `docs/design-system/padroes.md` |
| O que nenhuma referência define | Pergunta em [decisoes.md](decisoes.md). Nenhuma medida foi inventada |
| Onde a especificação e o código divergem | O código, quando ele segue uma decisão posterior registrada (`ds-cume`, `flutter-overrides.md`). O delta corrige a especificação, depois da confirmação do responsável |

## 2. Largura total

### 2.1 Decisões

**D-A. O teto sai por tela, e não de uma vez.** A onda 1 acrescenta a `CntPageScaffold` o parâmetro `fill`, com padrão `false`, que mantém o comportamento de hoje. Cada onda de área liga `fill: true` nas suas telas no mesmo PR em que as faz refluir. A onda de fechamento torna o comportamento o único, remove o parâmetro e o token `contentMax` e republica o contrato.

- Por quê: a onda 1 não muda nenhuma tela, como o pedido exige. Cada PR de área se reverte sozinho. O contrato `design-tokens.json` muda uma vez só, fora do trecho paralelo, e não vira ponto de conflito.
- Descartado: retirar o teto na onda 1. Toda tela mudaria em janelas acima de 1996 px antes de refluir, com gráficos em 7 para 1 e indicadores espalhados, e a reversão de uma área deixaria as outras tortas.

**D-B. O refluxo mede a área, e não a janela.** Entra `CntFlowGrid` em `lib/core/widgets`: quem usa declara a largura mínima do item (`minItemWidth`) e, se quiser, o máximo de colunas (`maxColumns`). A grade usa `LayoutBuilder`, calcula as colunas pela largura que recebeu, distribui a sobra por igual e usa `CntEqualHeightRow` por dentro, para as alturas de uma linha coincidirem.

- Por quê: a área útil muda 176 px quando a barra lateral recolhe e muda de novo quando um painel abre. Uma regra pela janela erra nesses casos. A 1920 com a barra aberta a área útil é 1604, menor que o teto de hoje.
- Descartado: uma faixa nova em `CntBreakpoint` acima de `wide` (1441). Pede um número que nenhuma referência dá e repete o erro de medir a janela. Fica como opção em [decisoes.md](decisoes.md), G-01.

**D-C. O andaime decide o lugar das seções.** `CntPageScaffold` ganha:

| Parâmetro | Papel |
|---|---|
| `fill` | Largura total. Padrão `false` até a onda de fechamento |
| `after` | Seções na largura toda, depois de `body` e `aside`. Resolve a faixa vazia abaixo da coluna lateral |
| `notice` | Lugar do aviso de conexão, no topo do conteúdo, acima de `lead` |
| Seções lado a lado | Um item de `body` pode ser um `CntFlowGrid`. O andaime não ganha regra própria de coluna |

A coluna lateral continua de 320 a 392. Com os blocos largos em `after`, ela só carrega cartões curtos.

**D-D. Gráfico não fica sozinho numa linha larga.** A altura dos gráficos não muda (`CntChartTheme`, 320 a partir de 720 de área). Onde a área passa de duas vezes a largura mínima do cartão, dois gráficos vizinhos dividem a linha, na ordem de leitura de hoje. Um degrau de altura a mais é pergunta (G-03).

**D-E. Prosa continua em 680.** Todo texto corrido passa por `CntReadingWidth`. As ondas conferem os lugares que hoje dependem do teto para não esticar: textos da IA (TM-32), Pendências, ajudas e avisos.

**D-F. Telas fora do andaime.** Meus ativos, Mercado, Panorama e Independência financeira não usam `CntPageScaffold`. Elas não são forçadas a adotá-lo: passam a ler a margem de `CntPageScaffold.marginFor` (hoje três delas usam 24 onde a regra pede 32) e refluem com `CntFlowGrid`. A Independência financeira troca de andaime só se o responsável aprovar (EX-19, Categoria A).

### 2.2 O que cada componente faz sem o teto

A tabela completa, com 22 componentes, está em [inventario/design-system.md](inventario/design-system.md), seção 4. Resumo do que muda no sistema:

| Componente | Mudança | Onda |
|---|---|---|
| `CntPageScaffold` | `fill`, `after`, `notice` | 1 |
| `CntFlowGrid` | Novo | 1 |
| `CntStatStrip`, `CntMetricGrid` | Máximo por item (`maxItemWidth`), alinhados à esquerda. Sem o parâmetro, valem como hoje. O número depende de G-02 | 1 |
| `CntSmallMultiples` | Até seis colunas quando couberem, com o mínimo de 208 que já existe | 1 |
| `CntDataGrid`, `CntHeatGrid`, `CntReturnsTable` | Nada: já esticam bem | — |
| `CntRecord`, `CntDataRow`, `CntKeyValue` | Nada no componente. A tela põe o grupo em colunas com `CntFlowGrid` | área |
| `showCntRightDrawer`, diálogos, folhas, vazios | Nada | — |

## 3. Estados

- **Sem conexão.** Entra `CntOfflineNotice`, um `CntNotice` de aviso com o que continua valendo, no lugar `notice` do andaime. O sinal vem das falhas de rede que o app já recebe (`NetworkFailure`), por um contrato em `lib/core/contracts` ligado em `lib/app`. Nenhum pacote novo. Limite conhecido: a queda só é percebida na consulta seguinte. A origem do sinal é a decisão G-06.
- **Dado antigo com a hora.** `PortfolioReadFailure` (`lib/shared/portfolio/portfolio_read_status.dart`) passa a aceitar `staleSince`. Cada onda informa a hora quando o estado a tem.
- **Valores ocultos.** A regra de `padroes.md` 2 é mostrar a estrutura com máscaras. Seis telas hoje trocam tudo por uma frase ou escondem o bloco. Como a máscara é Categoria A, a correção depende de G-04.
- **Ação acima de 4 s.** `CntActionBar` aceita a frase de espera e a mostra depois de 4 s.
- **Falha e vazio.** Cada lacuna está no inventário da área. Nenhuma pede componente novo, fora a segunda ação de `CntLoadFailure` (TM).

## 4. Execução em paralelo

O responsável planeja com o Fable e executa com o Opus. As ondas foram cortadas para isso.

### 4.1 Ordem

```
Onda 1  Fundamentos            (sozinha; tudo depende dela)
   │
   ├─ Onda 2  Visão geral e Pendências
   ├─ Onda 3  Meus ativos e Tabela
   ├─ Onda 4  Raio-X
   ├─ Onda 5  Registro e Produtos
   ├─ Onda 6  Proventos e Extrato
   ├─ Onda 7  Risco e metas
   ├─ Onda 8  Mercado
   ├─ Onda 9  Panorama de mercado
   ├─ Onda 10 Explorar
   ├─ Onda 11 Independência financeira
   ├─ Onda 12 Imposto de Renda
   ├─ Onda 13 Travessia
   ├─ Onda 14 Entrada e conta
   └─ Onda 15 Moldura, Arquivos, IA e Administração
   │
Onda 16 Fechamento             (sozinha; depois de todas)
```

As ondas 2 a 15 não dependem umas das outras. Cada uma é uma sessão do Opus, numa árvore de trabalho própria, com ramo `feat/cume-telas-<n>-<área>` a partir da `main` já com a onda 1, e um PR próprio.

### 4.2 Regras que tornam o paralelo seguro

1. **Uma onda, uma pasta.** A onda de área só escreve em `lib/features/<área>/presentation/**`, no seu arquivo de história em `lib/widgetbook/stories/screens/`, nos seus testes e nos arquivos nomeados na tabela de donos abaixo. Ela não escreve em `lib/core/**`, `lib/app/**`, `lib/shared/**`, `tool/**`, `docs/**` nem `openspec/contracts/**`.
2. **Faltou algo no sistema, a onda para.** Se a tela precisa de um componente ou parâmetro que a onda 1 não entregou, a onda registra em `tasks.md` ("Achados") e segue com o resto. O ajuste entra num PR pequeno de fundamentos, feito por uma sessão só, para duas ondas não mexerem no mesmo componente.
3. **A onda 1 prepara o terreno.** Ela cria um arquivo de história por área, já registrado no catálogo, e um arquivo de teste por área (`test/features/<área>/cume_<área>_test.dart`), já com o ajudante das seis larguras. As ondas de área só preenchem os seus.
4. **Testes compartilhados.** Num arquivo de teste usado por mais de uma área, a onda altera só os casos da sua área. Caso novo vai no arquivo próprio da onda. A lista está em 4.4.
5. **Inventário de literais.** `tool/design/literals-baseline.json` tem uma chave por arquivo. A onda roda `node tool/design/literals_check.cjs --update` depois de trazer a `main` e antes de pedir revisão. Quem integra por último refaz.
6. **Imagens de referência.** As versionadas são as do Linux do CI. No Windows, 83 diferem na suavização. A onda de área não cria imagem de componente (não cria componente). Se uma imagem mudar sem querer, é defeito. A onda 1 pega as imagens novas do artefato `golden-diff` do CI.
7. **Especificação.** Os deltas ficam nesta mudança e só entram em `openspec/specs` no arquivamento. Nenhuma onda edita `openspec/specs`.

### 4.3 Donos dos arquivos usados por mais de uma área

| Arquivo | Dono | Por quê |
|---|---|---|
| `lib/features/portfolio/presentation/widgets/allocation_goals_card.dart` | Onda 7 (Risco) | A Visão geral só o exibe |
| `lib/features/market_news/presentation/widgets/market_indices_and_news_row.dart` | Onda 2 (Visão geral) | Só a Visão geral o usa |
| `lib/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart` | Onda 15 | É de `ai_import_export`. O Panorama só o exibe |
| `lib/shared/portfolio/portfolio_read_status.dart` | Onda 1 | Serve Visão geral, Meus ativos, Extrato e Travessia |
| `lib/shared/portfolio/portfolio_filters.dart` | Onda 1, se mudar | Serve Meus ativos e Mercado |
| `lib/core/copy/cnt_terms.dart`, `lib/core/utils/cnt_format.dart` | Onda 1 | Termos e formatos novos são definidos antes das telas |
| `lib/widgetbook/loading_page_preview.dart` | Onda 1 | Prévia comum de carregamento |
| `lib/core/widgets/app_shell*.dart` | Onda 15, só com a decisão M-01 | Categoria A |

### 4.4 Testes usados por mais de uma área

`test/features/ux_honest_states_test.dart`, `test/features/privacy/personal_figures_mask_test.dart`, `test/features/ux_market_planning_wave_test.dart`, `test/features/ux_income_risk_wave_test.dart`, `test/features/portfolio_assets_dividends_depth_test.dart`, `test/features/explore_fire_tax_product_test.dart`, `test/features/layout/news_selic_raiox_drawer_test.dart`, `test/core/copy/displayed_copy_test.dart`, `test/core/widgets/loading_layouts_test.dart` e `test/features/portfolio/wealth_daily/wealth_daily_overview_test.dart`.

Vale a regra 4: cada onda mexe só nos casos da sua tela. O conflito que sobrar é de linhas vizinhas e se resolve ao trazer a `main`.

### 4.5 Como iniciar uma onda

Texto para a sessão do Opus, trocando `<n>` e o nome:

> Execute a onda `<n>` de `openspec/changes/cume-todas-as-telas/tasks.md`. Leia antes `proposal.md`, `design.md` (seções 2 a 4), `decisoes.md` e o inventário da área em `inventario/`. Trabalhe numa árvore de trabalho própria, no ramo `feat/cume-telas-<n>-<área>`, a partir da `main`. Siga as regras de 4.2: não escreva fora da pasta da área. Tarefa marcada "depende de" uma decisão sem resposta fica de fora. Termine com `flutter analyze`, `flutter test`, os verificadores de `tool/design` e de `tool/architecture`, e abra um PR com a lista de requisitos cumpridos, as tarefas deixadas de fora e as capturas em 1440, 1920 e 2560.

## 5. Conferência

- **Montagem em seis larguras.** `test/support/cume_widths.dart` (onda 1) traz as larguras 390, 768, 1200, 1440, 1920 e 2560 e três conferências: nenhum estouro de `RenderFlex`; o conteúdo vai da margem esquerda à direita da área útil; nenhum texto corrido passa de `readingMax`. Cada tela é montada nos dois temas, com e sem valores ocultos.
- **Texto ampliado em tela larga.** 1920 a 150% e 2560 a 200%, que hoje ninguém confere (VG-09).
- **Imagem de tela inteira.** Não entra por padrão: muda a cada ajuste e o CI não tolera um pixel. É a decisão G-05.
- **Catálogo.** O seletor de largura ganha 1920 e 2560. A história de cada tela mostra a página real com `catalog_fixtures.dart`, nos estados populado, carregando, vazio, falha, dado antigo, valores ocultos e sem conexão.
- **Capturas no PR.** Cada onda anexa 1440, 1920 e 2560 nos dois temas, para a revisão do responsável.

## 6. Riscos

| Risco | Onde | Como reduzir |
|---|---|---|
| A onda 1 muda componentes usados por todas as telas | `CntPageScaffold`, `CntStatStrip`, `CntMetricGrid`, `CntSmallMultiples`, `CntDataGrid` | Todo parâmetro novo tem padrão que mantém o comportamento. As imagens de referência dos componentes não mudam, só ganham variantes. O PR da onda 1 prova que nenhuma tela mudou: os testes de tela passam sem alteração |
| Refluxo remonta bloco com estado | Visão geral, Risco, Travessia | Chave estável por bloco. Teste que redimensiona de 1440 para 2560 e confere que período escolhido, rolagem e entrada única dos grafismos se mantêm |
| Mercado: `iframe`, temporizador e Categoria A | Onda 8 | Onda separada do Panorama. Roda do mouse e tela cheia (ME D4, D5) ficam fora se não houver resposta. Se o andaime passar a envolver as velas, conferir que o `SliverList` não as recria ao rolar |
| Imposto de Renda: painéis com rascunho, e EX-40 toca o bloc | Onda 12 | EX-40 é a única tarefa fora de `presentation/pages`. Vai num commit próprio, com teste de bloc |
| Categoria A alterada sem querer | Todas | Cada inventário marca a superfície protegida. A revisão do PR confere a lista de 4.3 e os testes de visão, Tabela, abas e máscara, que não podem mudar sem decisão |
| Decisões sem resposta travam ondas | Ver [decisoes.md](decisoes.md) | Toda tarefa que depende de decisão está marcada. A onda entrega o resto e a tarefa volta num PR curto |
| Conflito com `patrimonio-diario` e `pendencias-da-carteira` | Onda 2 | Começa depois que as duas entrarem na `main` (decidido em 29/12/2026) |
| Quedas de quadro com mais colunas na tela | Visão geral em 2560 | Medir quadros na Web em 2560 antes e depois, nas cinco telas principais, como na `ds-cume` |
| Imagens do Windows diferem das do CI | Onda 1 | Versionar as do artefato `golden-diff` |
| Contrato muda e quebra quem lê `contentMax` | Onda 16 | Só o tema, o catálogo e dois testes o leem. Versão maior do contrato |

## 7. Fora do escopo

- Campos que a API não entrega, cálculo novo (nota de risco de 0 a 100, tempo de recuperação) e qualquer mudança de contrato HTTP ou Firestore.
- Lógica em `build` encontrada no levantamento (projeção da Independência e Magic Number). É dívida de arquitetura, anotada no inventário, e pede mudança própria.
- Conferência em aparelho, TalkBack, VoiceOver e teste com pessoas.
- Largura do painel lateral acima de 960 e tamanho de diálogos.
