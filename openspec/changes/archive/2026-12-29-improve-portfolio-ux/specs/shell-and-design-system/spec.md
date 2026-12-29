## ADDED Requirements

### Requirement: Apresentação financeira compartilhada
O Design System SHALL conservar disponibilidade, unidade, base e privacidade de uma métrica em todas as apresentações.

#### Scenario: DS01 máscara seletiva
- **WHEN** uma posição pessoal e uma cotação pública aparecem no mesmo painel com a máscara ativa
- **THEN** o valor privado e seu sinal não aparecem em texto, dicas ou semântica e a cotação pública continua disponível

#### Scenario: DS02 ordenação estável
- **WHEN** a tabela ordenada com valores negativos válidos, zeros e ausências muda para cartões
- **THEN** os mesmos itens mantêm ordem numérica e ausências no fim, com a métrica de ordenação identificada

#### Scenario: DS02 retorno ao conjunto
- **WHEN** o usuário retorna do detalhe de uma linha existente
- **THEN** a consulta, a ordenação e o item de referência são preservados

### Requirement: Estados de consulta e ação
Os componentes SHALL distinguir espera, ausência confirmada, falha, dado anterior e resultado de escrita.

#### Scenario: DS03 atualização do mesmo recorte
- **WHEN** a atualização falha e há resposta anterior válida da mesma sessão e filtro
- **THEN** o conteúdo continua identificado como anterior e uma ação de recuperação permanece disponível

#### Scenario: DS03 mudança de conta
- **WHEN** a conta é trocada com requisição pendente
- **THEN** o conteúdo e os anúncios da conta anterior não aparecem na nova sessão

#### Scenario: DS05 envio incerto
- **WHEN** uma tentativa fica sem resposta conclusiva
- **THEN** o componente não anuncia sucesso, não repete a ação e orienta a conferir o extrato

### Requirement: Seleção e superfícies adaptativas
Os controles SHALL conservar indicação de seleção, área interativa e saída acessível em todas as densidades.

#### Scenario: DS04 seleção em grafite
- **WHEN** um seletor exclusivo recebe foco e a pessoa altera a opção por teclado
- **THEN** seleção e foco são distinguíveis, a opção é anunciada e a identificação independe da cor de fundo

#### Scenario: DS05 alvo em densidade compacta
- **WHEN** um botão de ação é usado por toque em uma linha compacta
- **THEN** o alvo medido tem ao menos 44 por 44 unidades lógicas sem se sobrepor a outro controle

#### Scenario: DS06 painel com teclado
- **WHEN** um formulário é aberto em largura de 320 com teclado virtual e texto ampliado
- **THEN** erro, fechamento e confirmação são alcançáveis e o fechamento devolve foco à origem

### Requirement: Catálogo de regressões de componentes
O catálogo local SHALL reproduzir sem produção os estados críticos dos componentes financeiros.

#### Scenario: Cobertura isolada de temas e escalas
- **WHEN** a equipe abre o catálogo de componentes
- **THEN** consegue reproduzir dados ausentes, zero, falha, máscara e escrita incerta nos temas grafite sóbrio e claro neutro e nas respectivas variantes de alto contraste com os cinco passos de texto do produto


### Requirement: Busca e filtros responsivos
O aplicativo SHALL compartilhar a barra de busca e filtros entre Explorar Ativos, Meus Ativos, Proventos e Extrato, Notícias e Calendário, preservando os critérios específicos de cada consulta.

#### Scenario: Espaçamento de rótulos e ajuda
- **WHEN** o painel está aberto em 390 ou 1200 dp, no tema claro neutro ou grafite sóbrio
- **THEN** reservar 10 dp entre o título do grupo e suas opções, 8 dp entre linhas de opções, 20 dp entre grupos empilhados ou 32 dp entre colunas e 32 dp para o divisor antes das ações
- **AND** no Calendário a explicação dos eventos macroeconômicos ocupa linha própria abaixo da seleção de carteira, com altura de linha de 1,5 e sem sobreposição

#### Scenario: Consulta independente
- **WHEN** a pessoa digita, confirma com Enter ou limpa o campo
- **THEN** atualizar a busca após 300 ms de pausa ou imediatamente na confirmação e limpeza, mantendo os critérios aplicados
- **AND** limpar os filtros preserva o texto e remove todos os critérios, incluindo o mês do extrato e a restrição de carteira no calendário

#### Scenario: Alterações em lote
- **WHEN** a pessoa modifica um filtro ou redefine as opções no painel
- **THEN** a lista mantém os critérios anteriores até Aplicar filtros, Cancelar descarta o rascunho e remover uma etiqueta altera apenas o critério correspondente
- **AND** no Calendário a restrição de carteira mantém eventos sem ticker compatíveis com a categoria selecionada

#### Scenario: Homologação com sessão real
- **WHEN** a equipe valida a versão candidata autenticada nas cinco telas, em 390 e 1200 dp e nos dois temas
- **THEN** registrar por combinação a visibilidade de texto e ações, o resultado de aplicar, cancelar e limpar, e distinguir falha, bloqueio, aprovação e ausência de execução sem expor dados pessoais

#### Scenario: Navegação e densidade na aplicação completa
- **WHEN** a aplicação autenticada oferece as abas de Notícias, Extrato ou Explorar em largura inferior a 768 dp
- **THEN** as abas ficam em uma linha, rolam na horizontal quando não cabem e a aba ativa permanece identificável
- **AND** a barra reserva 48 dp para busca e abertura dos filtros, e os botões do painel mantêm pelo menos 44 dp de altura independentemente da densidade do navegador
- **AND** com 840 dp úteis no Buscador e escala padrão, a consulta é apresentada em tabela mesmo com a navegação lateral aberta

#### Scenario: Lista longa dentro de uma página móvel
- **WHEN** uma lista sem rolagem própria ocupa a altura dos itens e a página externa ainda não chegou ao fim do lote
- **THEN** os próximos lotes não são anexados apenas porque o marcador está dentro da lista interna
- **AND** o próximo lote é solicitado quando o marcador chega até 80 dp do limite inferior da área visível da página e uma nova chave de filtro reinicia no primeiro lote

#### Scenario: Limpar busca durante a atualização dos resultados
- **WHEN** o usuário limpa a consulta antes dos 300 ms ou toca na posição do botão logo após a transição para zero resultados
- **THEN** um único toque remove a consulta, cancela qualquer busca pendente e restaura os resultados com os filtros aplicados
- **AND** o centro do botão se desloca menos de 1 dp durante a transição para a lista vazia em 390 e 1200 dp nos dois temas
- **AND** limpar a consulta libera a altura reservada pela região de resultados
