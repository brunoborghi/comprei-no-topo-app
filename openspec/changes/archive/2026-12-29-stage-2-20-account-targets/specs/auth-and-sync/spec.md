## ADDED Requirements

### Requirement: Metas, notas, alertas e estado de sincronização
A sincronização SHALL preservar autoria e versão por carteira, aceitar somente alocação válida após arredondar e sinalizar conflitos e falhas parciais.

#### Scenario: Duas sessões editam o mesmo mapa e uma salva com revisão antiga
- **WHEN** duas sessões editam o mesmo mapa e uma salva com revisão antiga
- **THEN** a segunda recebe conflito com versão atual sem perda silenciosa e a soma inválida não é persistida

#### Scenario: Há login válido e o serviço de preferências falha
- **WHEN** há login válido e o serviço de preferências falha
- **THEN** a interface distingue acesso, leitura da carteira e última sincronização sem expor nota de outro proprietário

#### Scenario: Arredondamento e confirmação
- **WHEN** uma alocação passa antes de arredondar mas falha com a precisão homologada
- **THEN** servidor e cliente rejeitam o mesmo caso e preservam o mapa confirmado anterior
