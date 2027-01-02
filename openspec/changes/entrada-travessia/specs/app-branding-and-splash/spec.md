# Spec Delta: app-branding-and-splash

## MODIFIED Requirements

### Requirement: Entrada com a linguagem Cume
A tela de entrada e o painel de primeiro acesso MUST usar a fonte de display nos títulos, e os títulos das paradas da entrada MUST usar um papel de cartaz. A cena da entrada MUST usar as marcas dos gráficos do app e do logotipo: a linha, o alfinete na compra, o topo antigo tracejado com o rótulo "TOPO" e o vale hachurado até a linha voltar a passar pelo topo. A cena MUST NOT ter eixo, código de ativo nem número. O logotipo e a animação de abertura MUST ser os do símbolo Travessia.

A entrada MUST contar a história em sete paradas, nesta ordem: Partida, Euforia, Topo, Arrependimento, Paciência, Novo topo e Chegada. A cena MUST ficar presa na tela enquanto a pessoa rola, e um caminhante MUST percorrer a linha conforme a rolagem. Cada parada entre Euforia e Novo topo MUST dizer o que o app oferece naquele momento.

O fundo da cena MUST ter céu, três cadeias de montanhas e um sol, e os três MUST depender só da posição da rolagem e do ponteiro: o céu escurece no vale e amanhece na Chegada. As cadeias MUST se mover em velocidades diferentes. As cores do fundo MUST vir de tokens do tema.

O caminhante MUST ser uma figura a traço, desenhada com as cores do tema. Ele MUST levar o alfinete até o topo e fincá-lo ali. A posição e a pose dele MUST depender só da posição da rolagem.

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
- **THEN** a cena é a mesma do tema escuro, e a marca usa as cores do tema escuro
- **AND** o cartão de acesso usa as cores do tema claro

#### Scenario: A travessia pela rolagem
- **GIVEN** a entrada aberta na Partida
- **WHEN** a pessoa rola até o fim do percurso
- **THEN** o caminhante passa pelas sete paradas, e o painel de cada uma aparece quando ele chega
- **AND** a linha é desenhada até onde ele está
- **AND** o alfinete aparece fincado quando ele chega ao topo, com "Você comprou aqui"
- **AND** o vale é hachurado do topo até a linha voltar a cruzá-lo

#### Scenario: Nada se move sozinho
- **GIVEN** a entrada em qualquer parada
- **WHEN** a pessoa não rola, não toca e não move o ponteiro
- **THEN** nenhum quadro novo é pintado

#### Scenario: O céu acompanha a história
- **WHEN** o caminhante vai da Partida à Chegada
- **THEN** o céu fica quase preto no vale e amanhece na Chegada, com o sol acima do horizonte
- **AND** o texto dos painéis mantém contraste AA em todas as paradas

#### Scenario: Paralaxe
- **WHEN** a pessoa rola
- **THEN** a cadeia de montanhas da frente se desloca mais que a do fundo

#### Scenario: Ir a uma parada
- **WHEN** a pessoa escolhe uma parada na faixa de paradas
- **THEN** a rolagem vai até ela
- **AND** o leitor de tela anuncia o número e o nome da parada

#### Scenario: Chegada feliz
- **WHEN** o caminhante chega à última parada
- **THEN** ele levanta os braços e sorri, e a cena mostra o ponto de chegada do logotipo e faíscas em volta dele
- **AND** não há confete, modal nem valor em dinheiro
- **AND** as faíscas não se movem com a rolagem parada

#### Scenario: Movimento reduzido
- **GIVEN** a preferência de movimento reduzido
- **WHEN** a pessoa rola a entrada
- **THEN** o passo do caminhante não muda, e ele só troca de pose com a parada: senta no vale e no acampamento, e comemora na Chegada
- **AND** os painéis trocam sem deslocamento
- **AND** a faixa de paradas e as teclas saltam para a parada, sem animação
- **AND** o ponteiro não desloca o fundo

## ADDED Requirements

### Requirement: Funcionalidades documentadas na entrada
A entrada MUST ter, depois do percurso, o índice "Tudo que o app faz", com todas as áreas do menu fora a Administração, nos grupos da navegação, e as funcionalidades que valem para o app inteiro. O nome e a descrição curta de cada área MUST ser os da navegação. Cada recurso citado em uma parada ou no índice MUST abrir um painel de detalhe com o que a área resolve.

Os textos da entrada MUST NOT prometer resultado.

#### Scenario: Abrir um recurso
- **WHEN** a pessoa toca em um recurso, em uma parada ou no índice
- **THEN** o painel de detalhe abre com o grupo, o nome, a descrição curta, a explicação e, quando houver, a miniatura com a carteira de exemplo
- **AND** fechar o painel devolve o foco ao recurso

#### Scenario: Nome igual ao do menu
- **GIVEN** uma área do índice que é um destino da navegação
- **WHEN** o índice é exibido
- **THEN** o nome e a descrição curta são os do destino

#### Scenario: Área renomeada
- **GIVEN** um destino da navegação que mudou de rótulo
- **WHEN** a entrada é exibida
- **THEN** o índice e as paradas mostram o rótulo novo, sem alteração na entrada

### Requirement: Entrada pelo teclado
A entrada MUST poder ser percorrida só pelo teclado.

#### Scenario: Avançar e voltar
- **WHEN** a pessoa usa `PageDown` ou `PageUp`
- **THEN** a entrada vai à parada seguinte ou à anterior

#### Scenario: Depois da Chegada
- **GIVEN** a entrada na Chegada ou no índice
- **WHEN** a pessoa usa `PageDown`
- **THEN** a página rola pelo índice

#### Scenario: Foco no palco
- **WHEN** a pessoa percorre os itens do palco com `Tab`
- **THEN** a parada não muda

#### Scenario: Pular a história
- **GIVEN** o foco no primeiro item da página
- **WHEN** a pessoa ativa "Pular para o acesso"
- **THEN** a página vai à Chegada e o foco fica no botão "Entrar com Google"
