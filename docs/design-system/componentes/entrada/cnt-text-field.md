# CntTextField

Campo de texto livre, com rótulo sempre à vista.

![CntTextField no tema claro: vazio, opcional, com limpar, sensível, com erro, somente leitura e desabilitado no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-text-field-claro.png#only-light)
![CntTextField no tema escuro: vazio, opcional, com limpar, sensível, com erro, somente leitura e desabilitado no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-text-field-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcnttextfield%2Festados)

## Anatomia

1. **Moldura** de [CntFieldWell](cnt-field-well.md), com rótulo e linha de apoio.
2. **Texto** ou, com o campo vazio, um **exemplo** em cinza.
3. **Botão no fim**, opcional: limpar, ou mostrar e ocultar.

## Variantes

| Opção | O que acrescenta | Quando escolher |
|---|---|---|
| `clearable` | Um X, só quando há texto | Campo que a pessoa costuma refazer |
| `sensitive` | Texto coberto e um botão de olho | Chave de acesso |
| `optional` | "(opcional)" no rótulo | O formulário grava sem ele |
| `maxLines` maior que 1 | O campo cresce com o texto | Anotação. Sem exemplo no catálogo |

## Estados

| Estado | O que muda |
|---|---|
| Foco, erro e cursor | Os de [CntFieldWell](cnt-field-well.md) |
| Somente leitura (`readOnly`) | Cadeado e fundo cinza. O texto pode ser copiado |
| Desabilitado (`enabled` falso) | Esmaece e sai da ordem do Tab |

## Quando usar e quando não usar

Use para:

- nome, observação e qualquer texto sem formato fixo.

Não use para:

- dinheiro, percentual ou quantidade: use [CntNumberField](cnt-number-field.md);
- procurar numa lista: use [CntSearchField](cnt-search-field.md);
- escolher um ativo: use [CntCombobox](cnt-combobox.md);
- data: use [CntDateField](cnt-date-field.md).

## Conteúdo

- O exemplo não substitui o rótulo, porque some quando a pessoa digita.
- Valide em `onBlur`, ao sair do campo, e não a cada tecla.
- O erro diz o que corrigir: "Use ao menos três letras."

## Acessibilidade

- **Teclado:** Tab entra no campo e depois no botão do fim, se houver.
- **Leitor de tela:** lê o rótulo e o texto. Os botões dizem o campo: "Limpar Corretora", "Mostrar Chave de acesso".
- **Alvo de toque:** 48 px de altura no celular.
- **Erro:** a linha da mensagem já está reservada, e o formulário não pula.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `body` no texto.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textTertiary` no exemplo e `textSecondary` nos botões.
- [Medidas](../../fundamentos/_gerado/size.md): `iconSm`.

A moldura usa os tokens de [CntFieldWell](cnt-field-well.md).

## Código

- Componente: [cnt_text_fields.dart](../../../../lib/core/widgets/cnt_text_fields.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntTextField(
  label: 'Corretora',
  hint: 'Nome da corretora',
  controller: broker,
  clearable: true,
  error: brokerError,
  onBlur: validateBroker,
)
```

## Relacionados

- [CntNumberField](cnt-number-field.md): o mesmo campo, para números.
- [CntFieldWell](cnt-field-well.md): a moldura.

Conferido em 2027-01-02.
