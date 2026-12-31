# Spec Delta: market-refresh

## ADDED Requirements

### Requirement: Recarga no ritmo de cada mercado
O Flutter SHALL recarregar dados de mercado no intervalo configurado para a classe do ativo (B3, Estados Unidos, câmbio e cripto) e SHALL parar a recarga automática de uma classe enquanto o mercado dela está fechado, segundo o estado informado pela API.

#### Scenario: Pregão da B3 aberto
- **GIVEN** a Visão geral visível, a B3 aberta e o intervalo da B3 em 60 segundos
- **WHEN** passam cinco minutos
- **THEN** o app faz cinco pedidos de cotação

#### Scenario: Pregão fechado
- **GIVEN** uma carteira só com ativos da B3 e a B3 fechada
- **WHEN** a Visão geral é aberta e fica visível por trinta minutos
- **THEN** o app faz uma leitura ao abrir e nenhuma outra

#### Scenario: Carteira mista no fim de semana
- **GIVEN** uma carteira com ações da B3 e um ativo cripto, num sábado
- **WHEN** o pulso de cotações dispara
- **THEN** o pedido leva só o ativo cripto

#### Scenario: Abertura do pregão
- **GIVEN** a tela visível com a B3 fechada
- **WHEN** chega o horário de abertura informado pela API
- **THEN** o app faz uma leitura e retoma o intervalo da B3 sem ação do usuário

#### Scenario: Feriado
- **GIVEN** um dia útil em que a API informa a B3 fechada
- **WHEN** a tela fica visível durante o horário normal de pregão
- **THEN** o app não recarrega as cotações da B3

### Requirement: Intervalos e prazos vindos da configuração
O Flutter SHALL ler da configuração remota os intervalos de recarga e os prazos de guarda, SHALL usar o padrão do código quando a configuração não responder e SHALL NOT atrasar a abertura de uma tela esperando por ela.

#### Scenario: Intervalo alterado pelo administrador
- **GIVEN** o app aberto com o intervalo da B3 em 60 segundos
- **WHEN** o administrador grava 120 segundos e o app relê a configuração
- **THEN** a próxima recarga da B3 acontece 120 segundos depois da anterior

#### Scenario: Configuração indisponível
- **GIVEN** a leitura da configuração falhando desde a entrada
- **WHEN** o usuário abre a Visão geral
- **THEN** a tela abre normalmente e usa os intervalos padrão

#### Scenario: Valor fora do limite
- **WHEN** a configuração traz um intervalo abaixo do mínimo do catálogo
- **THEN** o app usa o padrão para essa chave e mantém as demais

### Requirement: Leituras de mercado guardadas por sessão
O Flutter SHALL guardar em memória, por sessão e pelo prazo configurado, as leituras de mercado que não são cotação nem série intraday, e SHALL compartilhar entre telas a mesma leitura em curso.

#### Scenario: Mesma leitura em duas telas
- **GIVEN** as notícias lidas na Visão geral há um minuto
- **WHEN** o usuário abre o Panorama em Notícias
- **THEN** o app mostra as notícias guardadas e não faz novo pedido

#### Scenario: Atualização manual ignora a guarda
- **WHEN** o usuário aciona atualizar numa tela com leitura guardada
- **THEN** o app pede de novo à API e substitui o que estava guardado

#### Scenario: Troca de conta
- **WHEN** outra conta entra no mesmo aparelho
- **THEN** nenhuma leitura guardada da conta anterior é usada

### Requirement: Cotações da carteira em um pedido
O Flutter SHALL pedir as cotações da carteira e dos índices de referência em um único pedido de até 100 tickers e SHALL reaproveitar na faixa de índices as cotações que a carteira já tem.

#### Scenario: Carteira de 60 ativos
- **WHEN** o pulso de cotações dispara para 60 tickers listados
- **THEN** o app faz um pedido de cotações

#### Scenario: Faixa de índices com a carteira carregada
- **GIVEN** as cotações da carteira já trazem os índices de referência
- **WHEN** a faixa de índices padrão carrega
- **THEN** o app pede só o símbolo que a carteira não trouxe

### Requirement: Atualizar sem recarregar a página
Na Web, puxar para atualizar SHALL reler a carteira, as cotações e a tela visível, e SHALL NOT recarregar a página.

#### Scenario: Puxar para atualizar em tela estreita
- **WHEN** o usuário puxa para atualizar na Web em largura de celular
- **THEN** os dados da tela são relidos e a sessão, a rota e a posição da tela continuam as mesmas
