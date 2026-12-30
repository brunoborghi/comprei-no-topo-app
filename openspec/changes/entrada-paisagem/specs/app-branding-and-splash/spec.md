# Spec Delta: app-branding-and-splash

## MODIFIED Requirements

### Requirement: Entrada com a linguagem Cume
A tela de entrada e o painel de primeiro acesso MUST usar a fonte de display nos títulos, e o título da entrada MUST usar um papel de cartaz. A ilustração do alfinete MUST usar as marcas dos gráficos do app e do logotipo: a linha, o alfinete na compra, o topo antigo tracejado com o rótulo "TOPO" e o vale hachurado até a linha voltar a passar pelo topo. A ilustração MUST NOT ter eixo, código de ativo nem número. O logotipo e a animação de abertura MUST ser os do símbolo Travessia.

A entrada MUST nomear os cinco momentos da história (Euforia, Topo, Arrependimento, Paciência e Novo topo) e dizer, em cada um, o que o app oferece naquela hora. A partir de `768px` os momentos MUST ficar sob a ilustração, cada um na largura que ocupa nela.

#### Scenario: Primeira pintura na Web
- **WHEN** a página carrega antes do Flutter
- **THEN** a cor de fundo inicial é a do canvas do tema ativo
- **AND** não há troca perceptível de cor quando o Flutter assume

#### Scenario: Entrada sem rede para fontes
- **WHEN** a tela de entrada é exibida
- **THEN** o título usa a fonte de display embarcada

#### Scenario: Conta fora da lista de acesso
- **WHEN** a pessoa entra com uma conta sem acesso
- **THEN** a tela mostra a ilustração, o motivo, o e-mail usado e a ação "Entrar com outra conta"

#### Scenario: Marca sobre o painel grafite
- **GIVEN** o tema claro
- **WHEN** a tela de entrada é exibida
- **THEN** a cena é grafite e a marca usa as cores do tema escuro
- **AND** o cartão de acesso usa as cores do tema claro

#### Scenario: A história contada uma vez
- **WHEN** a tela de entrada é exibida com movimento
- **THEN** a linha sobe, o alfinete cai no topo, o vale é hachurado enquanto a linha cai e volta, e a linha termina acima do topo antigo
- **AND** cada momento aparece quando a linha chega a ele
- **AND** nenhuma animação continua depois da revelação

#### Scenario: Cursor compartilhado
- **GIVEN** a entrada em `1440px` com a revelação terminada
- **WHEN** o ponteiro passa por um momento, na ilustração ou sob ela
- **THEN** o cursor da ilustração fica naquele momento
- **AND** os outros momentos perdem destaque

#### Scenario: Movimento reduzido
- **GIVEN** a preferência de movimento reduzido
- **WHEN** a tela de entrada é exibida
- **THEN** a ilustração, o título e os momentos estão prontos no primeiro quadro
