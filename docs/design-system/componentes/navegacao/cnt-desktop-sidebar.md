# CntDesktopSidebar

Moldura do aplicativo: barra lateral, cabeçalho e, no celular, barra inferior. O `AppShell` monta as três, e uma tela nunca as desenha.

![CntDesktopSidebar no tema claro: a moldura do app em 1200, em 768 e em 390 px de largura](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-desktop-sidebar-claro.png#only-light)
![CntDesktopSidebar no tema escuro: a moldura do app em 1200, em 768 e em 390 px de largura](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-desktop-sidebar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntdesktopsidebar%2Festados)

## Anatomia

1. **Barra lateral** (`CntDesktopSidebar`): marca, destinos em grupos e cartão da conta.
2. **Cabeçalho** (`CntTopHeader`): título da página e ações do app, como busca, avisos, ocultar valores e registrar.
3. **Barra inferior** (`CntMobileBottomBar`): quatro destinos e "Mais".
4. **Marca do destino atual:** um traço que desliza de um item para o outro.

## Variantes

| Largura da janela | O que aparece |
|---|---|
| A partir de 1200 px | Barra lateral de 252 px, que a pessoa recolhe para 76. Cabeçalho de 64 |
| De 768 a 1199 | Barra lateral de 76 px, só com ícones. Cabeçalho de 64 |
| Abaixo de 768 | Barra inferior de 64 px e cabeçalho de 56. Sem barra lateral |

No celular, organizar a tela e trocar o tema saem do cabeçalho, e "Registrar" vira só o ícone.

## Estados

| Estado | O que muda |
|---|---|
| Destino atual | Fundo suave e traço violeta. Na barra inferior, o traço fica acima do ícone |
| Destino com novidade | Um ponto no ícone: alerta em Explorar e achados na Bússola |
| Barra recolhida | Os nomes somem e aparecem no balão de ajuda |
| Valores ocultos | O cartão da conta mostra "Conta protegida" |
| Modo Organizar, no celular | A barra inferior sai e dá lugar a `CntArrangeActions`. Ver [CntArrangeBar](cnt-arrange-bar.md) |

## Quando usar e quando não usar

Use para:

- nada, numa tela nova: registre a rota, e a moldura já a envolve.

Não use para:

- trocar o conteúdo dentro de uma tela: use [CntUnderlineTabs](cnt-underline-tabs.md);
- mostrar o nível acima: use [CntBreadcrumbs](cnt-breadcrumbs.md).

A pessoa muda a ordem dos destinos em [CntNavArrange](cnt-nav-arrange.md).

## Acessibilidade

- **Teclado:** Tab percorre a barra lateral, o cabeçalho e depois a página. Enter e Espaço abrem o destino.
- **Leitor de tela:** lê o nome do destino, se é o atual e o que o ponto quer dizer.
- **Alvo de toque:** ao menos 44 px em cada item.
- **Escala:** na barra inferior, o nome usa até duas linhas com a letra ampliada.
- **Movimento reduzido:** o traço muda de lugar sem deslizar, e a barra recolhe de uma vez.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `chrome`, `chromeBorder`, `chromeText`, `chromeMuted`, `chromeFaint`, `chromeActiveBg`, `chromeActiveBar`, `focusOnChrome`, `canvas`.
- [Medidas](../../fundamentos/_gerado/size.md): `sidebar`, `sidebarRail`, `header`, `headerMobile`, `bottomBar`, `controlMd`, `touch`, `iconMd`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `labelStrong` e `label` nos destinos, `overline` no nome do grupo, `pageTitle` no cabeçalho e `caption` na barra inferior.
- [Movimento](../../fundamentos/_gerado/motion.md): `base` no traço e `slow` ao recolher.

## Código

- Componentes: [app_shell_sidebar.dart](../../../../lib/core/widgets/app_shell_sidebar.dart), [app_shell_header.dart](../../../../lib/core/widgets/app_shell_header.dart) e [app_shell_navigation.dart](../../../../lib/core/widgets/app_shell_navigation.dart). Quem monta é [app_shell.dart](../../../../lib/core/widgets/app_shell.dart).
- História: [navigation_stories.dart](../../../../lib/widgetbook/stories/navigation_stories.dart)

## Relacionados

- [CntNavArrange](cnt-nav-arrange.md): a ordem dos destinos.
- [CntTabButton](cnt-tab-button.md): cada destino da barra inferior.
- `CntPageScaffold`: a página dentro da moldura.

Conferido em 2027-01-02.
