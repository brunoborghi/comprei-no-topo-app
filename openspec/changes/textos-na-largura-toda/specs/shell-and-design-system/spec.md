## MODIFIED Requirements

### Requirement: Largura total da área útil
O conteúdo de toda tela MUST ocupar a largura inteira da área útil, da margem esquerda à margem direita, em qualquer largura de janela. A área útil é a janela menos a moldura. Nenhuma tela MUST limitar o conteúdo a uma largura máxima fixa. Aviso, ajuda, nota, explicação e frase de abertura MUST usar a largura toda da área que os contém. Só a leitura longa, de vários parágrafos, MUST parar na largura de leitura do tema (`readingMax`): análise e resumo da IA, carta, tese e resumo de notícia. Lista de caminhos, linha de marco e formulário de coluna única também param nela. Uma lista de rótulo e valor MUST alinhar os valores à mesma borda do cabeçalho que a abre. Diálogos, folhas, o painel lateral direito e os estados de vazio MUST manter os tamanhos atuais.

#### Scenario: Janela de 2560 com a barra lateral aberta
- **WHEN** uma tela é exibida numa janela de 2560 px com a barra lateral de 252 px
- **THEN** o conteúdo vai de 32 px depois da barra até 32 px antes da borda direita
- **AND** não há faixa vazia entre o último bloco e a margem direita

#### Scenario: Barra lateral recolhida
- **WHEN** a pessoa recolhe a barra lateral numa janela de 1920 px
- **THEN** o conteúdo passa a ocupar os 176 px liberados
- **AND** nenhum bloco perde o estado que tinha

#### Scenario: Aviso ou ajuda em tela larga
- **WHEN** um aviso, uma nota ou um texto de ajuda que cabe em uma linha é exibido numa área de 2244 px
- **THEN** ele ocupa uma linha só, sem quebra

#### Scenario: Leitura longa em tela larga
- **WHEN** a análise da IA é exibida numa área de 2244 px
- **THEN** a linha do texto não passa de 680 px

#### Scenario: Painel lateral em tela larga
- **WHEN** um painel lateral é aberto numa janela de 2560 px
- **THEN** ele tem 960 px, como hoje

### Requirement: Telas conferidas em seis larguras
Toda tela com rota MUST ter teste de montagem em 390, 768, 1200, 1440, 1920 e 2560 px, nos temas escuro e claro, com valores visíveis e ocultos. O teste MUST falhar se houver estouro de layout, se o conteúdo não alcançar a margem direita da área útil ou se um aviso, uma ajuda ou uma nota ficar preso na largura de leitura.

#### Scenario: Tela com largura fixa
- **WHEN** uma tela limita o conteúdo a uma largura fixa e o teste a monta em 2560 px
- **THEN** o teste falha e nomeia a tela

#### Scenario: Texto ampliado em tela larga
- **WHEN** uma tela é montada em 1920 px a 150% e em 2560 px a 200%
- **THEN** nenhum texto é cortado e nenhum bloco se sobrepõe a outro
