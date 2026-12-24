# Design System do Comprei no Topo · Proposta de evolução

[Prévia dos componentes](componentes.html) · [Jornadas](comparativo.html) · [Auditoria responsiva](auditoria-responsiva.md) · [Aceite](specs/shell-and-design-system/spec.md)

## Decisão recomendada

Manter o tema próprio do Flutter, seus componentes Cnt, IBM Plex Sans, Lucide, grafite e papel quente. Incorporar as convenções de **tabelas, revelação de detalhes e estados vazios do IBM Carbon** como referência de experiência. Validar a implementação real no Widgetbook já instalado. A primeira onda não requer novo pacote de UI, serviço pago ou migração de identidade.

O ganho esperado é reduzir decisões repetidas entre telas. Hoje a mesma métrica pode mudar de significado com a largura, a mesma espera pode aparecer como zero e dois caminhos de apresentação podem anunciar o resultado de uma operação. Uma nova paleta não resolve esses três problemas.

## Opções de mercado

Critérios de decisão, em ordem de importância, são preservar uma experiência consistente entre Flutter web e nativo, resolver os achados observados, reutilizar o código existente, manter acessibilidade e reduzir custo contínuo. Esforço relativo estimado pela superfície a modificar, sem prova de integração dos candidatos.

| Opção e fonte | Disponibilidade | Onde agrega valor | Custo e decisão |
|---|---|---|---|
| [Material UI oficial do Flutter](https://pub.dev/packages/material_ui) | BSD-3-Clause. O lock local indica 1.14.0. | Fundamentos de tema, foco, campos, botões, navegação e acessibilidade. | Baixo. Já é a fundação. Manter o acabamento Cnt e evitar controles genéricos proibidos no projeto. |
| [IBM Carbon](https://github.com/carbon-design-system/carbon/blob/main/LICENSE) | Código do repositório sob Apache-2.0. Avaliar separadamente ativos e marcas. | [Tabela](https://www.carbondesignsystem.com/building-blocks/core/components/data-table/guidelines) com controles agrupados, ordenação e detalhe progressivo. [Estados vazios](https://www.carbondesignsystem.com/building-blocks/core/patterns/empty-states) por causa e recuperação contextual. | Baixo a médio para aplicar os padrões em Flutter. Prioridade externa mais alta. Não pressupor um pacote oficial Flutter nem importar CSS ou componentes web. |
| [Forui](https://pub.dev/packages/forui) | MIT e Open Font License conforme pacote. | Candidato Flutter para experimentar seletores, listas e formulários minimalistas. | Médio em piloto, alto como substituição. Exigiria mapear estilos, foco, escala, densidade e overlays. Reservar para lacuna concreta. |
| [shadcn_ui para Flutter](https://pub.dev/packages/shadcn_ui/license) | Port comunitário MIT, distinto da biblioteca React. | Referência para composição de campos e painéis. | Médio em piloto, alto se adotado globalmente. Verificar compatibilidade com Material UI, atalhos e temas locais antes de adicionar. |
| [Widgetbook](https://pub.dev/packages/widgetbook/license) | Pacote local MIT, 3.25.0 no lock. | Catálogo de widgets reais, estados difíceis de reproduzir e inspeção isolada. | Baixo. Já presente. Esta proposta dispensa contratação de serviços de nuvem. |

Licença aberta não elimina o custo de integração. Ao distribuir código de terceiros, registrar versão, licença e avisos aplicáveis. A proposta utiliza orientações públicas como referência, sem incorporar código ou ativos desses candidatos.

**Gráficos merecem uma revisão separada.** O pubspec declara [Syncfusion Charts](https://pub.dev/packages/syncfusion_flutter_charts/license), que exige licença Community ou comercial. Não assumir elegibilidade gratuita. A busca por importações diretas identificou [fl_chart](https://pub.dev/packages/fl_chart/license), MIT, em cnt_analytical_charts.dart e dados_de_mercado_widgets.dart, e nenhuma importação direta de syncfusion_flutter_charts em lib ou test. A diretriz local ainda cita Syncfusion. Verificar uso indireto, builds, contrato e licença antes de qualquer remoção. Manter o gráfico de mercado separado desta decisão.

## Inventário reproduzível

Leitura estática local. Foram considerados 170 arquivos Dart de lib após excluir finais .g.dart, .freezed.dart e .config.dart. Os números abaixo contam expressões de construção ou chamada em lib/features, inclusive construtores nomeados e genéricos, após descartar linhas iniciadas por comentário simples. São indícios de alcance, sem medir frequência de uso, duplicação real ou defeitos. Para repetir, buscar o nome delimitado por palavra, parâmetros genéricos e construtor nomeado opcionais, seguidos de abertura de parêntese. Os arquivos em lib/core e lib/widgetbook não entram nas contagens de adoção por funcionalidade.

| Família | Construções / arquivos | Avaliação e decisão |
|---|---|---|
| CntMaskedValue | 60 / 8 | Ponto principal para privacidade. Manter compatibilidade e introduzir classificação explícita para novas métricas. |
| PrivacyMaskText | 0 / 0 | Existe em core. Confirmar usos fora das funcionalidades, testes e consumidores antes de descontinuar. AppTypography.mono já usa o estilo tabular. O nome legado sozinho não indica uso de fonte monoespaçada. |
| CntPressable | 54 / 20 | Reutilizar resposta ao toque, movimento reduzido e hover. Acrescentar casos de foco por teclado e semântica por tipo de controle. |
| CntFieldWell e TextField | 44 / 4 e 24 / 10 | Separar contêiner visual de campo editável. Verificar rótulo, unidade, ajuda, erro e teclado. Ocorrências não são necessariamente campos concorrentes. |
| CntSectionCard | 44 / 15 | Preservar a superfície. Se título e ações competirem, quebrar ações em outra linha antes de truncar a unidade. |
| CntSegmentedTabs e CntUnderlineTabs | 23 / 12 e 5 / 5 | Segmentos para alternativas do mesmo dado. Abas para destinos com conteúdo próprio. Tornar seleção e continuação perceptíveis. |
| CntFilterBar e CntFilterChip | 5 / 4 e 15 / 4 | Integrar busca, filtros em vigor e limpeza. Manter lista paginada e preservar contexto na volta. |
| CntListSkeleton, CntEmptyPortfolioState e CntStatusText | 18 / 13, 2 / 2 e 1 / 1 | Padronizar a decisão de estado fora da apresentação. Um skeleton não deve coexistir com mensagem final de zero resultados. |
| FilledButton, OutlinedButton, TextButton e IconButton | 21 / 14, 44 / 17, 2 / 2 e 13 / 6 | Manter controles tematizados. Centralizar o comportamento assíncrono quando há gravação. Não encapsular todo botão estático. |
| showModalBottomSheet e showCntRightDrawer | 8 / 6 e 3 / 3 | Uma política de foco, fechamento, teclado e recuperação, mantendo superfícies diferentes por largura. |
| SnackBar | 5 / 4 | Auditar mensagens locais quando existe listener global. Uma confirmação por tentativa. |
| TextStyle | 131 / 9 | Começar por security_raiox_pane (38), dividends_ledger_page (28) e overview_sections (28). São 94 chamadas, cerca de 72% do conjunto. Classificar exceções antes de migrar. |
| AlertDialog, SegmentedButton e FilterChip genéricos | 0 em features | Preservar a disciplina atual. Não trocar componentes Cnt por equivalentes padrão em massa. |

## Contrato de componentes proposto

Nomes novos abaixo são propostas de API. O controlador da funcionalidade continua responsável pela verdade do dado, permissões e persistência. O componente recebe o estado já classificado. Não delegar ao widget a inferência do significado de zero, erro remoto ou sucesso.

### DS01 · Valor financeiro e resumo

- **Base** — CntMaskedValue, PrivacyMaskText, formatos pt-BR e CntTheme.tabular. Propor CntMetricValue como entrada única para novos usos. Construir os resumos com CntSectionCard.
- **Entradas** — valor e unidade, período ou base, disponibilidade, natureza pública ou pessoal, instante da observação quando aplicável e rótulo semântico. Exigir a natureza, sem assumir que todo percentual seja público.
- **Saídas** — ausente vira “Indisponível”, aguardando vira “Atualizando…”, zero confirmado mantém unidade e sinal neutro. Negativos suportados preservam sinal. Dados antigos mantêm horário e aviso. Sem horário confiável, dizer que está indisponível. A máscara prevalece sobre valor pessoal, cor direcional, dica, texto alternativo e anúncio. Cotações públicas podem permanecer.
- **Layout** — alinhar números à direita em tabela e usar algarismos tabulares. Separar rótulo e valor em duas linhas quando necessário. Crescer o cartão antes de truncar. Não reduzir a escala solicitada. Usar V01, V02, V05, V06 e V10 como regressões.

### DS02 · Tabelas, cartões e filtros

- **Base** — CntFilterBar, CntPagedList, CntPager e CntDensityListRow. Compor uma definição de coluna com identificador, título, explicação, unidade, valor de ordenação e apresentação de DS01. Tabela e cartão consomem a mesma definição.
- **Desktop** — uma barra por conjunto com pesquisa, filtros, limpeza e ação principal. Indicar coluna e direção da ordenação visualmente e via semântica. Ações secundárias no detalhe da linha.
- **Móvel** — mostrar identificação, métrica usada na ordenação e ação contextual. As demais colunas entram no detalhe sem mudar o conjunto. Ausentes vão ao fim em ambas as direções. Ordenar pelo valor numérico, jamais pela cadeia formatada. Desempatar por identificador estável.
- **Contexto** — alteração explícita de filtro volta à primeira página. Abrir e fechar detalhe preserva busca, ordenação, filtros, classe e item de referência. Se a linha sumir, devolver foco ao título da lista com aviso. Confirmar com V05, V09 e V10.

### DS03 · Carregamento e recuperação

| Estado de entrada | Conteúdo | Ação |
|---|---|---|
| Primeira leitura | Esqueleto da estrutura e anúncio único | Aguardar |
| Sucesso sem histórico | Orientação de primeiro registro | Registrar ou importar |
| Consulta com filtro sem correspondência | Filtros visíveis e zero resultados | Limpar filtros |
| Atualização com dado válido da mesma conta e recorte | Dado anterior e progresso discreto | Preservar navegação |
| Falha sem dado | Mensagem no lugar do conteúdo | Tentar novamente |
| Falha com dado anterior | Aviso e última leitura conhecida | Atualizar |
| Conteúdo bloqueado por permissão | Explicar indisponibilidade sem expor dados | Voltar |

Aplicar com os componentes existentes e um resolvedor compartilhado. Nunca reutilizar dados de outra conta ou de outro filtro sob o título atual. V15 exige estado inicial utilizável, falha local recuperável e cobertura de integração da montagem do painel. Um componente de erro sozinho não elimina a causa do cinza.

### DS04 · Seleção, foco e navegação

CntSegmentedTabs em cnt_primitives.dart:462–534 usa c.card sobre c.elevated, peso semelhante, mudança de cor e rótulo de uma linha. O contraste entre os fundos grafite é de 1,14:1. Adicionar contorno ou marca inequívoca e Semantics(selected: ...). Para alternativas exclusivas, usar setas com foco visível, Enter/Espaço onde fizer sentido e seleção anunciada uma vez. Se o texto não couber, oferecer seletor ou lista com o rótulo completo. Em CntUnderlineTabs revelar a aba ativa e oferecer índice quando houver abas ocultas. Preservar redução de movimento e alvo de toque.

### DS05 · Formulário, botão e resposta

- CntFieldWell envolve o campo com rótulo persistente, exemplo, unidade e erro associado. Exibir custo separado de preço e validar a entrada local antes de enviar. Não redefinir o cursor ao formatar. Testar vírgula decimal e colagem em pt-BR.
- Para operações, propor CntSubmitAction com revisão, pendente, rejeitada, indeterminada e confirmada. O componente não decide persistência. Bloquear reenvio pendente, conservar o rascunho em rejeição e apresentar conferência do extrato em caso de incerteza.
- CntTheme em cnt_theme.dart:862–888 configura mínimo visual de 40 × 40 para FilledButton e OutlinedButton. O contrato define toque de 44 × 44. Medir a área interativa real, inclusive em densidade compacta. O estilo sozinho não prova alvo insuficiente.
- Fechar, cancelar e desfazer têm efeitos diferentes. Manter uma única confirmação por operação, com desfazer associado ao registro correto. Cobrir V03, V04 e V15.

### DS06 · Painéis e gráficos

Usar showCntRightDrawer e CntBottomSheetContainer com título, fechar, conteúdo rolável, ação visível, área segura e retorno ao foco de origem. Em desktop, largura de referência de 460. Em móvel, garantir saída por toque e rolagem com teclado. Evitar abrir duas camadas concorrentes. No gráfico, oferecer resumo, tabela equivalente, legenda distinguível além da cor, unidade e período. Separar cotação corrente de vela selecionada. Quando privado, cobrir eixos, valores flutuantes, resumo, tabela e semântica. Não recriar a série ao mudar somente a seleção.

## Tokens, documentação e governança

- Fonte de verdade em openspec/contracts/design-tokens.json v3.0.0. Manter base de espaçamento 4, raios existentes, grafite, papel, superfícies planas e IBM Plex Sans. Usar papel semântico como textSecondary, primary, primaryButtonBg e focus. Não criar nova cor local para cada exceção.
- O shell muda em 768 e 1200, com faixa ampla em 1441. Os cortes 680 e 1040 da visão geral são da área de conteúdo. Separar esses dois conceitos na documentação e conferir nos dois lados dos limites. Uma linha compacta de 36 não autoriza diminuir o alvo de toque de 44.
- Corrigir em revisão própria as divergências entre os nomes antigos no propósito de shell-and-design-system e os temas vigentes. A lista de abas da seção 6 de AGENTS.md difere de app_destination.dart. A proposta preserva a barra observada com Início, Ativos, Proventos, Mercado e Mais. Não alterar rotas ao reconciliar documentação.
- O catálogo real está em lib/widgetbook/main.dart. Já tem quatro temas, Mobile 390, Desktop 1200, escala de texto, semântica e exemplos de seções. Acrescentar casos isolados para os seis contratos, larguras 320, 432, 768 e 1440 e passos exatos 100, 115, 130, 150 e 200%. O controle atual com quatro divisões entre 1 e 2 não reproduz todos esses passos.
- Critério para promover uma variação a componente compartilhado — uso comprovado em duas jornadas ou invariante crítico como privacidade. Registrar finalidade, contraindicações, entradas, estados, teclado, teste, responsável e exemplo de migração. Manter componentes específicos de uma única regra na funcionalidade.
- Fluxo sugerido — design revisa hierarquia e texto, engenharia mantém contrato e adaptadores, QA valida catálogo e jornada real. Uma alteração de token inclui diff do contrato, verificação de contraste e amostra dos dois temas. Deprecar APIs antigas só após localizar todos os consumidores e garantir testes equivalentes.

## Sequência e critério de investimento

1. **Piloto em Explorar** — DS01–03 com amostra congelada incluindo negativo válido, zero, ausência e carregamento. Comparar tabela e cartão. Aprovar quando valor, posição na ordenação e anúncio coincidirem. Tratar a falha de Importar em paralelo, sem aguardar a revisão estética.
2. **Fluxos de escrita** — DS05–06 na venda e transferência. Cobrir reentrada, tentativa incerta e restauração de foco. Nenhum sucesso antecipado e nenhum envio duplicado.
3. **Expansão** — DS04 e DS01 no resumo, detalhe, proventos e risco. Migrar estilos locais por função e manter exceções justificadas. Registrar quantos usos ainda dependem de formatação ou semântica duplicada.
4. **Reabrir decisão de biblioteca somente com lacuna observada** — comparar uma única alternativa com Cnt na mesma tarefa, usando os mesmos dados, quatro temas, teclado, web e dispositivos. Medir tempo de implementação, dependências novas, tamanho do build, regressões e necessidade de adaptadores. Rejeitar se exigir um segundo tema global ou reduzir cobertura. Não há estimativa de economia antes do piloto.

## Validação desta proposta

14 testes existentes do catálogo, toque, busca e máscara passaram. A prévia HTML usa cores extraídas do contrato e dados ilustrativos, sem dependência externa. Foram exercitadas 200 combinações lógicas de indicador, consulta, envio e máscara em Node com DOM simulado, mais a alternância de base e recuperação. Não é validação de renderização Flutter nem de leitor de tela. Nenhum candidato externo foi instalado ou integrado.

## Consolidação da fase 2 (2026-12-23)

A identidade de produção continua Grafite sóbrio / Papel quente (mais variantes de alto contraste), IBM Plex Sans tabular, Lucide, chrome e superfícies do contrato v3.0.0. Carbon é referência de interação, não uma dependência Flutter. A navegação real segue `AppDestination`: Início, Ativos, Proventos, Mercado e Mais; não foram alteradas rotas, grupos ou permissões. Shell: 768/1200 dp; cortes de conteúdo: 680/1040 dp. A escala de 100–200% é selecionável em passos de 5% no catálogo, inclusive os pontos contratuais 100/115/130/150/200.

| Grupo | História real do catálogo | Estados e orientação |
| --- | --- | --- |
| Tokens e tipografia | Foundations / Tokens e tipografia | Canvas, Card, Chrome, CTA, hierarquia e número tabular; alternar as quatro paletas. |
| Botões e seleção | Design System financeiro / Seleção, foco e botões; Densidade compacta | Primário, secundário, desabilitado, segmentos, abas e chip; Tab/setas/Enter. Contorno ativo e foco sem reduzir alvo. |
| Formulários e feedback | Design System financeiro / Formulário e feedback | CntFieldWell com preço, unidade, validação, erro e foco; CntStatusText e CntQueryPanel com falha de refresh. Sem gravação. |
| Tabelas e cards | Explorar Ativos – Piloto; Busca e filtros; Primitives | Ordenação estável, dados ausentes no fim, N/D, paginação, rascunho de filtros, recuperação da busca e cards equivalentes. |
| KPIs e privacidade | Design System financeiro / Valores financeiros e privacidade; Valores protegidos | CntMaskedValue anuncia valor protegido e usa cor neutra; indicador público distingue negativo, zero e ausência. |
| Gráficos | Charts / Patrimônio e alocação | Série e donut com dados fictícios; não alterar biblioteca nesta fase. |
| Navegação | Shell / Chrome e conteúdo; Accessibility | Logo, chrome e navegação existentes; usar seleção acessível e as larguras dos addons. |
| Painéis | Overlays / Drawer de conteúdo | Abrir drawer com fixture; fechamento e teclado devem ser repetidos na jornada completa. |
| Carregamento | Skeletons / cinco superfícies | 07 Feedback → Skeletons. Carregando e Conteúdo, pausa e redução de movimento. |

Revisão de dependências no lock local: `material_ui 1.14.0`, `widgetbook 3.25.0`, `google_fonts 9.0.0`, `fl_chart 1.3.2`, `syncfusion_flutter_charts 36.1.28`. Importações diretas de `fl_chart` em `cnt_analytical_charts.dart` e `dados_de_mercado_widgets.dart`; nenhuma direta de Syncfusion em lib/test. Syncfusion permanece no lock por contrato e licenciamento Community/comercial a verificar; não assumir elegibilidade. `PrivacyMaskText` ainda tem dois consumidores na página `foundation_overview_page.dart`, portanto não foi removido. IBM Plex Sans (pesos 300–700) e Mono Regular agora são fontes locais declaradas em `pubspec.yaml`, provenientes do repositório oficial IBM/plex, com licença SIL OFL 1.1 em `assets/fonts/LICENSE.txt`. `CntTheme` referencia as famílias diretamente, sem callbacks de download em builds. Mantém tabularFigures e permite auditar estilos locais nas próximas migrações. TradingView local continua separado. Não incorporar Carbon web ou trocar biblioteca sem lacuna funcional demonstrada. As licenças e fontes da tabela anterior seguem como referências; nenhuma dependência foi adicionada ou removida; a licença das novas fontes locais acompanha os arquivos.

## Biblioteca atual do Widgetbook

A [matriz do item 2.2](../archive/2026-12-23-ux-phase-2-design-system/evidence.md#biblioteca-do-roadmap-22) substitui a organização inicial do catálogo. As telas históricas ficam em modo separado. As cinco variantes de CntAreaSkeleton são oficiais.

## Consolidação da fase 2

[Revisão dos oito grupos e roteiro dos doze gráficos](../archive/2026-12-23-ux-phase-2-design-system/carbon.md). Nos gráficos cartesianos, conferir seleção por ponto, lista de dados e ampliação em séries longas. A matriz usa dados de demonstração.

## Raios e cabeçalhos

CntRadius publica 6, 8, 10, 14 e 18 dp por função. A linha de títulos ordenáveis usa botões retangulares que preenchem as colunas, inclusive na seleção e no foco.

## Fase 3 · Superfícies e cabeçalhos

O seletor segmentado e a barra temporal compartilham a superfície do card. Usar branco no claro e #1C1D24 no escuro. O destaque de seleção permanece local. A camada elevada usa #F8F8FB e #20212A respectivamente. O fundo de página preserva o tom de papel e a escala de calor permanece independente.

Em Explorar, o botão de ordenação ocupa a célula, com 10 dp de respiro horizontal interno e altura mínima de 48 dp. Alinhar valores e cabeçalhos numéricos à direita. Na tabela CVM, aplicar margem externa de 12 dp e 24 dp entre colunas.
