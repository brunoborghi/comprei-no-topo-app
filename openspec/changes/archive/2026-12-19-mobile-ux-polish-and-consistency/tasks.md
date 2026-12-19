# Tasks

## 1. Onda 0 — Revisão do Gate 1:1 e Contratos de Design

- [x] 1.1 Atualizar `AGENTS.md`, `.agents/rules/03-responsive-design-tokens.md`, `.agents/rules/06-charts-and-screen-parity.md`, `.agents/rules/08-ux-motion-logos-and-deeplinks.md` e `openspec/config.yaml` substituindo o gate de paridade visual 1:1 literal no mobile pelo modelo **Camada 1 (Contrato 1:1)** + **Camada 2 (UX Adaptativa por Dispositivo)**; verificar coerência revisando todas as ocorrências de `1:1` nas regras.
- [x] 1.2 Adicionar a escala tipográfica mobile formal (`mobilePx` / perfil `< 768px`) em `openspec/contracts/design-tokens.json` preservando `IBM Plex Sans` + `tabularFigures()` e validar JSON válido.

## 2. Onda A — Fundação Mobile (`CntSectionCard`, Tipografia e `SafeArea` Android)

- [x] 2.1 Refatorar `CntSectionCard` em `lib/core/widgets/cnt_primitives.dart` para empilhar título/subtítulo acima de `action` em viewports `< 768px` (mantendo linha horizontal em `>= 768px` com largura mínima protegida) e adicionar teste de widget em `360x800` validando ações largas e dinâmicas (`Resetar` / `Salvar notas`) sem colapso vertical.
- [x] 2.2 Atualizar `lib/core/theme/cnt_theme.dart` e `lib/core/theme/app_typography.dart` para consumir a escala tipográfica mobile responsiva (`body >= 14px`, `label >= 13px`, secundário `>= 12px`, `11px` restrito a eixos) e migrar os `fontSize:` inline `<= 12px` dos primitivos e telas críticas para `context.cntText`; verificar com `flutter analyze` e teste de widget mobile.
- [x] 2.3 Corrigir `SafeArea` e insets de navegação Android (3 botões e edge-to-edge) em `lib/core/widgets/app_shell.dart`: mover `CntMobileBottomBar` para `Scaffold.bottomNavigationBar` com `SafeArea(top: false)` e criar/aplicar `CntBottomSheetContainer` com `SafeArea(top: false)` + `viewInsets.bottom` em `_showMoreSheet`, `AccountSheet`, `Lançamento Rápido` (`useRootNavigator: true`), `Import/Export` e `Previdência`; adicionar teste de widget com `MediaQueryData(padding: EdgeInsets.only(bottom: 48))` validando visibilidade da aba `Mais` e da última linha do sheet.

## 3. Onda B — Consistência de Dados e Formatação `pt_BR`

- [x] 3.1 Criar `lib/core/utils/cnt_format.dart` (`brl`, `percent`, `decimal`, `multiple`, `points`, `dateBr`, `plural`) usando `intl` `pt_BR` com testes unitários cobrindo vírgula decimal, prefixo `R$`, datas `dd/MM/yyyy` e pluralização sem `(s)`, e substituir os usos de `toStringAsFixed(`, `5.70R$` e datas ISO nas telas (`Home`, `Risco`, `Screener`, `Comparador`, `Focus`, `Calendário`, `Extrato`, `IR`).
- [x] 3.2 Unificar cálculo de **Beta vs IBOV** e **Sharpe** (com mesma semântica de cor) entre `PortfolioOverviewBloc` e `RiskCerradoBloc` via serviço compartilhado em `domain/`, com teste unitário garantindo valores idênticos para o mesmo snapshot de carteira.
- [x] 3.3 Unificar **meta FIRE** (renda mensal alvo, SWR e patrimônio alvo) entre `Visão Geral`, `Proventos` e `Simulador FIRE` a partir de uma única fonte de verdade, com teste validando sincronismo entre os três módulos.
- [x] 3.4 Corrigir exibição de `IFIX` no ticker de `Mercado ao Vivo` (eliminando valor `12`) e adicionar estado de carregamento/skeleton no cabeçalho ao trocar de ticker (não exibir preço do ativo anterior), verificando com `bloc_test` e teste de widget.

## 4. Onda C — Organização de Telas, Controles e Tabelas no Mobile

- [x] 4.1 Alterar a faixa de 4 KPIs da `Visão Geral` (`lib/features/portfolio/presentation/`) para grade `2x2` no mobile (`< 768px`) com `FittedBox(fit: BoxFit.scaleDown)` nos valores, corrigir colisão de rótulos no eixo X (`Mar/26Abr/26`), diferenciar rótulo `Na meta` vs `Acima da meta` e explicar motivo de `Salvar metas` desabilitado; validar com teste de widget em `360x800`.
- [x] 4.2 Compactar os controles acima do gráfico em `Mercado ao Vivo` no mobile (toolbar enxuta + menu overflow `⋯` para `15s/30s`, `Desenho` e `Tela cheia`, corrigir texto para `Vela diária`) garantindo o gráfico TradingView acima da dobra; validar com teste de widget em `360x800`.
- [x] 4.3 Refatorar ergonomia mobile de `Explorar Ativos` (`Screener`, `FIIs`, `Comparador`, `Alertas`): compactar botão `Comparar` diferenciando visualmente `No Comparador`, adaptar `Comparador` para leitura sem recorte de valores/troféus, alinhar formulário de `Alertas` em largura total com texto humano e adicionar estado vazio explícito em filtros sem resultado (ex.: FII `Híbrido`); validar com testes de widget.
- [x] 4.4 Refatorar ergonomia mobile de `Proventos e Extrato`, `Meus Ativos`, `Import/Export`, `Simulador FIRE` e `Lançamento Rápido`: limpar `N/D` do Heatmap mantendo coluna `Recebido` visível, distinguir ícones por tipo de lançamento no extrato, usar date picker nativo (`dd/MM/yyyy`) no `Lançamento Rápido`, remover 5 CTAs roxos repetidos no `Export` e manter feedback resumido visível ao ajustar sliders do `FIRE`; validar com testes de widget.

## 5. Onda D — Polimento Visual e Verificação Final

- [x] 5.1 Remover ripple cinza Material no segmentado do `Simulador FIRE` (usar `CntPressable`), ajustar contraste do `Switch` desligado em `Obsidian Dark`, ocultar badge `0` durante carregamento de `Notícias Reais` e mapear símbolos crus (`^GSPC`, `^IXIC`, `^BVSP`, `NG=F`) para rótulos amigáveis; validar com testes de widget em tema claro e escuro.
- [x] 5.2 Executar `flutter analyze` (zero erros/warnings), `flutter test` (100% verde) e validação de layout em viewports simulados `360x800`, `834x1194` e `1440x900` nos temas `Obsidian Dark` e `Editorial Light`.

## Workflow follow-up

- Sincronizar delta specs com `openspec/specs/` e arquivar a mudança (`mobile-ux-polish-and-consistency`) após conclusão e revisão de todas as ondas.
