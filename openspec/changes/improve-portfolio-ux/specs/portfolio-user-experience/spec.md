## ADDED Requirements

### Requirement: Confirmação de operação
O formulário SHALL aguardar o resultado da tentativa correspondente e preservar o rascunho até a confirmação.

#### Scenario: Envio pendente
- **WHEN** a pessoa toca duas vezes em registrar e chega uma atualização de preços
- **THEN** há um único envio e nenhum aviso de sucesso até a resposta da operação

#### Scenario: Gravação confirmada
- **WHEN** a tentativa termina com sucesso
- **THEN** o formulário fecha e há uma única confirmação com Desfazer ligado à operação correta

#### Scenario: Falha de gravação
- **WHEN** a gravação é rejeitada
- **THEN** os dados continuam editáveis e o erro é anunciado sem sucesso ou desfazer indevido

#### Scenario: Resposta incerta
- **WHEN** a conexão cai sem resultado conclusivo
- **THEN** a interface orienta conferir o extrato e não reenvia automaticamente

### Requirement: Estado da carteira
A visão geral SHALL distinguir indisponibilidade, vazio confirmado, histórico e posição conhecida.

#### Scenario: Falha inicial
- **WHEN** a leitura falha sem dados da sessão
- **THEN** aparece Tentar novamente e nenhum convite para reimportar

#### Scenario: Atualização
- **WHEN** a atualização falha com dados da mesma conta
- **THEN** o indicador de progresso termina na resposta e o último estado permanece identificado como desatualizado

#### Scenario: Posição encerrada
- **WHEN** há histórico sem ativos abertos
- **THEN** a interface oferece acesso ao extrato e não apresenta primeiro acesso

### Requirement: Venda no relatório
O relatório SHALL identificar o registro real antes de abrir e confirmar a venda.

#### Scenario: Revisão
- **WHEN** a pessoa abre Registrar venda a partir de IR
- **THEN** vê o efeito no extrato e pode cancelar sem alteração, sem promessa de simulação

### Requirement: Primeiro acesso
A carteira SHALL oferecer registro manual, importação revisável e exploração sem gravação.

#### Scenario: Importação
- **WHEN** a pessoa com carteira vazia confirmada seleciona Importar arquivo e cancela na revisão
- **THEN** retorna à origem sem alteração nem exposição de ação de reset no percurso

### Requirement: Leitura de desempenho
O painel SHALL identificar unidade, cobertura e período de cada indicador.

#### Scenario: Troca de modo
- **WHEN** a pessoa alterna de patrimônio para retorno
- **THEN** a janela compatível permanece, o eixo passa a percentual e séries ausentes não aparecem como zero

#### Scenario: Metas
- **WHEN** a pessoa edita metas por teclado e cancela
- **THEN** os valores salvos permanecem intactos

### Requirement: Conferência de proventos
O resumo SHALL separar recebido, anunciado e estimado na base escolhida.

#### Scenario: Detalhamento
- **WHEN** a pessoa consulta março na base líquida e volta do detalhe
- **THEN** ano, mês, base e posição são restaurados e previsões não integram o recebido

### Requirement: Descoberta e retorno
A navegação SHALL distinguir posição de mercado e preservar o contexto de origem.

#### Scenario: Busca
- **WHEN** o mesmo código existe na carteira e no mercado
- **THEN** os destinos são identificados e voltar restaura filtros e rolagem

#### Scenario: Siglas
- **WHEN** um investidor sem privilégios busca FIRE ou IR
- **THEN** encontra a ferramenta pelo nome expandido e não vê administração

### Requirement: Acessibilidade e privacidade
As jornadas SHALL permitir operação por teclado e leitura assistiva nos dois temas.

#### Scenario: Máscara
- **WHEN** a pessoa oculta valores e consulta o gráfico com leitor de tela
- **THEN** nem dicas, tabela, anúncios ou semântica revelam os montantes

#### Scenario: Refluxo
- **WHEN** a largura é 320 CSS px ou o texto cresce a 200%
- **THEN** as ações continuam alcançáveis sem recorte e o foco retorna ao acionador após fechar um painel


### Requirement: Fidelidade visual dos indicadores
O painel e o relatório SHALL representar com precisão os estados conhecidos e sinalizar informação ausente ou divergente.

#### Scenario: V01 bases diferentes
- **WHEN** variação sobre o aplicado e rentabilidade têm sinais diferentes
- **THEN** cada percentual identifica sua base e período disponível e a leitura independe da cor

#### Scenario: V02 proximidade dos totais
- **WHEN** o resumo anual exibe recebido, anunciado e estimado
- **THEN** os três ficam no mesmo grupo sem indicadores intermediários e a base selecionada é identificada

#### Scenario: V03 faixa sem uso
- **WHEN** o total de vendas é zero
- **THEN** a barra tem preenchimento zero, com trilha preservada e descrição equivalente

#### Scenario: V03 divergência de apresentação
- **WHEN** o status de pagamento contradiz o montante exibido após arredondamento
- **THEN** há acesso à explicação ou indicação de conferência e nenhum zero monetário exibe sinal negativo

#### Scenario: V04 abertura pelo relatório
- **WHEN** a pessoa abre Registrar venda no relatório
- **THEN** o título e a confirmação identificam a venda, a quantidade começa vazia e Cancelar retorna sem gravar

### Requirement: Transferência de carteira
A interface SHALL oferecer entrada de arquivo utilizável e recuperação independente da exportação.

#### Scenario: V15 entrada móvel
- **WHEN** a pessoa abre Importar pela busca em qualquer tema com 360 × 640 ou 432 × 532
- **THEN** vê os formatos e alcança o seletor por rolagem sem sobreposição da barra inferior

#### Scenario: V15 falha recuperável
- **WHEN** a construção do conteúdo ou a inicialização da importação falha
- **THEN** há mensagem, Fechar e Tentar novamente, sem transmissão de arquivo nem escrita automática

#### Scenario: V15 troca de contexto
- **WHEN** a pessoa volta de Exportar para Importar ou muda a largura antes de escolher um arquivo
- **THEN** a aba ativa apresenta instruções ou estado recuperável e a exportação continua disponível

### Requirement: Paridade de indicadores e cobertura
A interface SHALL representar o mesmo dado com significado idêntico nas duas larguras e temas.

#### Scenario: V10 disponibilidade
- **WHEN** a tabela vira cartão para a mesma amostra com ausência, zero conhecido e negativo válido
- **THEN** a ausência mantém texto neutro, o zero mantém unidade e o negativo válido mantém sinal, com ordenação coerente

#### Scenario: V10 busca em andamento
- **WHEN** a primeira consulta ainda não terminou e não há itens
- **THEN** a interface anuncia carregamento e só anuncia zero resultados após sucesso vazio

#### Scenario: V08 cotação pendente
- **WHEN** um índice ainda não tem cotação nem variação confirmada
- **THEN** a faixa indica espera ou indisponibilidade sem variação verde fictícia

#### Scenario: V08 referências temporais
- **WHEN** o preço atual difere da vela selecionada
- **THEN** o painel identifica as duas referências e permite restaurar a escala do gráfico

### Requirement: Leitura em largura reduzida
O conteúdo SHALL preservar contexto e valores essenciais ao trocar largura, escala e tema.

#### Scenario: V01 e V02 legibilidade
- **WHEN** o resumo apresenta montante com oito dígitos e crescimento anual a 320 px
- **THEN** o valor, sinal, unidade, ano e base permanecem acessíveis sem reticências, com quebra entre elementos se necessário

#### Scenario: V05 e V06 posição
- **WHEN** a pessoa abre um ativo cujo nome é o próprio ticker
- **THEN** o código identifica a posição sem repetição redundante e o custo aparece junto à posição, separado da cotação pública

#### Scenario: V07 cobertura parcial
- **WHEN** há concentração calculada e três métricas indisponíveis
- **THEN** a concentração aparece antes das ausências e cada motivo pode ser consultado

#### Scenario: V11 horizonte
- **WHEN** o prazo estimado para atingir a meta difere da duração projetada
- **THEN** o cenário e o prazo ficam junto da meta e a renda identifica o horizonte usado

#### Scenario: V03 e V04 tela curta
- **WHEN** a pessoa revisa uma venda com o teclado aberto
- **THEN** o primeiro erro e os comandos de cancelamento e registro podem ser alcançados sem perder o preenchimento

### Requirement: Navegação acessível no tema grafite e no tema claro
A aplicação SHALL manter as opções alcançáveis por toque e teclado, com estados discerníveis.

#### Scenario: V09 abas de notícias
- **WHEN** a largura não comporta a quinta aba
- **THEN** um controle visível permite localizar Calendário e retornar ao feed preservando a posição

#### Scenario: V09 data ausente
- **WHEN** a fonte não fornece momento de publicação
- **THEN** o item indica ausência de horário sem atribuir a hora de atualização do feed

#### Scenario: V13 preferências
- **WHEN** a pessoa abre Mais em altura curta com todos os destinos autorizados
- **THEN** conta e tema aparecem antes da lista longa e a escala textual inclui o sinal de porcentagem

#### Scenario: V14 busca por toque
- **WHEN** a pesquisa recebe foco em tela móvel
- **THEN** Fechar é alcançável sem teclado físico e devolve o foco ao acionador

#### Scenario: V06 e V13 seleção
- **WHEN** a pessoa percorre controles segmentados com teclado
- **THEN** o foco é visível, a seleção tem sinal adicional à cor de fundo e é anunciada por tecnologia assistiva

### Requirement: Escopo administrativo visível
A área administrativa SHALL diferenciar monitoramento e alteração de dados globais sem ampliar permissões.

#### Scenario: V12 consulta e revisão
- **WHEN** um administrador inicia a revisão de uma operação global em ambiente de teste
- **THEN** o escopo, ambiente e efeito aparecem antes da confirmação e cancelar mantém os dados intactos

#### Scenario: V12 perfil comum
- **WHEN** um usuário sem privilégio administrativo abre Mais ou a busca
- **THEN** nenhum comando administrativo é oferecido e as restrições de acesso existentes permanecem ativas
