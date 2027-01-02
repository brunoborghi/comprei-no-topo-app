# CntBottomSheetContainer

O respiro no fim de uma folha: mantém o último botão acima da barra do sistema e do teclado.

![CntBottomSheetContainer no tema claro: o rodapé de uma folha acima de uma barra do sistema de 32 px](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/cnt-bottom-sheet-container-claro.png#only-light)
![CntBottomSheetContainer no tema escuro: o rodapé de uma folha acima de uma barra do sistema de 32 px](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/cnt-bottom-sheet-container-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fcamadas%2Fcntbottomsheetcontainer%2Festados)

## Anatomia

1. **Conteúdo** da folha.
2. **Margem** embaixo, que não se vê.

## Variantes

| Situação | Margem |
|---|---|
| Sem barra do sistema | `minBottomPadding`, de 16 px por padrão |
| Com barra do sistema | A altura da barra, mais a margem mínima |
| Com o teclado aberto | A altura do teclado, mais 12 px |

**Sombra e largura da tela.** Não desenha superfície nem sombra, e é igual em toda largura. A camada é de quem o usa.

## Quando usar e quando não usar

Use para:

- uma folha que monta a própria superfície, como a do registro rápido.

Não use para:

- [showCntSheet](show-cnt-sheet.md) e [showCntRightDrawer](show-cnt-right-drawer.md): eles já cuidam disso, e a margem sairia em dobro;
- o fim de uma página: [CntPageScaffold](../superficie/cnt-page-scaffold.md) já cuida.

## Acessibilidade

- **Teclado e leitor de tela:** não interfere no foco nem na leitura.
- **Alvo de toque:** os botões não ficam sob a área de gestos do sistema.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x3`, acima do teclado.

## Código

- Componente: [cnt_layers.dart](../../../../lib/core/widgets/cnt_layers.dart)
- História: [layer_stories.dart](../../../../lib/widgetbook/stories/layer_stories.dart)

```dart
CntBottomSheetContainer(child: actions)
```

## Relacionados

- [showCntSheet](show-cnt-sheet.md): a folha pronta.

Conferido em 2027-01-02.
