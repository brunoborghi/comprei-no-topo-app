# E06 · Adoção e reversão da carteira

**Aceite local em 27/12/2026.** Registrar o [formato persistido](../../../contracts/firestore-contract.json) escolhido pela API por titular. Sem marcador, conservar os documentos individuais. Com `ledgerLayout=1`, conservar as linhas e os IDs dentro de blocos diários limitados por tamanho e quantidade. A conversão administrativa e o retorno ao formato individual preservam revisão financeira, comandos confirmados e progresso de importação.

- Se a troca estiver incompleta, suspender a consulta do livro. Após a publicação, rejeitar cursor, prévia e base de escrita anteriores.
- Ao paginar, restaurar ou exportar, manter preços, quantidades, revisões, identificadores e totais lógicos. O Flutter continua usando apenas a API. Nenhuma nova permissão, rota ou dependência no cliente.
- Validar com as [capturas individuais e em blocos](../../../../docs/e06-leituras.md#adoção-e-reversão-por-titular), o comparador de contrato e a suíte de arquitetura. Reverter por titular sobre a revisão mais recente. A publicação depende de uma janela própria.
