# Spec Delta: risk-and-cerrado

## ADDED Requirements

### Requirement: Ergonomia Mobile em Estresse, Correlação e Rebalanceamento
A tela `Risco e Metas` em viewports mobile (`< 768px`) MUST exibir o seletor do Simulador de Estresse sem overflow, a Matriz de Correlação sem rótulos truncados e o Rebalanceamento do Diagrama do Cerrado com slider ergonômico e hierarquia clara de CTA.

#### Scenario: Simulador de Estresse sem overflow horizontal
- **GIVEN** o usuário visualiza o `Simulador de Estresse (Stress Test)` em viewport `< 768px`
- **WHEN** os 4 cenários (`Queda -10%`, `Queda -20%`, `Crise -30%`, `Selic +2 pp`) são renderizados
- **THEN** o seletor MUST acomodar todas as opções sem gerar `RenderFlex` overflow à direita.

#### Scenario: Matriz de Correlação legível sem truncamento no mobile
- **GIVEN** o usuário visualiza a `Matriz de Correlação entre Classes` em viewport `< 768px`
- **WHEN** as linhas e colunas de classes são renderizadas
- **THEN** os cabeçalhos MUST usar rótulos curtos e legíveis (`Ações`, `FIIs`, `EUA`, `Tesouro`, `RF`, `Prev.`) com rolagem horizontal segura caso o número de classes exceda a largura, eliminando cortes como `Tesou...` e `Previdênci...`.

#### Scenario: Rebalanceamento com slider amplo e hierarquia de "+ Aportar"
- **GIVEN** o usuário ajusta notas no `Diagrama do Cerrado` em viewport `< 768px`
- **WHEN** cada ativo da lista é renderizado
- **THEN** o slider de nota (`1` a `10`) MUST dispor de largura confortável em linha dedicada para ajuste preciso por toque
- **AND** o botão `+ Aportar` MUST ter destaque visual apenas nos ativos com aporte sugerido (`peso atual < peso alvo`), exibindo estilo discreto ou secundário nos ativos já acima da meta.
