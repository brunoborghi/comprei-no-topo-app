# CntKbd

Tecla de um atalho, desenhada ao lado da ação que ela aciona. Ensina o atalho a quem usa teclado.

![CntKbd no tema claro: teclas soltas, a combinação com Ctrl e a tecla com o que ela faz](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-kbd-claro.png#only-light)
![CntKbd no tema escuro: teclas soltas, a combinação com Ctrl e a tecla com o que ela faz](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-kbd-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntkbd%2Festados)

## Anatomia

1. **Tecla:** texto em IBM Plex Mono, num retângulo cinza com contorno fino.
2. **Legenda**, só em `CntKbdHint`: o que a tecla faz, depois de uma ou mais teclas.

## Variantes

| Forma | O que mostra | Quando escolher |
|---|---|---|
| `CntKbd` | O texto dado: "Esc", "/" | Uma tecla sozinha |
| `CntKbd.command` | "⌘K" no macOS e "Ctrl K" nos demais | Atalho com a tecla de comando. Dê só a letra |
| `CntKbdHint` | Teclas e legenda: "↑ ↓ linha" | O pé de uma camada ou de uma tabela |

## Quando usar e quando não usar

Use para:

- mostrar o atalho dentro do controle que ele aciona, como na busca do cabeçalho;
- listar as teclas de uma tabela ou da barra de comandos.

Não use para:

- o celular, onde não há teclado: quem monta a tela esconde a dica;
- código de ativo ou valor: a fonte monoespaçada é só das teclas;
- uma ação sem outro caminho: o atalho é um segundo caminho.

O componente só desenha. O atalho em si é ligado por quem monta a tela.

## Conteúdo

- Use o nome gravado na tecla: "Esc", "Enter". Para as setas, o símbolo.
- A legenda de `CntKbdHint` é curta, em minúsculas: "abrir", "linha".

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** `CntKbdHint` não é lido. `CntKbd` sozinho é texto comum e seria lido: dentro de um controle, envolva-o em `ExcludeSemantics`, como fazem o menu e o campo de busca.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `elevated`, `borderSubtle`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `kbd`, e `caption` na legenda.
- [Raio](../../fundamentos/_gerado/radius.md): `tag`.
- [Espaço](../../fundamentos/_gerado/space.md): `x5` de altura mínima e `x1_5` de recuo.

## Código

- Componente: [cnt_button.dart](../../../../lib/core/widgets/cnt_button.dart)
- História: [action_stories.dart](../../../../lib/widgetbook/stories/action_stories.dart)

```dart
const CntKbd.command('K')

const CntKbdHint(['↑', '↓'], 'linha')
```

## Relacionados

- [CntSearchField](../entrada/cnt-search-field.md): mostra a tecla em `shortcut`, com o campo vazio.
- [CntActionMenu](cnt-action-menu.md): cada linha aceita um atalho.

Conferido em 2027-01-02.
