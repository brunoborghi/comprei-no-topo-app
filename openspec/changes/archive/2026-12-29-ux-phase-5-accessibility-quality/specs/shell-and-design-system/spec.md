## ADDED Requirements

### Requirement: Qualificação de acesso multimodal
As jornadas SHALL ser operáveis por toque, teclado e leitor de tela.

#### Scenario: Auditoria por plataforma
- **WHEN** a interface alterna tema, teclado virtual, zoom, foco e escala de 200%
- **THEN** conteúdo essencial reflui, foco segue ordem lógica, contraste é medido e TalkBack e VoiceOver anunciam nomes e estados sem duplicação

#### Scenario: Privacidade
- **WHEN** o modo de ocultação é ativado
- **THEN** valores pessoais ficam ocultos também na semântica, dicas e conteúdo de apoio. Indicadores públicos continuam disponíveis

#### Scenario: Saída pelo teclado sem contornar uma gravação
- **WHEN** a pessoa pressiona Escape em Arquivos ou Lançamento
- **THEN** o painel atual permite retornar quando livre, preserva bloqueios durante gravação e não envia dados por causa do atalho

#### Scenario: Navegação com foco visível
- **WHEN** a pessoa percorre o cabeçalho nos dois temas
- **THEN** a busca tem um único nome, o foco contrasta pelo menos 3 para 1 com o controle e a marca lateral identifica a Visão Geral

#### Scenario: Prévia do lançamento em largura estreita
- **WHEN** o ativo tem uma cotação disponível e o espaço não comporta nome, valor e ação
- **THEN** a prévia se reorganiza em linhas com a ação Usar alcançável sem cortar a cotação
