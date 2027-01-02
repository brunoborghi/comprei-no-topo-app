# CntFieldWell

Moldura de qualquer campo: rótulo, controle e linha de apoio. Quase sempre ela já vem pronta dentro de um campo específico.

![CntFieldWell no tema claro: o poço normal com ajuda, com unidade, com erro, somente leitura e desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-field-well-claro.png#only-light)
![CntFieldWell no tema escuro: o poço normal com ajuda, com unidade, com erro, somente leitura e desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-field-well-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntfieldwell%2Festados)

## Anatomia

1. **Rótulo**, acima. Em campo opcional, ganha "(opcional)".
2. **Dica** (`hint`), opcional, à direita do rótulo.
3. **Poço:** a caixa com borda, onde fica o controle.
4. **Unidade**, antes (`prefixText`) ou depois (`suffixText`) do valor.
5. **Linha de apoio**, abaixo: a ajuda ou, no lugar dela, o erro.

## Variantes

Uma forma só. A altura muda com o lugar: 48 px no celular, 40 no computador e 36 na densidade compacta.

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima | Borda mais forte |
| Foco | Borda violeta de 2 px e um halo suave em volta. O conteúdo não sai do lugar |
| Erro (`errorText`) | Borda vermelha, e a mensagem com ícone ocupa a linha da ajuda |
| Somente leitura (`readOnly`) | Cadeado no lugar da dica e fundo cinza |
| Desabilitado (`enabled` falso) | Tudo esmaece, com o rótulo |

## Quando usar e quando não usar

Use para:

- montar um campo que o catálogo ainda não tem;
- dar moldura a um [CntDropdown](cnt-dropdown.md).

Não use para:

- texto, número, busca ou data: use [CntTextField](cnt-text-field.md), [CntNumberField](cnt-number-field.md), [CntSearchField](cnt-search-field.md) ou [CntDateField](cnt-date-field.md);
- mostrar um dado que nunca se edita: use texto comum.

Na tela de várias linhas, `reserveMessage` guarda o lugar da mensagem. Assim o erro não empurra o formulário.

## Conteúdo

- O rótulo é um substantivo curto: "Preço", "Corretora".
- A ajuda diz o que o valor significa: "Preço pago por cota."
- O erro diz o que fazer: "Informe uma quantidade maior que zero."

## Acessibilidade

- **Teclado:** o poço não recebe foco. Quem recebe é o controle de dentro.
- **Leitor de tela:** lê o rótulo, "opcional" se for o caso, e a dica. O erro é anunciado quando aparece. Com `labelVisible` falso, o rótulo some da tela e continua sendo lido.
- **Alvo de toque:** 48 px de altura no celular.
- **Erro:** nunca depende só da cor, porque tem ícone e texto. Ao enviar, `focusInvalidField` leva o foco e a rolagem até o campo.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `fieldWell`, `elevated`, `borderStrong`, `borderControl`, `primary`, `primarySoft`, `negative`, `negativeSoft`, `textSecondary`, `textTertiary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `label` no rótulo e na unidade, e `caption` na dica e no apoio.
- [Medidas](../../fundamentos/_gerado/size.md): `controlLg`, `iconXs`.
- [Raio](../../fundamentos/_gerado/radius.md): `control`.
- [Traço](../../fundamentos/_gerado/stroke.md): `focus`, `emphasis`.
- [Densidade](../../fundamentos/_gerado/density.md): a altura do controle e a folga do rótulo.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `disabled`.

## Código

- Componente: [cnt_fields.dart](../../../../lib/core/widgets/cnt_fields.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntFieldWell(
  label: 'Preço',
  prefixText: r'R$ ',
  helperText: 'Preço pago por cota.',
  child: TextField(
    controller: price,
    style: context.cntText.body,
    decoration: CntFieldWell.innerDecoration(context),
  ),
)
```

## Relacionados

- [CntTextField](cnt-text-field.md): a moldura já com um editor de texto.
- [CntFieldPair](cnt-field-pair.md): dois campos lado a lado.

Conferido em 2027-01-02.
