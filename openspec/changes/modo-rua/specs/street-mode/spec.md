# Delta: street-mode

## ADDED Requirements

### Requirement: Portão do modo rua
Com o modo rua ligado na conta, o app SHALL abrir sem verificação extra só quando o aparelho estiver conectado a uma rede Wi-Fi cadastrada como segura. Em qualquer outra situação, o app SHALL mostrar apenas a tela de bloqueio e MUST NOT carregar, assinar nem exibir dado da carteira, dos alertas ou dos avisos antes do desbloqueio. O Login Gate e `GET /api/auth/me` continuam antes deste portão.

#### Scenario: Modo desligado
- **GIVEN** uma conta com o modo rua desligado
- **WHEN** o investidor entra
- **THEN** o app abre como antes, sem ler a rede e sem pedir permissão

#### Scenario: Em rede segura
- **GIVEN** o modo ligado e o aparelho conectado a um ponto de acesso cadastrado
- **WHEN** o investidor abre o app
- **THEN** o app abre sem pedir biometria

#### Scenario: Na rua
- **GIVEN** o modo ligado e o aparelho em dados móveis
- **WHEN** o investidor abre o app
- **THEN** aparece a tela de bloqueio com "Você está fora de uma rede segura."
- **AND** nenhuma requisição de carteira é feita e nenhuma assinatura de alertas ou avisos é aberta

#### Scenario: Na dúvida, é rua
- **GIVEN** o modo ligado e a leitura do Wi-Fi sem resposta, vazia, com permissão negada ou com a localização do aparelho desligada
- **WHEN** o app decide o estado
- **THEN** o estado é bloqueado e a tela diz o motivo

#### Scenario: Configuração da conta ainda não lida
- **GIVEN** uma conta autenticada cuja configuração do modo rua ainda não chegou e sem cópia local
- **WHEN** o app abre
- **THEN** o portão espera, sem montar rota nem carregar a carteira

#### Scenario: Sai da rede segura com o app aberto
- **GIVEN** o app aberto em rede segura, com a carteira na tela
- **WHEN** o aparelho passa para uma rede não cadastrada
- **THEN** a tela de bloqueio aparece na hora, a carteira em memória é limpa e as requisições em curso são canceladas

### Requirement: Rede segura por nome e ponto de acesso
O app SHALL reconhecer uma rede como segura só quando o nome do Wi-Fi e o identificador do ponto de acesso conectado corresponderem a um ponto cadastrado. O app MUST enviar ao servidor apenas o hash do nome e do ponto, calculado com o sal da conta, e o apelido digitado pelo investidor.

#### Scenario: Mesmo nome, outro ponto
- **GIVEN** uma rede cadastrada e o aparelho conectado a uma rede de mesmo nome com outro identificador
- **WHEN** o app decide o estado
- **THEN** o estado é bloqueado, com o aviso de ponto de acesso novo

#### Scenario: Mesma rede em outro aparelho da conta
- **GIVEN** uma rede cadastrada no celular
- **WHEN** o tablet da mesma conta se conecta ao mesmo ponto de acesso
- **THEN** o tablet reconhece a rede como segura sem novo cadastro

#### Scenario: Nada legível no banco
- **GIVEN** uma rede cadastrada
- **WHEN** o documento dela é lido no Firestore
- **THEN** ele traz o apelido e hashes, sem o nome do Wi-Fi e sem o identificador do ponto

### Requirement: Desbloqueio por biometria
Fora de uma rede segura, o app SHALL liberar o acesso só depois da biometria do aparelho, e MUST NOT aceitar a senha, o PIN ou o padrão da tela. Sem biometria disponível, o app SHALL permanecer bloqueado fora de uma rede segura.

#### Scenario: Biometria aceita
- **GIVEN** a tela de bloqueio
- **WHEN** o investidor toca em "Desbloquear" e a biometria é aceita
- **THEN** o app abre e a carteira é carregada

#### Scenario: Sem biometria cadastrada
- **GIVEN** o modo ligado e um aparelho sem biometria cadastrada, fora de uma rede segura
- **WHEN** o app abre
- **THEN** a tela de bloqueio explica que falta biometria, oferece os ajustes do sistema e não oferece desbloqueio

#### Scenario: Só biometria de classe fraca
- **GIVEN** um aparelho Android cujo único método cadastrado é um rosto de classe fraca
- **WHEN** o app abre fora de uma rede segura
- **THEN** a tela de bloqueio explica que falta biometria, oferece os ajustes do sistema e não oferece desbloqueio

#### Scenario: Tela de biometria cancelada
- **GIVEN** a tela de bloqueio
- **WHEN** o investidor toca em "Desbloquear" e fecha a tela de biometria do sistema
- **THEN** o app continua bloqueado, com o mesmo motivo e o botão "Desbloquear"

#### Scenario: Biometria do aparelho mudou
- **GIVEN** uma biometria cadastrada no aparelho depois da ativação do modo
- **WHEN** o app abre fora de uma rede segura
- **THEN** o app permanece bloqueado e pede a confirmação em uma rede segura

### Requirement: Validade do desbloqueio
O desbloqueio SHALL valer enquanto o app estiver em primeiro plano e por até 1 minuto depois de ir para segundo plano. O app MUST NOT gravar o desbloqueio em disco.

#### Scenario: Volta rápida
- **GIVEN** o app desbloqueado na rua
- **WHEN** o investidor troca de app e volta em 40 segundos
- **THEN** o app continua aberto

#### Scenario: Volta demorada
- **GIVEN** o app desbloqueado na rua
- **WHEN** o investidor volta depois de 61 segundos
- **THEN** a tela de bloqueio aparece e a carteira em memória foi limpa

#### Scenario: Processo encerrado
- **GIVEN** o app desbloqueado na rua e encerrado pelo sistema
- **WHEN** o investidor abre o app de novo
- **THEN** a tela de bloqueio aparece

### Requirement: Espera para afrouxar
Fora de uma rede segura, desligar o modo rua, cadastrar uma rede ou incluir um ponto de acesso SHALL exigir biometria, uma espera de 1 hora contada pela hora do servidor e uma segunda biometria. Em rede segura, desligar o modo SHALL exigir só a biometria. Ligar o modo, remover uma rede, remover um ponto e cancelar um pedido SHALL ser imediatos.

#### Scenario: Pedido na rua
- **GIVEN** o app desbloqueado na rua
- **WHEN** o investidor pede para desligar o modo e passa a biometria
- **THEN** o modo continua ligado e a aba Segurança mostra o pedido com a contagem de 1 hora

#### Scenario: Confirmação depois da espera
- **GIVEN** um pedido feito há mais de 1 hora e há menos de 25 horas
- **WHEN** o investidor toca em "Confirmar" e passa a biometria
- **THEN** a mudança pedida é gravada

#### Scenario: Pedido vencido
- **GIVEN** um pedido feito há mais de 25 horas
- **WHEN** o investidor abre a aba Segurança
- **THEN** o pedido não pode mais ser confirmado

#### Scenario: Relógio do aparelho adiantado
- **GIVEN** um pedido feito há 10 minutos e o relógio do aparelho adiantado em 2 horas
- **WHEN** o investidor abre a aba Segurança
- **THEN** o pedido ainda não pode ser confirmado

#### Scenario: Apertar é imediato
- **GIVEN** o app desbloqueado na rua
- **WHEN** o investidor remove uma rede segura
- **THEN** a rede sai da lista na hora, sem espera

### Requirement: Primeira ativação
O app SHALL permitir ligar o modo rua no Android só com biometria disponível e com a rede atual cadastrada na mesma etapa, depois de explicar por que pede a permissão de localização. O app MUST NOT ler nem guardar coordenada geográfica.

#### Scenario: Ativação em casa
- **GIVEN** o modo desligado e o aparelho conectado ao Wi-Fi de casa
- **WHEN** o investidor liga a chave, concede a permissão, dá o apelido "Casa" e passa a biometria
- **THEN** o modo fica ligado, a rede aparece na lista e o app segue aberto sem espera

#### Scenario: Permissão negada
- **GIVEN** o modo desligado
- **WHEN** o investidor nega a permissão de localização durante a ativação
- **THEN** o modo continua desligado e a aba explica o que falta

### Requirement: Modo rua na Web
Na Web, com o modo rua ligado, o app SHALL tratar toda sessão como fora de rede segura e SHALL pedir uma passkey com verificação do usuário obrigatória a cada abertura ou recarga da página, com a mesma validade de 1 minuto.

#### Scenario: Recarregar a página
- **GIVEN** o modo ligado e o app aberto no navegador
- **WHEN** o investidor recarrega a página
- **THEN** a tela de bloqueio pede a passkey antes de carregar a carteira

#### Scenario: Navegador sem passkey
- **GIVEN** o modo ligado e um navegador em que a passkey ainda não foi criada
- **WHEN** o app abre
- **THEN** a tela de bloqueio oferece criar a passkey neste navegador

#### Scenario: Navegador sem suporte
- **GIVEN** o modo ligado e um navegador sem WebAuthn
- **WHEN** o app abre
- **THEN** a tela de bloqueio explica que o navegador não tem como verificar e não oferece desbloqueio

### Requirement: Widget bloqueado
Com o modo rua ligado na conta, o widget do Android SHALL mostrar apenas a marca, "Modo rua" e "Toque para abrir", em rede segura ou fora dela, e MUST NOT mostrar nem guardar número, ticker, data ou linha da carteira.

#### Scenario: Modo ligado no app
- **GIVEN** um widget com retrato na tela inicial
- **WHEN** o investidor liga o modo rua
- **THEN** o widget passa à face bloqueada e o retrato guardado é apagado

#### Scenario: Modo ligado em outro aparelho
- **GIVEN** um widget em um aparelho em que o app não foi aberto desde a ativação
- **WHEN** a atualização em segundo plano recebe `locked` da API
- **THEN** o widget passa à face bloqueada e apaga o retrato

#### Scenario: Modo desligado
- **GIVEN** um widget na face bloqueada
- **WHEN** o investidor desliga o modo rua
- **THEN** o widget volta a mostrar o retrato na atualização seguinte

### Requirement: Aba Segurança
A gaveta Minha conta SHALL ter a aba "Segurança" com a chave do modo rua, o estado atual da rede, a lista de redes seguras por apelido, o cadastro da rede atual e o pedido pendente com contagem. A tela de bloqueio MUST NOT mostrar apelido de rede, e-mail, foto ou dado da carteira.

#### Scenario: Em casa
- **GIVEN** o modo ligado e o aparelho na rede de apelido "Casa"
- **WHEN** o investidor abre a aba Segurança
- **THEN** a aba mostra "Você está em: Casa" e a lista de redes

#### Scenario: iPhone
- **GIVEN** o modo ligado na conta
- **WHEN** o investidor abre a aba Segurança no iPhone
- **THEN** a aba informa que o modo rua ainda não funciona no iPhone e que está ligado nos outros aparelhos
- **AND** o app no iPhone abre sem a tela de bloqueio

#### Scenario: Pontos com nome
- **GIVEN** uma rede segura com dois pontos, um deles com o nome "Sala"
- **WHEN** o investidor abre os pontos de acesso da rede
- **THEN** a lista mostra "Sala" e "Ponto 2", com Renomear e Remover em cada um
- **AND** o ponto em que o aparelho está aparece marcado

#### Scenario: Último ponto
- **GIVEN** uma rede segura com um só ponto
- **WHEN** o investidor abre os pontos de acesso da rede
- **THEN** o ponto não tem a ação Remover, e a aba orienta a remover a rede

#### Scenario: Nome ao confirmar
- **GIVEN** um pedido de ponto novo pronto para confirmar
- **WHEN** o investidor confirma com a biometria e digita um nome
- **THEN** o ponto entra na rede com esse nome, visível nos outros aparelhos da conta

### Requirement: Endurecimento no Android
O app no Android SHALL impedir captura de tela enquanto o estado for desbloqueado na rua, SHALL bloquear com o aviso de biometria alterada quando uma biometria nova for cadastrada no aparelho, e SHALL oferecer na tela de bloqueio um atalho para o ajuste do sistema que resolve o motivo.

#### Scenario: Captura de tela na rua
- **GIVEN** o modo ligado e o app desbloqueado fora de rede segura
- **WHEN** o investidor tenta capturar a tela
- **THEN** o sistema recusa a captura
- **AND** em rede segura a captura funciona

#### Scenario: Digital nova
- **GIVEN** o modo ligado e uma digital cadastrada no aparelho depois da ativação
- **WHEN** o investidor tenta desbloquear na rua
- **THEN** o app segue bloqueado, com o aviso de que a biometria do aparelho mudou
- **AND** a confirmação da nova biometria só é oferecida em rede segura

#### Scenario: Aparelho que ativou o modo antes da chave
- **GIVEN** o modo ligado e um aparelho que ainda não reconheceu nenhuma biometria
- **WHEN** o app abre em rede segura
- **THEN** o aparelho passa a reconhecer a biometria cadastrada, sem pedir nada
- **AND** uma biometria cadastrada depois disso bloqueia o app na rua

#### Scenario: Primeira biometria cadastrada com o modo ligado
- **GIVEN** o modo ligado e um aparelho sem biometria, na tela de bloqueio
- **WHEN** o investidor cadastra uma biometria pelos ajustes e volta ao app fora de rede segura
- **THEN** o app segue bloqueado e pede a confirmação em uma rede segura

#### Scenario: Abrir os ajustes
- **GIVEN** a tela de bloqueio com o motivo de permissão negada, localização desligada ou sem biometria
- **WHEN** o investidor toca em "Abrir os ajustes"
- **THEN** o sistema abre o ajuste correspondente
- **AND** ao voltar, o app lê o estado de novo
