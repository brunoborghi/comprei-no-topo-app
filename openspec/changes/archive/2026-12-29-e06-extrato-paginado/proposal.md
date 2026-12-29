## Why

O extrato carrega a carteira inteira a cada página. Precisamos limitar as leituras mantendo os totais globais e a exportação.

## What Changes

- Em movimentos sem filtros ou com período, a API pode ler somente a janela pedida e usar totais diários da mesma publicação.
- As consultas que exigem o livro completo continuam identificadas nas medições.
- O app mantém a rota e os parâmetros. Cursores e identificadores de consulta permanecem opacos.

## Impact

Campo opcional exclusivo da API em consolidated/revision, sem migração. A confirmação de um comando grava a projeção junto com o estado. Não há consulta do Flutter ao banco.
