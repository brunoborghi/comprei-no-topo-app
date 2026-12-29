# E05 · Autoridade da carteira no Flutter

## Why

O cadastro de produtos usava o SDK do Firestore e as demais operações liam o livro da API. Uma compra em outro dispositivo podia chegar sem o produto. Fluxos independentes de gravação também disputavam a mesma revisão.

## What Changes

- Usar a API autenticada para toda a carteira. Retirar o caminho alternativo pelo SDK e a leitura de metas pelo perfil.
- Reservar uma fila por titular compartilhada entre o painel e a importação. Separar a assinatura, a atualização de cotações e os comandos.
- Exigir recibos de produtos, lançamentos, desfazer, valuation e reconciliação. Conservar a recuperação pelo manifesto de importação e pela identificação da transferência.
- Preservar a revisão das metas, os dados de ajustes e a persistência local isolada de testes de convidado.

## Impact

A ativação exige a API com os comandos versionados e a reconciliação dos dois bancos. A tela de entrada continua exigindo autorização. A entrega local não altera agendas, regras implantadas nem a frequência de consultas.
