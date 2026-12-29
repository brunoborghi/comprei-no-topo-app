## Cliente

- [x] Reproduzir a corrida entre reconciliação e compra e a perda de intenção durante o desfazer.
- [x] Extrair leitura, cotações e comandos, compartilhar a fila com o importador e conferir a injeção gerada.
- [x] Retirar o adaptador financeiro do SDK e o campo de metas do perfil de autenticação.
- [x] Cobrir cadastro nos dois formulários, compra em outro cliente, recibo perdido, sessão trocada, ajuste incompatível e reset com prévia antiga.
- [x] Conferir a trava Web no Chrome, a análise estática, a suíte local e a compilação Web.

## Ativação

- [ ] Validar os dois bancos reconciliados por titular e a negativa do SDK no ambiente de destino.
- [ ] No corte autorizado, confirmar o fluxo entre clientes, a criação e leitura do produto, os recibos, a exportação e a restauração. Os ensaios locais usam clientes HTTP independentes e duas filas no Chrome.

[Guia de validação](../../../../docs/e05-autoridade.md)
