# Entregar uma mudança

Para quem vai abrir um PR no app. Ao fim, você sabe o caminho do pedido até o merge e o que o aceite exige.

## Pré-requisito

O ambiente do [Primeiro dia](../comecar/primeiro-dia.md). Para mudar comportamento, contrato ou arquitetura, uma [mudança OpenSpec](mudanca-openspec.md) aberta. Correção que devolve o comportamento já especificado não precisa dela.

## Do pedido ao teste

1. Crie o ramo a partir da `main` atual:

   ```bash
   git fetch origin
   git switch -c fix/<assunto> origin/main
   ```

2. Delimite os estados afetados, dados exibidos, titular, critério de saída e comportamento em caso de erro. Para uma correção, escreva o teste que reproduz a falha.
3. Trace a ação da interface até o adaptador. No caminho de volta, traduza o DTO, a unidade, os nulos, a revisão e os erros antes de expor o estado.
4. Preserve rotas, gestos, atalhos, temas, modo de privacidade e contratos. Se o contrato mudar, atualize o OpenSpec antes do código e confira a mesma captura nos dois repositórios.
5. Mude o mínimo de camadas necessário.
6. Se a entrega cria ou muda tela, camada, ação ou Bloc, ela traz a medição. Ver [Criar um evento de medição](novo-evento-de-medicao.md).
7. Se o que a pessoa lê em `docs/` deixou de ser verdade, corrija a página no mesmo PR.

O que cada camada pode conhecer está em [Limites e dependências](../arquitetura/limites-e-dependencias.md).

## Aceite

- O cenário esperado e a falha que motivou a mudança têm teste.
- Operação privada: teste conta A, logout durante a operação e conta B, inclusive retornos tardios.
- Número financeiro: teste moeda, escala, precisão, período e valores ausentes.
- Tela: confira as larguras, os dois temas, o teclado, o texto ampliado e os valores ocultos.
- Nenhuma ocorrência nova num inventário. Corrija a dependência na origem e inclua um teste de regressão.

## Antes do push

1. Rode o que falha rápido:

   ```bash
   node tool/architecture/check.cjs
   node tool/contracts/check.cjs
   node tool/design/literals_check.cjs
   node tool/design/catalog_check.cjs
   node tool/design/material_check.cjs
   node tool/analytics/check.cjs
   node tool/docs/links_check.cjs
   flutter analyze
   ```

2. Rode os [testes](testar.md) da área.
3. Junte as correções da rodada num push só. Cada push cancela a CI em curso e recomeça do zero.

Os dois primeiros precisam do `js-yaml` no `NODE_PATH`. O que cada verificador garante está em [Verificadores](../referencia/verificadores.md).

## Abrir o PR

1. Envie o ramo e abra o PR para a `main`:

   ```bash
   git push -u origin fix/<assunto>
   gh pr create --base main
   ```

2. Preencha o [modelo](../../.github/pull_request_template.md): o que muda e por quê, a mudança OpenSpec, a medição, os testes e os riscos que ficaram. Anexe capturas quando a tela mudar, sempre com dados fictícios.
3. Acompanhe a CI:

   ```bash
   gh pr checks --watch
   ```

4. Se só as imagens de referência falharem e a mudança for intencional, siga [Atualizar as imagens de referência](imagens-de-referencia.md).

O que a CI roda depende dos arquivos do PR: ver [esteira](esteira.md#o-que-a-ci-roda-em-cada-pr).

## Como conferir

- O check `CI (Flutter Analyze & Test)` está verde. Ele é o obrigatório na [proteção da main](proteger-a-main.md).
- Depois do merge, autorizado pelo titular, o workflow `Deploy Flutter Web to Render (deploy/web)` termina verde. Se a verificação da `main` falhar, nada é publicado e uma issue `main-quebrada` é aberta.
- A mudança aparece no app publicado. Evento novo é conferido no [DebugView](medicao.md#ver-no-debugview).

Conferido em 2027-01-02.
