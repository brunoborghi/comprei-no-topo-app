## ADDED Requirements

### Requirement: Integração sem exigir ramo atualizado
O ruleset `protect-main` MUST exigir o check `CI (Flutter Analyze & Test)` aprovado e MUST NOT exigir que o ramo do Pull Request contenha a ponta da `main`. A esteira de deploy MUST executar a verificação completa antes de publicar todo merge cujo conteúdo não seja idêntico ao verificado no Pull Request.

#### Scenario: Pull Request aprovado atrás da main
- **GIVEN** um Pull Request com a CI aprovada e o ramo atrás da `main`
- **WHEN** o merge é solicitado
- **THEN** o GitHub aceita o merge sem pedir atualização do ramo

#### Scenario: Publicação de merge não verificado
- **GIVEN** um merge em `main` vindo de um Pull Request que não continha a `main` anterior
- **WHEN** a esteira de deploy é executada
- **THEN** a verificação completa roda e a publicação só ocorre se ela for aprovada

#### Scenario: Main quebrada
- **GIVEN** um merge em `main` cuja verificação completa falha
- **WHEN** a esteira de deploy termina
- **THEN** nada é publicado e existe uma issue aberta com o rótulo `main-quebrada`, o SHA e o link da execução

#### Scenario: Main recuperada
- **GIVEN** uma issue `main-quebrada` aberta
- **WHEN** a verificação de um merge posterior é aprovada
- **THEN** a issue é fechada

### Requirement: CI seletiva por caminho
A CI de Pull Request MUST executar os testes Dart, as imagens de referência, a integração e o build Web só quando algum arquivo alterado estiver fora da lista de documentação, e os testes do módulo Android só quando o módulo ou o que ele consome mudar. Na falha ao determinar os arquivos alterados, a CI MUST executar tudo. O check obrigatório MUST falhar quando um job necessário for pulado.

#### Scenario: Pull Request só de documentação
- **GIVEN** um Pull Request que altera só arquivos de `docs/` e `openspec/changes/`
- **WHEN** a CI é executada
- **THEN** só os verificadores Node rodam e o check obrigatório é aprovado

#### Scenario: Documentação e código no mesmo Pull Request
- **GIVEN** um Pull Request que altera `docs/` e um arquivo de `lib/`
- **WHEN** a CI é executada
- **THEN** a suíte completa de código roda

#### Scenario: Contrato alterado
- **GIVEN** um Pull Request que altera só `openspec/contracts/`
- **WHEN** a CI é executada
- **THEN** a suíte completa de código roda

#### Scenario: Job necessário pulado
- **GIVEN** um Pull Request com código alterado
- **WHEN** um job de teste termina como pulado
- **THEN** o check obrigatório falha

#### Scenario: Verificação da main
- **GIVEN** a esteira de deploy chamando a CI
- **WHEN** a CI é executada
- **THEN** todos os jobs rodam, sem seleção por caminho

### Requirement: Grupos de teste balanceados por duração
A divisão dos arquivos de teste entre os grupos da CI MUST usar a duração registrada de cada arquivo e MUST ser a mesma para a mesma entrada. Todo arquivo de teste MUST constar no relatório de algum grupo.

#### Scenario: Divisão determinística
- **GIVEN** a mesma lista de arquivos e o mesmo arquivo de tempos
- **WHEN** a divisão é calculada duas vezes
- **THEN** os grupos são idênticos

#### Scenario: Arquivo de teste novo
- **GIVEN** um arquivo de teste sem tempo registrado
- **WHEN** a divisão é calculada
- **THEN** o arquivo entra em exatamente um grupo

#### Scenario: Arquivo não executado
- **GIVEN** um arquivo de teste ausente de todos os relatórios
- **WHEN** o job final confere os relatórios
- **THEN** o check obrigatório falha
