# Spec Delta: explore-fire-and-tax

## ADDED Requirements

### Requirement: Comparador Mobile Nativo e Controles Uniformes no Simulador FIRE
No mobile (`< 768px`), a matriz de métricas do Comparador em `Explorar Ativos` MUST renderizar seus cards diretamente na largura da viewport sem container horizontal fixo, e o seletor de cenários do `Simulador FIRE` MUST preencher uniformemente a largura disponível.

#### Scenario: Comparador de Ativos sem recorte horizontal no mobile
- **GIVEN** o usuário abre a aba `Comparador` em `Explorar Ativos` em viewport `< 768px` com 2 ou mais ativos selecionados
- **WHEN** os cards de métricas (`Score Fundamentalista`, `Margem Preço Teto Bazin`, `P/L`, `P/VP`, etc.) são renderizados
- **THEN** cada card MUST ajustar-se à largura real da viewport sem wrapper `SizedBox(width: 680)` nem rolagem horizontal forçada, exibindo rótulos e valores de todos os ativos selecionados sem cortes nas bordas esquerda ou direita.

#### Scenario: Seletor de cenários e sliders alinhados no Simulador FIRE
- **GIVEN** o usuário abre `Parâmetros da Simulação` no `Simulador FIRE` em viewport `< 768px`
- **WHEN** o seletor `Conserv. | Base | Otimista` e os 4 sliders de parâmetros são renderizados
- **THEN** as 3 opções do seletor MUST distribuir-se uniformemente por toda a largura da cápsula
- **AND** as trilhas dos sliders MUST alinhar-se às bordas dos rótulos e valores correspondentes.
