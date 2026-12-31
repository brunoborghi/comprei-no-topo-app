# Como entregar uma mudança em Flutter

Vale para quem desenvolve, revisa ou gera código com qualquer assistente. Leia [AGENTS.md](AGENTS.md) e [o projeto OpenSpec](openspec/project.md). A CI executa as verificações objetivas. O autor apresenta as evidências que dependem de julgamento ou ambiente externo.

## Antes de mexer no código

1. Identifique a capacidade, o dono da escrita e os consumidores. Para alterar comportamento, registre proposta, cenários de sucesso e falha e tarefas em `openspec/changes/<nome>`. Para correção, mostre um teste falhando pelo motivo certo. Use o mesmo nome nos dois repositórios se a entrega for conjunta.
2. Descreva o dado sensível, quem pode vê-lo, como o sistema nega o acesso, o custo em chamadas e a reversão. Mantenha mudanças pequenas, com uma responsabilidade por unidade e nomes do domínio. Preserve o comportamento ao extrair código. Remova duplicação e código morto, trate falhas explicitamente e evite abstrações sem consumidor.
3. Confirme contratos, tema e [regras de arquitetura e design](docs/arquitetura-e-design.md). A API decide os números da carteira. A interface distingue zero, indisponível e parcial.

## Evidência por impacto

| Mudou | Prova exigida na revisão |
|---|---|
| Dependências ou estado | Domínio Dart puro, DTO no adaptador, serviços na composição, BLoC ou Cubit com dono, cancelamento, descarte e resposta atrasada testados. Sem cálculo financeiro ou rede em `build` |
| Interface | Usar tema e componente Cnt, atualizar catálogo e revisar diferenças uma a uma. Dois temas, larguras abaixo de 768, entre 768 e 1199 e a partir de 1200, texto ampliado, teclado, leitor de tela, movimento reduzido e privacidade. Informar navegador e aparelho realmente usados |
| Sessão | Login confirmado em `/api/auth/me`, UID esperado e banco nomeado. Testar A → logout → B durante a operação, revogação, cache e resultado tardio. Nenhuma chave de provedor no cliente |
| Rede ou números | Comparar a captura da API, unidade, moeda, período, arredondamento e nulos. Exercitar erro, retomada e repetição sem duplicar comandos |
| CI ou controles | Testar falha e caminho válido. Não elevar referência, desativar regra, ignorar teste, esconder aviso ou substituir imagem para obter aprovação. Mudança de política exige justificativa, risco, prova alternativa e revisão explícita |

Nenhum token, chave, dado de conta, documento ou valor privado em repositório, log, imagem ou artefato. A checagem do índice procura nomes sensíveis e blocos de chave privada. Ela não detecta toda forma de segredo. Revise o diff e o conteúdo dos relatórios.

## Validação

Feedback local rápido na raiz, com Node 22, OpenSpec 2.4.1 e js-yaml 5.6.1 no NODE_PATH. Para o teste de arquivos sensíveis, prepare no índice apenas os arquivos que pretende entregar.

```sh
openspec validate --all --strict
node tool/architecture/check.cjs
node --test tool/ci/*.test.cjs
node tool/design/literals_check.cjs
node tool/design/catalog_check.cjs
node tool/design/material_check.cjs
node tool/design/widget_tokens.cjs
node tool/contracts/check.cjs
node --test tool/contracts/check.test.cjs
flutter pub get --enforce-lockfile
flutter analyze --no-pub
```

Para aceite, siga [o roteiro de contratos e testes](tool/contracts/README.md), incluindo a conferência com a API, e [E10](docs/e10.md). O [workflow](.github/workflows/ci-pr.yml) define o conjunto completo. Todo PR passa por ele, inclusive documentação. A publicação depende de código idêntico ao PR atualizado com CI aprovada ou de uma nova CI completa. Nunca execute deploy para testar um PR.

No PR, associe cenário → teste → resultado e indique revisão, ambiente e limites. Use aprovado, falhou, não executado ou não aplicável com motivo. Só encerre a mudança após reconciliar as tarefas e atualizar a spec vigente.
