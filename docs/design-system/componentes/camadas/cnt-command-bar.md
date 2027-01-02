# CntCommandBar

A busca global: acha uma ação, um ativo da carteira, uma seção ou um ativo do mercado. Abre com ⌘K ou Ctrl K.

![CntCommandBar no tema claro: a busca global no alto da janela do computador, sem texto digitado, e em tela cheia no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/cnt-command-bar-claro.png#only-light)
![CntCommandBar no tema escuro: a busca global no alto da janela do computador, sem texto digitado, e em tela cheia no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/cnt-command-bar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fcamadas%2Fcntcommandbar%2Festados)

## Anatomia

1. **Campo** de busca, com o cursor já nele.
2. **Lista** de resultados, em grupos.
3. **Dicas de teclas**, no pé, só no computador.

**De onde vem a sombra.** De `CntElevation.floating`, no computador. Em tela cheia não há sombra.

## Variantes

| Grupo | O que traz |
|---|---|
| Ações rápidas | Registrar, importar, ocultar valores, mudar o tema, abrir a tabela, trocar de visão |
| Minha carteira | Até seis posições |
| Ir para | As seções do app e os blocos ocultos pela pessoa |
| Mercado | Procurar o texto digitado no catálogo |

Uma ação só aparece onde serve: abrir a tabela, por exemplo, pede 1200 px.

**Largura da tela**

| Janela | Forma |
|---|---|
| 768 px ou mais | Camada no alto, com 580 px. A lista cresce e encolhe sem mover o campo |
| Menos de 768 | Tela cheia, com um botão de fechar |

As dicas de teclas somem quando a janela é baixa ou o texto está ampliado.

## Estados

| Estado | O que muda |
|---|---|
| Sem texto | Mostra as ações, as posições e as seções |
| Com texto | O primeiro resultado já está marcado |
| O nome exato de uma seção | Ela vem primeiro, e as ações saem |
| Nada encontrado | Diz isso e oferece a busca no mercado |

Os dois últimos e a busca com texto não têm exemplo no catálogo.

## Quando usar e quando não usar

Use para:

- a busca do cabeçalho. Abra com `CntCommandBar.show`.

Não use para:

- filtrar a lista que está na tela: use `CntSearchField`;
- escolher um ativo num formulário: use `CntCombobox`.

Ao criar uma seção, ela entra na busca por `AppDestination`. Nomes antigos continuam achando o que mudou de nome.

## Conteúdo

- O título do comando começa com verbo. O subtítulo diz o que acontece.
- O texto do campo é "Ativo, seção ou ação".

## Acessibilidade

- **Teclado:** o foco fica no campo. As setas movem a marca, Enter abre e Esc fecha.
- **Leitor de tela:** a camada se chama "Busca". Os grupos são cabeçalhos, e cada resultado é um botão. "Nada encontrado" é anunciado.
- **Alvo de toque:** cada linha tem ao menos 44 px.
- **Contraste:** em alto contraste, a linha marcada ganha um anel, além do fundo.

## Tokens

- [Elevação](../../fundamentos/_gerado/elevation.md): `CntElevation.floating`. [Raio](../../fundamentos/_gerado/radius.md): `overlay` e `control`.
- [Medidas](../../fundamentos/_gerado/size.md): `dialogWide`, `touch`, `controlSm`, `iconMd` e `iconSm`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `command`, `bodyStrong`, `caption`, `overline` e `body`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `primarySoft`, `primary`, `elevated` e `textSecondary`.
- [Larguras de tela](../../fundamentos/_gerado/breakpoint.md): `tablet` e `desktop`.

## Código

- Componente: [cnt_command_bar.dart](../../../../lib/app/cnt_command_bar.dart). Fica em `lib/app`, e não junto dos outros, porque conhece a carteira e as rotas.
- História: [app_stories.dart](../../../../lib/widgetbook/stories/app_stories.dart)

```dart
CntCommandBar.show(context, isAdmin: isAdmin);
```

## Relacionados

- [showCntDialog](show-cnt-dialog.md): a rota em que ela abre.

Conferido em 2027-01-02.
