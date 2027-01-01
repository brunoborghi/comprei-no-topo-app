# Spec Delta: app-branding-and-splash

## MODIFIED Requirements

### Requirement: Entrada com a linguagem Cume
A entrada e o primeiro acesso MUST usar títulos em fonte de display, com papel de cartaz na entrada. A ilustração MUST repetir as marcas dos gráficos e do logotipo, com linha, alfinete na compra, topo antigo tracejado "TOPO" e vale hachurado até superá-lo, sem eixo, código de ativo ou número. Logotipo e animação de abertura MUST usar o símbolo Travessia.

#### Scenario: Os cinco momentos da entrada
- **WHEN** a entrada é exibida
- **THEN** ela nomeia Euforia, Topo, Arrependimento, Paciência e Novo topo e diz o que o app oferece em cada momento
- **AND** a partir de `768px` os momentos ficam sob a ilustração com as respectivas larguras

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
