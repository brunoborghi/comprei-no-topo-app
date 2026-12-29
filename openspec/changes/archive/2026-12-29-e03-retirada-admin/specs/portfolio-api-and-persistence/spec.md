## ADDED Requirements

### Requirement: Administração restrita com operações manuais encerradas

A API MUST autorizar segundo a política anterior de cada rota antes de informar que a operação foi encerrada. O cliente MUST manter a área administrativa restrita, sem atalhos ou ações para esses fluxos.

#### Scenario: Cliente antigo tenta publicar dados
- **GIVEN** uma conta administradora com sessão vigente
- **WHEN** solicita por POST a prévia ou confirmação de proventos, ingestão de arquivos por qualquer alias ou atualização de snapshots
- **THEN** recebe 410 sem gravar ou pesquisar dados de mercado

#### Scenario: Conta sem permissão
- **WHEN** uma conta sem privilégio administrativo abre `/admin` ou tenta uma operação encerrada
- **THEN** a tela permanece restrita e a requisição autenticada recebe 403

#### Scenario: Administração autorizada
- **WHEN** a pessoa responsável abre `/admin`
- **THEN** pode consultar o estado da API sem opção de publicação manual
