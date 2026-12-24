## ADDED Requirements

### Requirement: Revisão de escopo administrativo
A interface SHALL diferenciar consulta e alteração global.

#### Scenario: Ação restrita
- **WHEN** o perfil comum consulta a área ou o administrador cancela uma ação
- **THEN** permissões são preservadas e o cancelamento não altera dados

### Requirement: Estados independentes da conta
A interface SHALL separar autenticação, permissão, disponibilidade da API, leitura da carteira e horário das cotações.

#### Scenario: Abertura e recuperação
- **WHEN** a sessão, a carteira ou o catálogo aguardam a primeira leitura
- **THEN** o skeleton oficial identifica o conteúdo pendente e os dados disponíveis permanecem visíveis nas atualizações
- **AND** indisponibilidade da API e falha de leitura da carteira oferecem tentativas separadas

#### Scenario: Identidade e preferências
- **WHEN** a pessoa ativa privacidade
- **THEN** painel e barra lateral ocultam nome e avatar e o painel oculta o e-mail
- **AND** tema, densidade e demais controles continuam disponíveis

#### Scenario: Administração da carteira
- **WHEN** o cadastro recebe taxa inválida ou está sendo salvo
- **THEN** o envio fica bloqueado e os campos só são limpos após a inclusão confirmada
- **WHEN** a carteira está em leitura, com erro ou com lançamento pendente ou incerto
- **THEN** a exclusão fica bloqueada e o backup retornado anteriormente continua disponível na sessão

### Requirement: Diagnóstico e atualização global
A área administrativa SHALL proteger mudanças compartilhadas e distinguir falha, espera e resposta vazia.

#### Scenario: Consulta de fontes
- **WHEN** o administrador cancela ou muda o ticker
- **THEN** a resposta anterior não pode habilitar gravação nem substituir o novo diagnóstico
- **AND** o carregamento utiliza o skeleton oficial e a falha permite uma nova consulta manual

#### Scenario: Escopo de gravação
- **WHEN** o administrador envia um arquivo ou solicita atualização global
- **THEN** uma confirmação identifica o impacto coletivo e permite cancelar
- **AND** a conciliação exige fonte elegível e prévia correspondente ao ticker e à fonte

#### Scenario: Alinhamento da consulta administrativa
- **WHEN** o diagnóstico está disponível, em espera ou com falha
- **THEN** o botão termina na base do campo de ticker, excluindo o rótulo e a mensagem de erro
- **AND** com menos de 500 dp úteis ou texto de 14 dp ampliado além de 20 dp o botão ocupa a linha seguinte com intervalo de 12 dp

### Requirement: Busca transversal com retorno à origem
A busca SHALL diferenciar a posição da carteira de uma consulta ao catálogo de mercado.

#### Scenario: Mesmo código nos dois contextos
- **WHEN** a consulta corresponde a uma posição da carteira
- **THEN** oferecer Minha posição para abrir o Raio-X e Buscar no mercado para consultar Explorar Ativos com o código preenchido
- **AND** ao voltar de cada destino manter a tela original, o modo de apresentação, os filtros e a posição de rolagem

#### Scenario: Código ausente da carteira
- **WHEN** uma consulta não vazia não corresponde a nenhuma posição
- **THEN** oferecer consulta de mercado sem inventar posição ou afirmar que o catálogo contém o código antes da resposta
