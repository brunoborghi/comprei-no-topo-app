## ADDED Requirements

### Requirement: Contrato visual dos controles de consulta
Os controles SHALL preservar alinhamento e alvos de interação nos dois temas.

#### Scenario: Resultados ordenáveis
- **WHEN** a tabela muda ordenação ou vira cartão
- **THEN** o botão, o foco e o fundo selecionado ocupam a largura da coluna com ao menos 48 dp de altura, seta e título têm respiro, Ações alinha com os comandos, o indicador ativo permanece identificável e a paginação continua operável

#### Scenario: Limpeza em lista rolada
- **WHEN** a pessoa aplica filtros e limpa aos 80 ms ou toca aos 315 ms no alvo observado aos 285 ms
- **THEN** um toque restaura a contagem sem perder filtros. O alvo varia menos de 1 dp e rótulos e ajuda não se sobrepõem

### Requirement: Carregamento contextual por superfície
Cada variante aprovada SHALL refletir a geometria do conteúdo e respeitar redução de movimento.

#### Scenario: Primeira carga
- **WHEN** a seção ainda não tem dados
- **THEN** título e controles permanecem disponíveis, há um anúncio de carga e a variante sem movimento não anima

#### Scenario: Skeleton oficial
- **WHEN** Explorar Ativos, Meus Ativos, Proventos e Extrato, Notícias ou Calendário aguarda a primeira resposta
- **THEN** a tela usa a variante de CntAreaSkeleton disponível em Feedback, com dois pulsos em 4,8 segundos e versão estática para redução de movimento

#### Scenario: Atualização
- **WHEN** o mesmo recorte já possui conteúdo
- **THEN** os dados permanecem visíveis com indicação de atualização e a transição para erro ou vazio encerra o skeleton

### Requirement: Cobertura do catálogo financeiro
O Widgetbook SHALL permitir inspeção de controles, entradas, seleção, gráficos, cartões, navegação, feedback e painéis com dados sintéticos.

#### Scenario: Densidade compacta
- **WHEN** o catálogo alterna paleta, escala e largura
- **THEN** seleção, foco e máscara continuam legíveis, alvos de ação têm ao menos 44 dp e a barra de busca reserva 48 dp

#### Scenario: Biblioteca de componentes do roadmap 2.2
- **WHEN** o catálogo padrão é aberto
- **THEN** Fundamentos, Ações, Formulários, Dados financeiros, Visualização, Navegação, Feedback e Sobreposições têm entradas próprias em português
- **AND** Busca e filtros reúne cinco áreas, Feedback reúne os cinco skeletons oficiais e telas históricas exigem a opção CATALOG_LEGACY
- **AND** trocar de exemplo restaura seu estado inicial e o tema e a largura escolhidos se aplicam aos painéis

#### Scenario: Exemplos operáveis
- **WHEN** a pessoa altera opções, informa data, cancela um diálogo, troca de página ou tenta recuperar uma consulta
- **THEN** a prévia reflete a ação sem gravação e o erro do campo de data desaparece após seleção válida

### Requirement: Cobertura visual da biblioteca
O Widgetbook SHALL apresentar os oito grupos em mobile e desktop nos temas claro e escuro.

#### Scenario: Comparação por exemplo
- **WHEN** a matriz é gerada
- **THEN** cada exemplo dos oito grupos possui quatro capturas e acesso ao respectivo cenário interativo.

### Requirement: Integridade e exploração dos gráficos
A visualização SHALL preservar dados, datas, lacunas e privacidade em todas as formas de consulta.

#### Scenario: Ampliação e consulta
- **WHEN** a pessoa amplia uma série cartesiana com mais de seis pontos e navega entre períodos
- **THEN** a escala vertical permanece estável, a seleção corresponde à data original e a lista apresenta os mesmos valores respeitando a máscara ativa.

#### Scenario: Dados incompletos
- **WHEN** há observações ausentes, posições zeradas ou histórico insuficiente
- **THEN** a linha preserva lacunas, a rosca omite fatias sem participação e o minigráfico sem histórico suficiente exibe travessão.

#### Scenario: Comparação entre exercícios
- **WHEN** a carteira fornece dois exercícios para comparação
- **THEN** as legendas usam os anos recebidos.

### Requirement: Recuperação por superfície
A tela SHALL distinguir uma falha de um resultado vazio e oferecer nova tentativa.

#### Scenario: Atualização falha
- **WHEN** uma atualização falha após uma consulta bem-sucedida
- **THEN** o conteúdo anterior permanece visível com aviso e nova tentativa
- **AND** falhas das manchetes e do calendário são independentes

### Requirement: Raios semânticos
O tema SHALL publicar raios no contrato visual e no Widgetbook.

#### Scenario: Alternância dos temas
- **WHEN** a pessoa troca de tema
- **THEN** elementos compactos, controles, painéis, cartões e diálogos preservam raios de 6, 8, 10, 14 e 18 dp respectivamente e a folha arredonda apenas o topo
