# Spec Delta: explore-fire-and-tax

## ADDED Requirements

### Requirement: Explorar distingue carga de filtro vazio
Enquanto o catálogo de Explorar ainda carrega e a lista está vazia, a tela MUST mostrar skeleton ou o estado de carregamento do design system. A mensagem de filtro sem resultado MUST aparecer só depois da resposta.

#### Scenario: Carga inicial do Buscador
- **GIVEN** o usuário abre Explorar e o catálogo ainda não respondeu
- **WHEN** a lista ainda está vazia
- **THEN** a UI mostra carregamento
- **AND** não mostra `Nenhum ativo atende a esses critérios.`

### Requirement: Filtros do screener e colunas de FII da spec
O Buscador MUST oferecer P/L máximo, P/VP máximo, DY mínimo, ROE mínimo e busca, com o slider editorial do design system. A aba FIIs MUST mostrar tipo, P/VP, vacância, cap rate, último rendimento e liquidez diária quando o catálogo trouxer o campo. Campo ausente MUST aparecer como `—`.

#### Scenario: Filtro de ROE no Buscador
- **GIVEN** o catálogo com ações de ROE diferentes
- **WHEN** o usuário define ROE mínimo
- **THEN** só permanecem os ativos que atendem o corte
- **AND** o controle não é um `Slider` Material genérico

### Requirement: FIRE e IR mascaram valores pessoais e usam a identidade
Com privacidade ativa, sliders e valores em reais do Simulador FIRE MUST mascarar aporte, renda-alvo e patrimônio. A página de Imposto de Renda MUST usar a tipografia da identidade e MUST mascarar custo de Bens e Direitos e DARF. As duas telas MUST oferecer volta para Visão Geral, Ativos ou Proventos.

#### Scenario: FIRE com privacidade
- **GIVEN** privacidade ativa no Simulador FIRE
- **WHEN** os sliders de aporte e renda-alvo renderizam
- **THEN** os valores em reais não aparecem em claro

#### Scenario: IR com custo mascarado
- **GIVEN** privacidade ativa e Bens e Direitos com custo
- **WHEN** a lista renderiza
- **THEN** o custo não aparece em claro
- **AND** a página usa a escala tipográfica da identidade
