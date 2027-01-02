# Contribuir

Para quem quer criar, mudar ou retirar uma peça do Design System. Ao fim, você sabe se ela cabe, quem decide e o que entregar junto.

## Quem decide

| Mudança | Quem decide |
|---|---|
| Direção: cor, fonte, forma, tom, o que é oculto | O responsável pelo produto, antes do código |
| Exceção a um padrão | O responsável. Ela entra em [Exceções aprovadas](padroes/excecoes.md) |
| Componente, variante ou medida dentro da direção | Quem implementa, com a imagem no PR |

Mudança que altera o que a pessoa vê ou faz começa por uma [mudança OpenSpec](../guias/mudanca-openspec.md). Correção de defeito não precisa.

## Antes de criar

1. Abra [o catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/). A peça pode já existir com outro nome.
2. Veja se uma variante ou uma composição resolve.
3. Confira as regras:

| Peça | Entra quando |
|---|---|
| Componente | Duas telas precisam dele. Antes disso, ele mora na funcionalidade |
| Variante | Uma tela real a usa. Variante sem uso sai |
| Token | Nenhum existente descreve o papel. Valor usado uma vez é uma constante do componente, com nome |

O nome é `Cnt` mais um substantivo em inglês.

## Criar um componente

1. Escreva em `lib/core/widgets/`, só com tokens do tema. Trate foco, teclado, toque, texto ampliado, movimento reduzido e, se há valor pessoal, [valores ocultos](conteudo/valores-ocultos.md).
2. Acrescente a história em `lib/widgetbook/stories/`, com as variantes e os estados numa prancha só. Parte que só existe junto dele vai em `covers`. Ver [Usar o catálogo](../guias/widgetbook.md#acrescentar-um-componente).
3. Gere as imagens pelo workflow. Nunca fora do Linux. Ver [Atualizar as imagens de referência](../guias/imagens-de-referencia.md).
4. Escreva a página, a partir do [modelo](_modelo-componente.md). Como fazer está no [começo](index.md#escrever-a-página-de-um-componente).
5. Teste o comportamento que a imagem não mostra.
6. A peça cria uma ação nova da pessoa? Então ela é medida: [Criar um evento de medição](../guias/novo-evento-de-medicao.md).

## Criar uma variante

O mesmo, menos a página nova: a variante entra na história que já existe e na tabela "Variantes" da página. Diga quando escolher essa, e não as outras.

## Criar ou mudar um token

1. Mude em `lib/core/theme/`. O contrato e as tabelas são gerados dele: não edite nenhum dos dois à mão.
2. Publique o contrato:

   ```bash
   flutter test tool/design/publish_tokens.dart
   ```

3. Gere as tabelas da documentação:

   ```bash
   node tool/docs/ds_tokens.cjs --update
   ```

4. Cor nova passa pelo verificador de paleta, nos quatro temas.
5. Mudança de valor vai num PR próprio, com as imagens que ela alterou.

## Retirar

1. Marque com `@Deprecated` e diga o substituto.
2. Troque os usos.
3. Na entrega seguinte, apague o código, a história, as imagens e a página.

## O que o CI confere

| Comando | O que barra |
|---|---|
| `node tool/design/catalog_check.cjs` | Componente sem história ou sem imagem |
| `node tool/design/literals_check.cjs` | Cor, letra, espaço ou duração escritos à mão |
| `node tool/design/material_check.cjs` | Controle genérico do Material no lugar do nosso |
| `node tool/docs/ds_check.cjs` | Componente sem página, página sem seção e nome que não existe no código |
| `node tool/docs/links_check.cjs` | Link quebrado |

Os de estilo comparam com um inventário que só diminui: o que já existia passa, e nada novo entra. A lista completa está em [Verificadores](../referencia/verificadores.md).

## Escrever a documentação

- A página descreve o que existe no código. Se divergir, vale o código, e a página é corrigida.
- Regra num lugar só. As outras páginas apontam para ela.
- Exemplo com número inventado. O repositório é público: nenhum valor, quantidade ou nome de uma carteira real.
- Problema que fica para depois vira uma linha em [Pendências](pendencias.md). Resolvido, a linha sai.

Conferido em 2027-01-02.
