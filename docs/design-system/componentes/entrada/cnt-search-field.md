# CntSearchField

Campo que filtra uma lista ou busca enquanto a pessoa digita.

![CntSearchField no tema claro: vazio com atalho, com texto, buscando, desabilitado e a versão sem borda](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-search-field-claro.png#only-light)
![CntSearchField no tema escuro: vazio com atalho, com texto, buscando, desabilitado e a versão sem borda](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-search-field-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntsearchfield%2Festados)

## Anatomia

1. **Lupa**, que vira um arco durante a busca.
2. **Texto** ou exemplo.
3. **Atalho** (`shortcut`), só com o campo vazio.
4. **Limpar**, só com texto.

## Variantes

| Forma | O que muda | Quando escolher |
|---|---|---|
| `CntSearchField` | Tem a borda e o fundo de um campo | No topo de uma lista |
| `CntSearchField.command` | Sem borda, mais alta, com letra maior | No topo de uma camada, como a barra de comandos |

## Estados

| Estado | O que muda |
|---|---|
| Buscando (`loading`) | O arco gira no lugar da lupa. O texto continua editável |
| Desabilitado | Esmaece |
| Foco | O de [CntFieldWell](cnt-field-well.md). A versão sem borda não desenha anel: o cursor de texto mostra o foco |

## Quando usar e quando não usar

Use para:

- filtrar o que está na tela;
- procurar no servidor com resultado logo abaixo.

Não use para:

- escolher um item e guardá-lo no campo: use [CntCombobox](cnt-combobox.md);
- busca junto de filtros: use [CntFilterBar](cnt-filter-bar.md), que já traz este campo.

## Conteúdo

- O exemplo diz o que se procura: "Buscar ativo".
- `label` dá outro nome ao campo no leitor de tela. Ele só aparece acima com `labelVisible`.

## Acessibilidade

- **Teclado:** Enter busca na hora. O desenho do atalho não liga a tecla: isso é de quem monta a tela.
- **Leitor de tela:** lê o rótulo ou, sem ele, o exemplo. A lupa, o arco e o atalho não são lidos.
- **Espera:** `onSearch` chega 300 ms depois da última tecla. Limpar e Enter valem na hora. `onChanged` chega a cada tecla.
- **Alvo de toque:** 48 px de altura no celular, e 52 na versão sem borda.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `body`, e `command` na versão sem borda.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textTertiary`, e `textSecondary` na versão sem borda.
- [Medidas](../../fundamentos/_gerado/size.md): `iconSm`, e `iconLg` na versão sem borda.
- [Movimento](../../fundamentos/_gerado/motion.md): `debounce`.

A moldura usa os tokens de [CntFieldWell](cnt-field-well.md).

## Código

- Componente: [cnt_text_fields.dart](../../../../lib/core/widgets/cnt_text_fields.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntSearchField(
  hint: 'Buscar ativo',
  loading: state.searching,
  onSearch: cubit.search,
)
```

## Relacionados

- [CntCombobox](cnt-combobox.md): escolhe um item da lista.
- [CntFilterBar](cnt-filter-bar.md): busca e filtros juntos.
- [CntKbd](../acoes/cnt-kbd.md): o desenho do atalho.

Conferido em 2027-01-02.
