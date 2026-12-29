# E07 · Composição do Flutter

Retirar do núcleo compartilhado as decisões sobre os recursos que abrem telas e o tipo de densidade definido no perfil. Manter tokens, teclado, foco, destinos, modo de privacidade e autorização. Não alterar HTTP, Firestore ou DI.

- Dado um investidor autenticado, ao usar Ctrl+K ou ⌘K, preservar a busca e os comandos disponíveis. O acesso administrativo exige perfil autorizado.
- Dado o primeiro acesso ou o guia em diálogo, ao selecionar Lançar ou Importar, encaminhar ao mesmo fluxo usando o contexto de origem ainda montado. Fechar só o diálogo quando aplicável.
- Dada a preferência de densidade, preservar os valores do contrato e a opção confortável quando ausente.
- O verificador deve falhar com qualquer vínculo de um controle de core para uma funcionalidade, para app ou para a composição de DI, inclusive por reexportação. Apenas arquivos de composição podem registrar funcionalidades.

## Resultado local de 26/12/2026

A barra mudou de pasta com conteúdo preservado. Os destinos de primeiro acesso passaram para o escopo autenticado e para o Widgetbook. Os atalhos e a visibilidade dos comandos continuam sob o mesmo roteador. Nenhum token, contrato de dados, dependência de pacote ou arquivo gerado mudou.

O verificador falhou nas 12 ocorrências originais e passou depois de eliminar apenas essas linhas. Quatro mutações em cópia isolada foram recusadas pelo comando usado no CI. Análise limpa, 76 testes focados, 1.370 testes unitários e de widgets e sete integrações com respostas sintéticas da API. Os focados fazem parte do total. O aceite completo das nove áreas da E07 segue aberto.

[Regra de composição](../../../../docs/arquitetura-e-design.md#composição-global-da-e07)
