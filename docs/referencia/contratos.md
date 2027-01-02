# Contratos

Para quem lê ou muda um dado que passa entre o app, a API, o banco e a medição. Ao fim, você sabe onde está cada contrato, quem o confere e por onde começa uma mudança.

Os contratos moram em `openspec/contracts/`. Esta página não repete campo, rota nem token: abra o arquivo.

| Contrato | O que define | Como se atualiza | Quem confere |
|---|---|---|---|
| [openapi.yaml](../../openspec/contracts/openapi.yaml) | Rotas, corpos e erros que a API publica e o app consome | À mão, a partir do que a API responde | `tool/contracts/check.cjs`, contra a captura da API |
| [firestore-contract.json](../../openspec/contracts/firestore-contract.json) | Coleções, campos e limites do banco nomeado | À mão, junto com as regras do banco, que ficam na API | `tool/contracts/check.cjs` |
| [design-tokens.json](../../openspec/contracts/design-tokens.json) | Cores, tipografia, medidas e movimento | Gerado do tema: `flutter test tool/design/publish_tokens.dart`. Nunca à mão | `design_tokens_publication_test.dart`, na suíte de testes |
| [analytics-events.json](../../openspec/contracts/analytics-events.json) | Eventos, telas, parâmetros e propriedades da medição | À mão. O código sai dele, com `node tool/analytics/generate.cjs --update` | `tool/analytics/generate.cjs` e `tool/analytics/check.cjs` |

Os dois primeiros valem para os dois repositórios e têm um lugar só, aqui. Uma mudança da API que os altera inclui a tarefa de atualizá-los.

## A captura da API

`tool/contracts/contracts.runtime.json` é a cópia do que a API responde, igual nos dois repositórios. O SHA-256 dela fica em `tool/architecture/runtime.sha256`. Se a cópia mudar sem que o hash seja revisto, o verificador de arquitetura falha.

O que a captura não mostra, a história de cada rota e o roteiro da revisão conjunta estão em [tool/contracts/README.md](../../tool/contracts/README.md).

## Mudar um contrato

1. Abra a [mudança OpenSpec](../guias/mudanca-openspec.md) nos dois repositórios, se os dois mudam.
2. Atualize o contrato antes do código.
3. Revise a captura e o hash, se a resposta da API mudou.
4. Rode os verificadores da tabela. Para comparar com a API ao lado, na pasta irmã:

   ```bash
   node tool/contracts/check.cjs --api
   ```

5. Publique a API, e as regras do banco, antes do app que depende delas.

Conferido em 2027-01-02.
