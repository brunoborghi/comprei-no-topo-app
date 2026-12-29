# Manifesto de backup privado v1

O identificador vem de coverage.resetPreview na leitura autenticada. É o SHA-256 hexadecimal do token da 02, com caminhos e versões dos documentos, inclusive o perfil. Não substitui autenticação. A rota usa o titular do token autenticado, nunca um caminho recebido do cliente.

## Ciclo

1. Conferir coverage.revision e resetEnabled. O servidor exige projeção current. Em carteira legada, reconciliar primeiro. Enviar POST /api/v1/portfolio/reset com Idempotency-Key igual à prévia, X-Expected-Revision igual à revisão e corpo `{"confirmPhrase":"ZERAR"}`. Sem esses cabeçalhos o servidor recusa o reset, inclusive em cliente antigo.
2. Persistir users/{uid}/portfolioBackups/{id} e parts/{000000…}. Cada parte e o respectivo progresso avançam juntos. Para retomar, confirmar novamente a mesma prévia. Nenhum delete durante a preparação.
3. GET /api/v1/portfolio/reset/{id} devolve o estado mínimo. Exemplo sintético de interrupção, com sete dias apenas como fixture.

```json
{
  "id":"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
  "revision":1,
  "status":"preparing",
  "expiresAt":"2026-12-30T12:00:00Z",
  "counts":{"transactions":850,"assets":1,"customProducts":1,"corporateEventOverrides":1,"consolidated":1},
  "progress":{"transactions":400,"assets":0,"customProducts":0,"corporateEventOverrides":0,"consolidated":0}
}
```

O documento privado acrescenta ownerId, version 1, parts e checksum. Cada parte contém ownerId, checksum e items com group, id e data nativos. O SHA-256 usa representação tipada de mapas ordenados ordinalmente, listas em ordem original e tipos escalares. O selo vincula id, revisão, prazo em milissegundos e hashes ordenados. As contagens e o progresso são confrontados separadamente com os itens recuperados. Não é uma assinatura contra alteração por um administrador do banco.

4. Ler novamente a origem e reconstituir em memória isolada. Validar titular, revisão, sequência, chaves únicas, coleções, conteúdo por documento e validade. Publicar cleared, revisão R+1, restoreId e exclusões em uma transação. Se a confirmação se perder, consultar o estado sem repetir a gravação.
5. Com a carteira ainda vazia na revisão R+1, POST /api/v1/portfolio/reset/{id}/restore com `{"confirmPhrase":"RESTAURAR"}`. Revalidar a cópia isolada e usar criação condicional. A transação confirma restored e revisão R+2. Nova consulta ou repetição não repõe dados uma segunda vez.

## Matriz de escopo

| Origem | Reset | Restauração |
| --- | --- | --- |
| transactions, assets, customProducts, corporateEventOverrides | Copiar e excluir documentos diretos | Recriar IDs e campos nativos, inclusive notas de lançamento e campos adicionais compatíveis |
| consolidated/summary | Copiar e excluir | Repor valores da projeção previamente atual e recalcular projectionRevision |
| consolidated/revision | Preservar contador e avançar, marcar reset e restoreId | Avançar, repor contagens e remover vínculo ativo |
| Perfil, classTargets, cerradoNotes, tema, densidade, máscara, listas, preferências, identidade, permissões | Preservar no lugar | Nunca importar nem sobrescrever |
| priceAlerts, operations, snapshots de mercado, outros documentos e subcoleções | Preservar | Não reproduzir nem apagar |
| portfolioBackups e parts | Manter privados | Validar, manter para conferência e retenção |

A ação não exclui a conta. A resposta normal mantém cleared, deletedCounts, backup e resetAt. O JSON portátil da sessão é a projeção anterior da API, não contém o arquivo privado integral e não é aceito como entrada da restauração. A consulta de estado após resposta perdida não retransmite esse JSON.

## Limites e retenção

Máximo de 400 itens e orçamento de 600.000 bytes de representação canônica por parte. O total acima de 6.000.000 bytes é recusado antes de criar a cópia. São margens conservadoras, não uma medição do tamanho do commit com índices. Tipos não suportados interrompem a preparação. Documento com ownerId divergente é rejeitado. Campos sem ownerId em documentos legados ficam vinculados pelo caminho privado.

Portfolio__ResetEnabled ausente ou diferente de true e ausência de Portfolio__ApprovedRetentionDays entre 1 e 365 bloqueiam novas exclusões. O intervalo é um limite técnico. Nenhum prazo de produção foi aprovado. A expiração bloqueia acesso, retomada e restauração. Uma preparação vencida exige nova revisão. Não há expurgo automático. Antes de ativar, aprovar prazo, gastos e exclusão física de partes e manifesto, inclusive cópias abandonadas. Remover o pai sozinho não limpa as partes. Em indisponibilidade, desativar o reset e manter consulta e restauração instaladas.

Alternativa se não houver orçamento para armazenamento adicional — manter bloqueado até implementar exportação local integral tipada, download, reenvio para verificação isolada e prova de equivalência com a revisão antes da exclusão. O exportador atual não satisfaz essa condição.
