# Proposal

## Why

A análise exploratória de uma gravação completa de uso no Android (`comprei-no-topo-app.mp4`, 5min54s, temas claro e escuro) revelou ~45 problemas de usabilidade concentrados em 10 causas-raiz: cabeçalhos de seção que colapsam em texto vertical quando ações ficam largas, tipografia de desktop (`<= 11px`) ilegível em telas mobile, inconsistências numéricas e de formatação pt-BR entre telas (Beta, meta FIRE, IFIX, ponto decimal vs vírgula), excesso de controles antes do gráfico em `Mercado ao Vivo`, tabelas cortadas no mobile e controles do menu `Mais` / bottom sheets escondidos atrás da barra de navegação do Android.

Parte significativa desses defeitos decorre de um gate anterior de "paridade visual 1:1 literal com o protótipo web", que forçava geometria, densidade e tipografia de desktop em telas `< 768px`. Esta mudança formaliza a separação entre **Contrato 1:1** (dados, domínio, identidade visual e paridade funcional) e **UX Adaptativa por Dispositivo** (melhor ergonomia em Mobile, Tablet e Desktop) e corrige as causas-raiz de forma estruturada em ondas.

## What Changes

- **Governança & Gate Responsivo (Onda 0):** Substituir o gate de "paridade visual 1:1 literal" pelo modelo **Camada 1 (Contrato 1:1)** + **Camada 2 (UX Adaptativa por Dispositivo)** em `AGENTS.md`, `.agents/rules/03`, `06`, `08`, `openspec/config.yaml` e `openspec/contracts/design-tokens.json` (incluindo escala tipográfica dedicada para mobile).
- **Fundação de Layout, Tipografia e Safe Area (Onda A):**
  - Tornar `CntSectionCard` responsivo: abaixo de `768px`, empilhar título/subtítulo acima de `action` (eliminando texto vertical/espremido em 8+ telas).
  - Introduzir escala tipográfica mobile em `design-tokens.json` e `CntTextStyles`, eliminando `fontSize` fixos `<= 11px` em textos de leitura no mobile.
  - Corrigir `SafeArea` e insets de barra de navegação do sistema operacional (Android edge-to-edge e 3 botões) na `CntMobileBottomBar` e em todos os bottom sheets (`Mais`, `Conta`, `Lançamento Rápido`, `Import/Export`, `Previdência`).
- **Consistência de Dados & Formatação pt-BR (Onda B):**
  - Unificar cálculos derivados (Beta vs IBOV e meta/progresso FIRE compartilhados entre Visão Geral, Proventos e Simulador FIRE) em fontes únicas de domínio.
  - Corrigir exibição de `IFIX` no ticker de `Mercado ao Vivo` e adicionar estado de carregamento/skeleton na troca de símbolo (evitando exibir preço do ativo anterior).
  - Centralizar formatação monetária, percentual, múltiplos, pontos e datas (`dd/MM/yyyy`) em utilitário único `CntFormat` (`intl` `pt_BR`), eliminando mistura de `.` e `,`, `5.70R$`, datas ISO em listas e pluralização com `(s)`.
- **Organização de Telas, Controles e Tabelas Mobile (Onda C):**
  - Reorganizar KPIs da `Visão Geral` em grade `2x2` no mobile (`< 768px`) e corrigir sobreposição no eixo X do gráfico patrimonial.
  - Compactar controles de `Mercado ao Vivo` para trazer o gráfico acima da dobra (toolbar enxuta + menu overflow `⋯` para controles secundários).
  - Otimizar hierarquia de ações e tabelas no mobile em `Explorar` (Screener, FIIs, Comparador, Alertas), `Meus Ativos`, `Import/Export`, `Proventos` (Heatmap com coluna total visível e sem ruído `N/D`, ícones distintos no extrato), `FIRE` e `Lançamento Rápido` (date picker nativo).
- **Polimento Visual e Estados (Onda D):**
  - Remover vazamentos do Material (ripple cinza no segmentado do FIRE), corrigir contraste de toggle desligado no tema escuro, adicionar estados vazios explícitos (ex.: FII `Híbrido`), evitar contador `0` durante loading de notícias e traduzir símbolos crus (`^GSPC`, `^IXIC`, `^BVSP`) para nomes legíveis.

## Capabilities

### New Capabilities
- *(nenhuma nova capability; todas as melhorias evoluem capabilities existentes)*

### Modified Capabilities
- `shell-and-design-system`: Formalizar UX adaptativa por dispositivo (escala tipográfica mobile, headers de `CntSectionCard` empilhados `< 768px`, `SafeArea`/edge-to-edge obrigatório em `CntMobileBottomBar` e bottom sheets, formatação `pt_BR` unificada e contraste no tema escuro).
- `portfolio-overview`: Adotar grade `2x2` para os 4 KPIs executivos no mobile (`< 768px`), unificar Beta e meta FIRE com os demais módulos e garantir eixo X legível sem sobreposição.
- `live-market-and-news-focus`: Compactar controles mobile acima do gráfico em `Mercado ao Vivo`, corrigir leitura de `IFIX`, exibir estado de carregamento ao trocar de ticker, padronizar formatação do Focus (`R$ 5,70`) e exibir nomes amigáveis para índices nos chips de notícias.
- `explore-fire-and-tax`: Unificar meta FIRE com a Visão Geral, melhorar ergonomia mobile no Screener/Comparador/Alertas/FIRE/IR e adicionar estado vazio explícito em filtros sem resultado (ex.: FII `Híbrido`).
- `dividends-and-ledger`: Tornar o Heatmap legível no mobile (coluna total preservada, células vazias limpas), padronizar datas `dd/MM/yyyy` e distinguir visualmente tipos de lançamento no extrato.
- `risk-and-cerrado`: Garantir Beta idêntico ao da Visão Geral via fonte única de domínio e impedir colapso do cabeçalho do Diagrama do Cerrado ao exibir ações de edição (`Resetar` / `Salvar notas`).

## Impact

- **Governança & Contratos:** `AGENTS.md`, `.agents/rules/03-responsive-design-tokens.md`, `06-charts-and-screen-parity.md`, `08-ux-motion-logos-and-deeplinks.md`, `openspec/config.yaml`, `openspec/contracts/design-tokens.json`.
- **Core Flutter:** `lib/core/theme/cnt_theme.dart`, `lib/core/theme/app_typography.dart`, `lib/core/widgets/cnt_primitives.dart`, `lib/core/widgets/app_shell.dart`, `lib/core/utils/` (`CntFormat`).
- **Features Flutter:** `portfolio`, `assets`, `market_news`, `explore_fire_tax`, `dividends`, `risk_cerrado`, `ai_import_export`.
- **Testes:** novos testes de widget em viewport mobile (`360x800`) validando `CntSectionCard` com ações largas, `SafeArea` na bottom bar/sheets, grade `2x2` de KPIs, consistência de domínio (Beta/FIRE) e formatação `pt_BR`.
