# Spec Delta: shell-and-design-system

## ADDED Requirements

### Requirement: Controles Segmentados e Sliders Responsivos no Mobile
O componente `CntSegmentedTabs` MUST suportar tanto rolagem horizontal segura quando seus itens excederem a largura disponível quanto distribuição uniforme (`expand`) quando renderizado em cápsula full-width, e sliders em formulários e simuladores MUST alinhar suas extremidades visuais às margens dos rótulos acima.

#### Scenario: CntSegmentedTabs sem overflow em telas estreitas
- **GIVEN** o usuário visualiza um `CntSegmentedTabs` com 4 ou mais opções em viewport mobile (`< 768px`)
- **WHEN** a largura somada das opções excede a largura do card pai
- **THEN** o componente MUST permitir rolagem horizontal suave sem gerar `RenderFlex` overflow nem cortar o último item fora dos limites do card.

#### Scenario: CntSegmentedTabs com preenchimento uniforme
- **GIVEN** um `CntSegmentedTabs` é configurado com distribuição uniforme em um container full-width
- **WHEN** o componente renderiza em qualquer breakpoint (`< 768px`, `768px–1199px`, `>= 1200px`)
- **THEN** cada opção MUST ocupar fração igual da largura da cápsula, sem espaço vazio residual à direita.

#### Scenario: Alinhamento horizontal de sliders e consistência decimal pt_BR
- **GIVEN** uma tela renderiza sliders interativos ou valores percentuais (`YoC`, `DY`, `FIRE`, `P/VP`)
- **WHEN** o layout é desenhado nos temas `Obsidian Dark` ou `Editorial Light`
- **THEN** a trilha do slider MUST alinhar-se visualmente às margens esquerda e direita do rótulo e valor associados
- **AND** todos os percentuais exibidos MUST usar vírgula como separador decimal em `pt_BR` (ex.: `1,14%`, `8,85%`, `0,8%`).
