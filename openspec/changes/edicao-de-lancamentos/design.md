# Design: Edição de lançamentos (app)

As regras do livro, os códigos e as alternativas descartadas estão em `docs/edicao-de-lancamentos.md`, na API. Aqui ficam as decisões do app.

- **Formulário próprio.** O registro busca ativo, guarda rascunho e cria produto. A correção não faz nada disso: o ativo, a classe e a moeda não mudam. Um modo a mais no registro aumentaria os dois caminhos.
- **Um lugar para as ações.** `TransactionActions` pertence a `assets` e o Extrato a recebe por `AssetDestinations`, como já recebe o Raio-X. A linha é procurada no livro pelo ID: um provento calculado não está lá e não mostra ações.
- **Bloqueio no app, decisão na API.** O app usa só o que o livro já traz: `externalId` preenchido ou grupo Conversão. Ele não distingue arquivo de extrato, porque o prefixo do emissor é configuração do servidor.
- **Revisão da confirmação.** O envio leva a revisão que estava na tela quando a confirmação abriu. Depois de um 409, 404 ou 428, o app relê a carteira sozinho, mantém o que foi digitado e pede outra confirmação. Ele nunca reenvia.
- **Resposta perdida.** Fica incerta e bloqueia novas gravações. A leitura seguinte consulta `operations/{id}` e confirma ou libera, como no registro.
- **Total.** Acompanha quantidade vezes preço só enquanto já era igual a essa conta. Um total informado à parte não muda sozinho.
- **Valores ocultos.** O formulário não abre os campos. Ele oferece mostrar os valores.
- **Sem desfazer.** Uma correção não oferece "Desfazer", porque desfazer aqui é excluir a linha.

## Limitação conhecida

O Raio-X aberto por cima de outra tela recebe a posição pronta. Depois de uma correção, a lista de movimentações muda na hora e o cartão de posição só muda ao reabrir. O registro feito a partir do Raio-X já se comporta assim.
